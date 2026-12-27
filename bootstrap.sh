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
if type brew >/dev/null 2>&1; then
    echo "Homebrew is already installed ..."
else
    echo "Installing Homebrew ..."
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    echo "Homebrew was successfully installed ..."
    echo "Temporarily adding Homebrew to PATH ..."
    eval "$(/opt/homebrew/bin/brew shellenv)"
    echo "Tapping d12frosted/emacs-plus..."
    brew tap d12frosted/emacs-plus
fi
if [ -f "${HOME}/.ssh/config" ]; then
    cp -H "${HOME}/.ssh/config" "${HOME}/.ssh/config.temp"
    rm "${HOME}/.ssh/config"
    mv "${HOME}/.ssh/config.temp" "${HOME}/.ssh/config"
fi
if [ -d "${HOME}/conf" ]; then
    echo "~/conf already exists; backing it up to ~/conf.bkp ..."
    cp -r "${HOME}/conf" "${HOME}/conf.bkp"
fi
rm -rf "${HOME}/conf"
git clone github:adamliter/conf.git "${HOME}/conf"
cd "${HOME}/conf"
git submodule update --init --remote --recursive

git submodule foreach --recursive \
  'git checkout \
  $(git config -f $toplevel/.gitmodules submodule.$name.branch || \
  echo main)'

cd "${HOME}"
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
rm -rf "${HOME}/.doom.d"
ln -sn "${HOME}/conf/doom.d" "${HOME}/.doom.d"
if ~/.emacs.d/bin/doom >/dev/null 2>&1; then
    echo "Doom Emacs is arleady installed ..."
else
    echo "Installing dependencies for Doom Emacs ..."
    brew install git ripgrep
    echo "Installing optional dependencies for Doom Emacs ..."
    brew install coreutils fd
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
  (org-babel-execute-buffer)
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
ln -sf "${HOME}/conf/bash/bashrc" "${HOME}/.bashrc"
brew install --cask claude-code
brew install cmake
brew install direnv
brew install dvc
brew install editorconfig
brew install git-delta
brew install git-lfs
brew install glow
brew install gnupg
brew install helm
brew install htop
brew install hub
brew install jq
brew install kubernetes-cli
brew install lab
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
ln -sf "${HOME}/conf/ssh/config" "${HOME}/.ssh/config"
brew install starship
brew install tinymist
brew install tmux
brew install trivy
brew install ty
brew install wget
brew install yq
brew install node
brew install nodenv
echo "Installing @commitlint/{cli,config-conventional} globally ..."
npm install -g @commitlint/{cli,config-conventional}
echo "Installing node package claude-agent-acp globally ..."
npm install -g @agentclientprotocol/claude-agent-acp
rm -rf "${HOME}/org"
ln -sn "${HOME}/conf/org" "${HOME}/org"
brew install pdm
brew install pyenv pyenv-virtualenv
pyenv install 3:latest
brew install rustup
# Make sure rust-analyzer is installed for LSP
rustup component add rust-analyzer
if [ -d "${HOME}/bin" ]; then
    echo "~/bin already exists; backing it up to ~/bin.bkp ..."
    cp -r "${HOME}/bin" "${HOME}/bin.bkp"
fi
rm -rf ${HOME}/bin
ln -sn "${HOME}/conf/bin" "${HOME}/bin"
brew install --cask ghostty
brew install --cask font-monaspace font-monaspace-nf
