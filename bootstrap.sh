#!/usr/bin/env bash
# -*- coding: utf-8; mode: sh; -*-
# Exit when a command fails
set -o errexit
# Exit when a command in a series of pipes fails
set -o pipefail
# Exit when there is an undeclared variable
set -o nounset
# Trace what gets executed (for debugging)
#set -o xtrace
mode="${1:-apply}"
case "${mode}" in
    apply) ;;
    check) exec "$(cd "$(dirname "$0")" && pwd)/scripts/check" ;;
    *)
        echo "Usage: $0 [apply|check]" >&2
        exit 2
        ;;
esac
if [ -z "${BOOTSTRAP_COPY:-}" ]; then
    copy="$(mktemp "${TMPDIR:-/tmp}/bootstrap.XXXXXX")"
    cp "$0" "${copy}"
    BOOTSTRAP_COPY="${copy}" exec "${BASH}" "${copy}" "$@"
fi
if [ "$0" = "${BOOTSTRAP_COPY}" ]; then
    rm -f "$0"
fi
cd "${HOME}"
if [ ! -f "${HOME}/conf/main/README.org" ]; then
    echo "Clone this repository into ~/conf and run bin/gconvert ~/conf before running this script." >&2
    exit 1
fi
if type brew >/dev/null 2>&1; then
    echo "Homebrew is already installed ..."
else
    echo "Installing Homebrew ..."
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    echo "Homebrew was successfully installed ..."
    echo "Temporarily adding Homebrew to PATH ..."
    eval "$(/opt/homebrew/bin/brew shellenv)"
fi
brew trust d12frosted/emacs-plus
"${HOME}/conf/main/scripts/link" apply
if xcode-select -p >/dev/null 2>&1; then
    echo "XCode command line tools are already installed ..."
else
    echo "Installing XCode command line tools ..."
    xcode-select --install
fi
brew bundle install --no-upgrade --file="${HOME}/conf/main/Brewfile" \
    || echo "WARNING: some Brewfile entries were not installed (the App Store applications need the App Store to be signed in); fix them and run bootstrap.sh apply again."
if [ -x "${HOME}/.config/emacs/bin/doom" ]; then
    echo "Doom Emacs is already installed ..."
else
    echo "Cloning the doomemacs repository ..."
    git clone https://github.com/doomemacs/doomemacs ~/.config/emacs
    git -C "${HOME}/.config/emacs" reset --hard "$(cat "${HOME}/conf/main/doom-rev")"
    git -C "${HOME}/.config/emacs" submodule update --force --init --recursive
    echo "Installing Doom Emacs ..."
    env -i HOME="${HOME}" USER="${USER}" LOGNAME="${LOGNAME:-${USER}}" TERM="${TERM:-dumb}" \
        SHELL=/opt/homebrew/bin/bash PATH=/usr/bin:/bin:/usr/sbin:/sbin \
        /opt/homebrew/bin/bash -lc '"${HOME}/.config/emacs/bin/doom" install --force --no-config --no-env --no-install'
fi
"${HOME}/conf/main/scripts/doom-sync"
"${HOME}/conf/main/scripts/treesit-grammars"
emacs --batch \
  --eval="(progn
  (require 'org)
  (setq org-confirm-babel-evaluate nil)
  (find-file \"~/conf/main/README.org\")
  (org-babel-tangle)
  (kill-buffer))"
"${HOME}/conf/main/scripts/repos" apply \
    || echo "WARNING: some repositories were not cloned; fix that and run scripts/repos apply."
"${HOME}/conf/main/scripts/link" apply
if ! grep -qx /opt/homebrew/bin/bash /etc/shells; then
    echo "Adding Homebrew's bash to possible login shells ..."
    sudo bash -c "echo /opt/homebrew/bin/bash >> /etc/shells"
else
    echo "Homebrew's bash is already a possible login shell ..."
fi
if [ "$(dscl . -read "${HOME}" UserShell | awk '{print $2}')" = /opt/homebrew/bin/bash ]; then
    echo "Shell is already set to Homebrew's bash ..."
else
    echo "Setting shell to Homebrew's bash ..."
    chsh -s /opt/homebrew/bin/bash
fi
mkdir -p ~/.claude
if [ -f ~/.claude/settings.json ]; then
    if ! (
        umask 077
        jq -s '
            .[0] as $live | .[1] as $tracked
            | ($live * ($tracked | if $live.model then del(.model) else . end))
            | .permissions.deny = ((($live.permissions.deny // []) + ($tracked.permissions.deny // [])) | unique)
            | if ($live.permissions.allow // $tracked.permissions.allow)
              then .permissions.allow = ((($live.permissions.allow // []) + ($tracked.permissions.allow // [])) | unique)
              else . end' \
            ~/.claude/settings.json ~/conf/main/claude/settings.json > ~/.claude/settings.json.new
    ); then
        rm -f ~/.claude/settings.json.new
        echo "ERROR: could not merge claude/settings.json into ~/.claude/settings.json" >&2
        exit 1
    fi
    mv ~/.claude/settings.json.new ~/.claude/settings.json
else
    cp ~/conf/main/claude/settings.json ~/.claude/settings.json
fi
chmod 600 ~/.claude/settings.json
mkdir -p ~/.codex
if [ -f ~/.codex/config.toml ]; then
    if ! (
        umask 077
        yq eval-all --input-format toml --output-format toml \
            'select(fileIndex == 0) * select(fileIndex == 1)' \
            ~/.codex/config.toml ~/conf/main/codex/config.toml > ~/.codex/config.toml.new
    ); then
        rm -f ~/.codex/config.toml.new
        echo "ERROR: could not merge codex/config.toml into ~/.codex/config.toml" >&2
        exit 1
    fi
    mv ~/.codex/config.toml.new ~/.codex/config.toml
else
    cp ~/conf/main/codex/config.toml ~/.codex/config.toml
fi
chmod 600 ~/.codex/config.toml
"${HOME}/conf/main/scripts/emacs-apps" \
    || echo "WARNING: Emacs.app was not copied to /Applications; quit Emacs and run bootstrap.sh apply again."
if [ ! -f "${HOME}/Library/LaunchAgents/sh.brew.emacs-plus@31.plist" ]; then
    echo "Starting the Emacs daemon at login ..."
    brew services start emacs-plus@31 \
        || echo "WARNING: could not start the Emacs daemon; run brew services start emacs-plus@31."
fi
gh_stack_tag="v0.3.0"
gh_stack_dir="${XDG_DATA_HOME:-${HOME}/.local/share}/gh/extensions/gh-stack"
if [ ! -d "${gh_stack_dir}" ]; then
    echo "Installing the gh stack extension ${gh_stack_tag} ..."
    gh extension install github/gh-stack --pin "${gh_stack_tag}"
elif grep -qx "tag: ${gh_stack_tag}" "${gh_stack_dir}/manifest.yml"; then
    echo "The gh stack extension ${gh_stack_tag} is already installed ..."
else
    echo "The gh stack extension is installed at a different version than ${gh_stack_tag}." >&2
    echo "Run 'gh extension remove stack' and repeat this step." >&2
    exit 1
fi
mkdir -p "${HOME}/.gnupg"
chmod 700 "${HOME}/.gnupg"
herdr_integrations="$(herdr integration status)"
for agent in claude codex opencode; do
    if ! grep -q "^${agent}: current" <<<"${herdr_integrations}"; then
        herdr integration install "${agent}"
    fi
done
mise install github:artempyanykh/marksman
mkdir -p ~/.config/opencode
if [ -f ~/.config/opencode/cli.json ]; then
    if ! (
        umask 077
        jq -s '.[0] * .[1]' ~/.config/opencode/cli.json ~/conf/main/opencode/cli.json \
            > ~/.config/opencode/cli.json.new
    ); then
        rm -f ~/.config/opencode/cli.json.new
        echo "ERROR: could not merge opencode/cli.json into ~/.config/opencode/cli.json" >&2
        exit 1
    fi
    mv ~/.config/opencode/cli.json.new ~/.config/opencode/cli.json
else
    cp ~/conf/main/opencode/cli.json ~/.config/opencode/cli.json
fi
chmod 600 ~/.config/opencode/cli.json
defaults write org.gpgtools.common UseKeychain NO
defaults write org.gpgtools.common DisableKeychain -bool yes
if ! grep -q 'setf24=' <<<"$(/usr/bin/infocmp -x xterm-emacs 2>/dev/null)"; then
    /usr/bin/tic -x -o "${HOME}/.terminfo" ~/conf/main/terminfo/xterm-emacs.terminfo
fi
mise install go
eval "$(mise env)"
mise install node
eval "$(mise env)"
"${HOME}/conf/main/scripts/tools" apply \
    || echo "WARNING: some pinned tools were not installed; fix them and run bootstrap.sh apply again."
mkdir -p "${HOME}/.config/herdr-app"
if [ -f "${HOME}/.config/herdr-app/settings.json" ]; then
    if ! (
        umask 077
        jq -s '.[0] * .[1]' "${HOME}/.config/herdr-app/settings.json" ~/conf/main/herdr-app/settings.json \
            > "${HOME}/.config/herdr-app/settings.json.new"
    ); then
        rm -f "${HOME}/.config/herdr-app/settings.json.new"
        echo "ERROR: could not merge herdr-app/settings.json into ${HOME}/.config/herdr-app/settings.json" >&2
        exit 1
    fi
    mv "${HOME}/.config/herdr-app/settings.json.new" "${HOME}/.config/herdr-app/settings.json"
else
    cp ~/conf/main/herdr-app/settings.json "${HOME}/.config/herdr-app/settings.json"
fi
thaw_profiles="${HOME}/Library/Application Support/Thaw/Profiles"
mkdir -p "${thaw_profiles}"
if [ -z "$(find "${thaw_profiles}" -name '*.json' -print -quit)" ]; then
    if pgrep -xq Thaw; then
        echo "WARNING: Thaw is running, so its profiles were not copied; quit it and run bootstrap.sh apply again."
    else
        cp ~/conf/main/thaw/Profiles/*.json "${thaw_profiles}/"
    fi
fi
"${HOME}/conf/main/scripts/fonts" apply \
    || echo "WARNING: some fonts were not installed; fix that and run scripts/fonts apply."
"${HOME}/conf/main/scripts/macos"
mkdir -p ~/Library/KeyBindings
if ! cmp -s ~/conf/main/keybindings/DefaultKeyBinding.dict ~/Library/KeyBindings/DefaultKeyBinding.dict \
    || [ -L ~/Library/KeyBindings/DefaultKeyBinding.dict ]; then
    rm -f ~/Library/KeyBindings/DefaultKeyBinding.dict
    install -m 644 ~/conf/main/keybindings/DefaultKeyBinding.dict ~/Library/KeyBindings/DefaultKeyBinding.dict
fi
"${HOME}/conf/main/bin/install-hooks" "${HOME}/conf/main" \
    || echo "WARNING: could not install the prek hooks in ~/conf/main; run bin/install-hooks ~/conf/main."
