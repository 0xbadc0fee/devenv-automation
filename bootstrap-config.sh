# Bootstrap Configuration File
# Customize your development environment setup
#
# Usage: Source this file or set environment variables before running bootstrap

# GitHub Configuration
export GITHUB_USER="0xbadc0fee"

# Installation Options (true/false)
export INSTALL_CLANG="true"
export INSTALL_EMACS="true"
export INSTALL_EMBEDDED_TOOLS="true"
export INSTALL_OPTIONAL_TOOLS="true"
export CLONE_SECOND_BRAIN="true"

# Package Options
export GCC_VERSION="default"  # or specific version like "gcc-11"
export EMACS_VERSION="latest"

# Neovim Configuration
export NVIM_CONFIG_REPO="${GITHUB_USER}/kickstart.nvim"

# Emacs Configuration
export EMACS_CONFIG_REPO="${GITHUB_USER}/dotspacemacs"
export USE_SPACEMACS="true"  # or "false" for vanilla Emacs

# Development Setup
export DEV_SETUP_REPO="${GITHUB_USER}/cDevSetup"

# 2nd Brain
export SECOND_BRAIN_REPO="${GITHUB_USER}/2nd-brain"
export SECOND_BRAIN_DIR="$HOME/2nd-brain"

# Additional embedded toolchains (optional)
export INSTALL_ARM_TOOLCHAIN="false"
export ARM_TOOLCHAIN_VERSION="12.2.rel1"

# Rust (optional, useful for modern embedded dev)
export INSTALL_RUST="false"

# Python virtual environment
export CREATE_PYTHON_VENV="true"
export PYTHON_VENV_DIR="$HOME/.venvs/embedded"
