#!/bin/bash
#
# Ubuntu Development Environment Bootstrap Script
# Supports: Ubuntu 22.04 and 24.04
# Purpose: Automated setup for embedded development workflow
#
# Author: Generated for streamlined VM configuration
# Usage: curl -fsSL <your-raw-github-url>/bootstrap-devenv.sh | bash
#        OR: wget -qO- <your-raw-github-url>/bootstrap-devenv.sh | bash
#

set -e  # Exit on error

# Color output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Configuration
GITHUB_USER="${GITHUB_USER:-0xbadc0fee}"
REPO_BASE="https://github.com/${GITHUB_USER}"

# Logging functions
log_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

log_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

log_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Detect Ubuntu version
detect_ubuntu_version() {
    if [ -f /etc/os-release ]; then
        . /etc/os-release
        UBUNTU_VERSION=$VERSION_ID
        log_info "Detected Ubuntu $UBUNTU_VERSION"
    else
        log_error "Cannot detect Ubuntu version"
        exit 1
    fi
    
    if [[ "$UBUNTU_VERSION" != "22.04" && "$UBUNTU_VERSION" != "24.04" ]]; then
        log_warning "This script is designed for Ubuntu 22.04 or 24.04"
        log_warning "Current version: $UBUNTU_VERSION - proceeding anyway..."
    fi
}

# Check if running with sudo/root for system packages
check_sudo() {
    if [ "$EUID" -eq 0 ]; then
        log_warning "Running as root - this is okay for system setup"
        SUDO=""
    else
        if sudo -n true 2>/dev/null; then
            log_info "Sudo access available"
            SUDO="sudo"
        else
            log_error "This script requires sudo access for package installation"
            exit 1
        fi
    fi
}

# System update and core packages
install_core_packages() {
    log_info "Updating system packages..."
    $SUDO apt-get update
    
    log_info "Installing core development packages..."
    $SUDO apt-get install -y \
        build-essential \
        gcc \
        g++ \
        make \
        cmake \
        git \
        curl \
        wget \
        unzip \
        ripgrep \
        fd-find \
        xclip \
        python3 \
        python3-pip \
        python3-venv \
        pkg-config \
        libssl-dev \
        software-properties-common
    
    log_success "Core packages installed"
}

# GCC toolchain (already included above, but can add specific versions)
install_gcc_tools() {
    log_info "Verifying GCC development tools..."
    
    # Install additional GCC versions if needed
    if [ "$UBUNTU_VERSION" = "22.04" ] || [ "$UBUNTU_VERSION" = "24.04" ]; then
        $SUDO apt-get install -y \
            gcc-multilib \
            g++-multilib \
            gdb \
            valgrind
    fi
    
    gcc --version
    log_success "GCC tools verified"
}

# Optional: CLANG/LLVM tools
install_clang_tools() {
    log_info "Installing CLANG/LLVM development tools..."
    
    if [ "$UBUNTU_VERSION" = "22.04" ]; then
        $SUDO apt-get install -y \
            clang-14 \
            lldb-14 \
            lld-14 \
            clang-format-14 \
            clang-tidy-14
        # Set up alternatives
        $SUDO update-alternatives --install /usr/bin/clang clang /usr/bin/clang-14 100
        $SUDO update-alternatives --install /usr/bin/clang++ clang++ /usr/bin/clang++-14 100
    elif [ "$UBUNTU_VERSION" = "24.04" ]; then
        $SUDO apt-get install -y \
            clang-18 \
            lldb-18 \
            lld-18 \
            clang-format-18 \
            clang-tidy-18
        $SUDO update-alternatives --install /usr/bin/clang clang /usr/bin/clang-18 100
        $SUDO update-alternatives --install /usr/bin/clang++ clang++ /usr/bin/clang++-18 100
    fi
    
    clang --version
    log_success "CLANG/LLVM tools installed"
}

# Install Neovim (latest stable)
install_neovim() {
    log_info "Installing Neovim..."
    
    # Remove any existing installations
    $SUDO rm -rf /opt/nvim-linux64 2>/dev/null || true
    
    # Download latest stable
    cd /tmp
    curl -LO https://github.com/neovim/neovim/releases/latest/download/nvim-linux64.tar.gz
    $SUDO tar -C /opt -xzf nvim-linux64.tar.gz
    
    # Create symlink
    $SUDO ln -sf /opt/nvim-linux64/bin/nvim /usr/local/bin/nvim
    
    nvim --version | head -n 1
    log_success "Neovim installed"
}

# Setup Neovim configuration from kickstart.nvim
setup_neovim_config() {
    log_info "Setting up Neovim configuration..."
    
    # Backup existing config if present
    if [ -d "$HOME/.config/nvim" ]; then
        log_warning "Backing up existing Neovim config to ~/.config/nvim.backup.$(date +%s)"
        mv "$HOME/.config/nvim" "$HOME/.config/nvim.backup.$(date +%s)"
    fi
    
    # Clone your kickstart.nvim fork
    git clone "${REPO_BASE}/kickstart.nvim.git" "$HOME/.config/nvim"
    
    log_success "Neovim configuration cloned"
    log_info "Run 'nvim' to complete plugin installation"
}

# Install Emacs
install_emacs() {
    log_info "Installing Emacs..."
    
    if [ "$UBUNTU_VERSION" = "22.04" ]; then
        $SUDO add-apt-repository -y ppa:kelleyk/emacs
        $SUDO apt-get update
        $SUDO apt-get install -y emacs28
    elif [ "$UBUNTU_VERSION" = "24.04" ]; then
        $SUDO apt-get install -y emacs
    fi
    
    emacs --version | head -n 1
    log_success "Emacs installed"
}

# Setup Spacemacs/dotspacemacs
setup_spacemacs() {
    log_info "Setting up Spacemacs..."
    
    # Backup existing Emacs config
    if [ -d "$HOME/.emacs.d" ]; then
        log_warning "Backing up existing Emacs config to ~/.emacs.d.backup.$(date +%s)"
        mv "$HOME/.emacs.d" "$HOME/.emacs.d.backup.$(date +%s)"
    fi
    
    # Clone Spacemacs
    git clone https://github.com/syl20bnr/spacemacs "$HOME/.emacs.d"
    
    # Clone your dotspacemacs configuration
    if [ -d "$HOME/.spacemacs.d" ]; then
        mv "$HOME/.spacemacs.d" "$HOME/.spacemacs.d.backup.$(date +%s)"
    fi
    
    git clone "${REPO_BASE}/dotspacemacs.git" "$HOME/.spacemacs.d"
    
    # If you use a .spacemacs file instead of .spacemacs.d
    # git clone "${REPO_BASE}/dotspacemacs.git" /tmp/dotspacemacs
    # cp /tmp/dotspacemacs/.spacemacs "$HOME/.spacemacs"
    
    log_success "Spacemacs configured"
    log_info "Run 'emacs' to complete package installation"
}

# Setup additional configurations from cDevSetup
setup_dev_environment() {
    log_info "Setting up additional development configurations..."
    
    # Clone cDevSetup repo
    if [ -d "$HOME/.devsetup" ]; then
        rm -rf "$HOME/.devsetup"
    fi
    
    git clone "${REPO_BASE}/cDevSetup.git" "$HOME/.devsetup"
    
    # If cDevSetup has specific setup scripts, run them
    if [ -f "$HOME/.devsetup/setup.sh" ]; then
        log_info "Running cDevSetup configuration..."
        bash "$HOME/.devsetup/setup.sh"
    fi
    
    log_success "Development environment configured"
}

# Optional: Setup 2nd-brain
setup_second_brain() {
    log_info "Setting up 2nd-brain knowledge base..."
    
    # Clone 2nd-brain
    if [ -d "$HOME/2nd-brain" ]; then
        log_warning "2nd-brain directory exists, skipping..."
    else
        git clone "${REPO_BASE}/2nd-brain.git" "$HOME/2nd-brain"
        log_success "2nd-brain cloned to ~/2nd-brain"
    fi
}

# Install common embedded development tools
install_embedded_tools() {
    log_info "Installing embedded development tools..."
    
    $SUDO apt-get install -y \
        minicom \
        screen \
        picocom \
        openocd \
        gdb-multiarch
    
    # Add user to dialout group for serial access
    $SUDO usermod -a -G dialout $USER
    
    log_success "Embedded tools installed"
    log_warning "You may need to log out and back in for dialout group membership"
}

# Install optional tools
install_optional_tools() {
    log_info "Installing optional development tools..."
    
    $SUDO apt-get install -y \
        tmux \
        htop \
        tree \
        jq \
        shellcheck \
        nodejs \
        npm
    
    log_success "Optional tools installed"
}

# Setup shell environment
setup_shell_env() {
    log_info "Setting up shell environment..."
    
    # Add useful aliases if not already present
    if ! grep -q "# Dev environment aliases" "$HOME/.bashrc"; then
        cat >> "$HOME/.bashrc" << 'EOF'

# Dev environment aliases
alias ll='ls -alF'
alias la='ls -A'
alias l='ls -CF'
alias vim='nvim'
alias vi='nvim'

# Embedded dev shortcuts
alias serial='sudo minicom -D /dev/ttyUSB0 -b 115200'

EOF
        log_success "Shell aliases added to ~/.bashrc"
    fi
}

# Main installation flow
main() {
    log_info "=== Ubuntu Development Environment Bootstrap ==="
    log_info "This script will set up your embedded development environment"
    echo
    
    detect_ubuntu_version
    check_sudo
    
    # Core installations
    install_core_packages
    install_gcc_tools
    
    # Ask about CLANG
    read -p "Install CLANG/LLVM tools? (y/n) " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        install_clang_tools
    fi
    
    # Neovim setup (priority)
    install_neovim
    setup_neovim_config
    
    # Emacs/Spacemacs setup (priority)
    read -p "Install and configure Emacs/Spacemacs? (y/n) " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        install_emacs
        setup_spacemacs
    fi
    
    # Additional configurations
    setup_dev_environment
    
    # 2nd-brain
    read -p "Clone 2nd-brain repository? (y/n) " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        setup_second_brain
    fi
    
    # Embedded tools
    read -p "Install embedded development tools? (y/n) " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        install_embedded_tools
    fi
    
    # Optional tools
    read -p "Install optional development tools (tmux, nodejs, etc.)? (y/n) " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        install_optional_tools
    fi
    
    setup_shell_env
    
    echo
    log_success "=== Setup Complete! ==="
    log_info "Next steps:"
    log_info "1. Log out and back in (for group membership changes)"
    log_info "2. Run 'nvim' to complete Neovim plugin installation"
    log_info "3. Run 'emacs' to complete Spacemacs package installation (if installed)"
    log_info "4. Review ~/.bashrc for new aliases"
    echo
}

# Run main function
main "$@"
