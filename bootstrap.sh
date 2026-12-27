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
cd "${HOME}"
if [ ! -f "${HOME}/conf/README.org" ]; then
    echo "Clone this repository into ~/conf before running this script." >&2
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
brew tap d12frosted/emacs-plus
if xcode-select -p >/dev/null 2>&1; then
    echo "XCode command line tools are already installed ..."
else
    echo "Installing XCode command line tools ..."
    xcode-select --install
fi
if [ -f /opt/homebrew/bin/emacs ]; then
    echo "Emacs was already installed with Homebrew ..."
else
    echo "Installing Emacs ..."
    brew install emacs-plus --with-xwidgets
fi
if [ -e "${HOME}/.doom.d" ] && [ ! -L "${HOME}/.doom.d" ]; then
    echo "~/.doom.d exists and is not a symlink; move it out of the way and rerun." >&2
    exit 1
fi
ln -sfn "${HOME}/conf/doom.d" "${HOME}/.doom.d"
echo "Installing dependencies for Doom Emacs ..."
brew install git ripgrep
echo "Installing optional dependencies for Doom Emacs ..."
brew install coreutils fd
if [ -x "${HOME}/.emacs.d/bin/doom" ]; then
    echo "Doom Emacs is already installed ..."
else
    echo "Cloning the doomemacs repository ..."
    git clone https://github.com/doomemacs/doomemacs ~/.emacs.d
    echo "Installing Doom Emacs ..."
    ~/.emacs.d/bin/doom install
fi
emacs --batch \
  --eval="(progn
  (require 'org)
  (setq org-confirm-babel-evaluate nil)
  (find-file \"~/conf/README.org\")
  (org-babel-tangle)
  (kill-buffer))"
. "${HOME}/conf/symlink.sh"
brew install aspell
brew install bash
if ! grep -q "/opt/homebrew/bin/bash" /etc/shells; then
    echo "Adding Homebrew's bash to possible login shells ..."
    sudo bash -c "echo /opt/homebrew/bin/bash >> /etc/shells"
else
    echo "Homebrew's bash is already a possible login shell ..."
fi
if [ "${SHELL}" == "/opt/homebrew/bin/bash" ]; then
    echo "Shell is already set to Homebrew's bash ..."
else
    echo "Setting shell to Homebrew's bash ..."
    chsh -s /opt/homebrew/bin/bash
fi
brew install --cask claude-code
brew install cmake
brew install direnv
brew install editorconfig
brew install gh
brew install git-delta
brew install git-lfs
brew install glow
brew install gnupg
brew install helm
brew install htop
brew install jq
brew install kubernetes-cli
brew install minikube
brew install opencode
brew install pandoc
brew install pass
brew install pinentry-mac
defaults write org.gpgtools.common UseKeychain NO
defaults write org.gpgtools.common DisableKeychain -bool yes
brew install pre-commit
brew install reattach-to-user-namespace
brew install ruff
brew install starship
brew install tinymist
brew install tmux
brew install ty
brew install wget
brew install yq
brew install node
brew install nodenv
echo "Installing @commitlint/{cli,config-conventional} globally ..."
npm install -g @commitlint/{cli,config-conventional}
echo "Installing node package claude-agent-acp globally ..."
npm install -g @agentclientprotocol/claude-agent-acp
brew install uv
brew install rustup
# Make sure rust-analyzer is installed for LSP
rustup component add rust-analyzer
if [ -e "${HOME}/bin" ] && [ ! -L "${HOME}/bin" ]; then
    echo "~/bin exists and is not a symlink; move it out of the way and rerun." >&2
    exit 1
fi
ln -sfn "${HOME}/conf/bin" "${HOME}/bin"
brew install --cask ghostty
brew install --cask font-monaspace font-monaspace-nf
