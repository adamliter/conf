

# adamliter/conf

A comprehensive dotfiles and configuration repository designed to automate the setup and management of a macOS development environment. This repository centralizes configurations for the shell, version control, terminal multiplexer, text editor, and various CLI tools, while enforcing consistent commit standards and automating symlink management.

## ✨ Features
- **Automated Bootstrapping**: One-script setup for macOS (Intel & Apple Silicon) that installs dependencies, configures the shell, and sets up the development environment.
- **Dotfile Management**: Centralized configuration files symlinked to their respective home directory locations.
- **Pre-configured Tooling**: 
  - **Editor**: Doom Emacs (with `emacs-plus` and custom build flags)
  - **Shell**: Bash + Starship prompt
  - **Terminal**: Tmux configuration
  - **Version Control**: Git, GitLab CLI (`lab`), `git-delta`, `git-lfs`
  - **Languages/Environments**: Node.js (`nodenv`), Python (`pyenv`), Rust (`rustup`), Conda
  - **Utilities**: `htop`, `direnv`, `jq`, `yq`, `trivy`, `ruff`, `glow`, and more
- **Commit Standards**: Enforces conventional commit messages via `commitlint` and `pre-commit` hooks.

## 📋 Requirements
- **Operating System**: macOS (Apple Silicon or Intel)
  > *Note: Linux and Windows are not currently supported by the bootstrap script.*
- **Git**: Latest stable version
- **Homebrew**: macOS package manager (installed automatically if missing)

## 🚀 Installation

1. **Clone the repository** (if not running the bootstrap script directly):
   ```bash
   git clone https://github.com/adamliter/conf.git ~/conf
   ```

2. **Run the bootstrap script**:
   ```bash
   bash ~/conf/bootstrap.sh
   ```
   The script will automatically:
   - Install Homebrew (if needed) and tap required repositories
   - Detect macOS architecture (Apple Silicon/Intel)
   - Install Xcode Command Line Tools & Emacs Plus
   - Clone and install Doom Emacs
   - Install system dependencies via Homebrew, npm, pyenv, and rustup
   - Configure GPG, shell paths, and login shells
   - Initialize and update Git submodules
   - Run the symlink manager to connect configs to `~`

## 🔧 Usage & Configuration

All configuration files are stored within subdirectories of `~/conf`. The repository uses symlinks to connect these files to their expected locations in the home directory.

- **Update Symlinks**: If you make changes or add new config files, run:
  ```bash
   bash ~/conf/symlink.sh
  ```
- **Modify Configurations**: Edit files directly within `~/conf/` (e.g., `~/conf/starship/starship.toml`, `~/conf/tmux/tmux.conf`). Symlinks ensure changes immediately apply to the active configuration.
- **Backups**: The bootstrap and symlink scripts automatically back up existing `~/conf`, `~/bin`, and `~/.ssh/config` before overwriting.

## 📝 Commit Guidelines

This repository enforces [Conventional Commits](https://www.conventionalcommits.org/) to maintain a clean and parseable history. Linting is handled via `commitlint` and integrated into `pre-commit`.

**Allowed Types:**
- `chore`: Maintenance tasks that don't impact config or installations
- `docs`: Documentation updates
- `feat`: New configuration features or installations
- `fix`: Bug fixes for existing configs or tools
- `refactor`: Structural changes to scripts or organization
- `revert`: Reverting previous commits
- `style`: Formatting, whitespace, or code style improvements

**Rules:**
- Header max length: 72 characters
- Body & footer max line length: 80 characters

To ensure hooks are active, run:
```bash
pre-commit install --hook-type commit-msg
```

## 📁 Repository Structure
```
conf/
├── bootstrap.sh          # Automated environment setup script
├── symlink.sh            # Symlink management script
├── .commitlintrc.yaml    # Commit message linting rules
├── .pre-commit-config.yaml # Pre-commit hook configuration
├── bash/                 # Bash profiles & rc files
├── emacs-plus/           # Emacs Plus build configuration
├── git/                  # Git config, ignore, & attributes
├── starship/             # Shell prompt theme
├── tmux/                 # Tmux configuration
├── lab/                  # GitLab CLI configuration
└── ... (other tool configs)
```

## 📜 License & Notes
This configuration is maintained by [adamliter](https://github.com/adamliter). It is intended for personal macOS development setups. Adjust tool versions and package selections as needed for your workflow.
