#!/usr/bin/env bash
ln -sf "${HOME}/conf/bash/bash_profile" "${HOME}/.bash_profile"
ln -sf "${HOME}/conf/bash/bashrc" "${HOME}/.bashrc"
ln -sf "${HOME}/conf/bash/profile" "${HOME}/.profile"
mkdir -p "${HOME}/.claude"
ln -sf "${HOME}/conf/claude/settings.json" "${HOME}/.claude/settings.json"
mkdir -p "${HOME}/.config/direnv"
ln -sf "${HOME}/conf/direnv/direnv.toml" "${HOME}/.config/direnv/direnv.toml"
mkdir -p "${HOME}/.config/emacs-plus"
ln -sf "${HOME}/conf/emacs-plus/build.yml" "${HOME}/.config/emacs-plus/build.yml"
ln -sf "${HOME}/conf/git/gitconfig" "${HOME}/.gitconfig"
ln -sf "${HOME}/conf/git/gitignore_global" "${HOME}/.gitignore_global"
ln -sf "${HOME}/conf/git/gitattributes_global" "${HOME}/.gitattributes_global"
mkdir -p ~/.config/htop
ln -sf "${HOME}/conf/htop/htoprc" "${HOME}/.config/htop/htoprc"
mkdir -p ~/.config/lab
ln -sf "${HOME}/conf/lab/lab.toml" "${HOME}/.config/lab/lab.toml"
mkdir -p ~/.config/opencode
ln -sf "${HOME}/conf/opencode/opencode.json" "${HOME}/.config/opencode/opencode.json"
ln -sf "${HOME}/conf/starship/starship.toml" "${HOME}/.config/starship.toml"
ln -sf "${HOME}/conf/tmux/tmux.conf" "${HOME}/.tmux.conf"
ln -sf "${HOME}/conf/npm/npmrc" "${HOME}/.npmrc"
ln -sf "${HOME}/conf/conda/condarc" "${HOME}/.condarc"
mkdir -p ~/.config/ghostty
ln -sf "${HOME}/conf/ghostty/config" "${HOME}/.config/ghostty/config"
