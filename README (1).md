# Ubuntu Development Environment Automation

Streamlined setup for Ubuntu 22.04 and 24.04 embedded development workflows with Neovim and Emacs/Spacemacs configurations.

## Overview

This repository provides multiple approaches to automate your development environment setup:

1. **Shell Script (Bootstrap)** - Simple, single-command setup
2. **Makefile** - Modular, target-based installation
3. **Ansible Playbook** - Infrastructure-as-code, declarative approach

Choose the method that best fits your workflow and familiarity.

## Prerequisites

- Fresh Ubuntu 22.04 or 24.04 Desktop installation
- Internet connection
- Sudo privileges

## Quick Start

### Option 1: Bootstrap Script (Recommended for Quick Setup)

```bash
# One-line installation
curl -fsSL https://raw.githubusercontent.com/0xbadc0fee/devenv-setup/main/bootstrap-devenv.sh | bash

# Or download and review first
wget https://raw.githubusercontent.com/0xbadc0fee/devenv-setup/main/bootstrap-devenv.sh
chmod +x bootstrap-devenv.sh
./bootstrap-devenv.sh
```

**Interactive Installation**: The script will prompt you for optional components.

**Non-interactive Installation**: Set environment variables first:
```bash
export GITHUB_USER="0xbadc0fee"
export INSTALL_CLANG="true"
export INSTALL_EMACS="true"
./bootstrap-devenv.sh
```

### Option 2: Makefile (Recommended for Modular Control)

```bash
# Clone this repository
git clone https://github.com/0xbadc0fee/devenv-setup.git
cd devenv-setup

# View available targets
make help

# Complete installation
make all

# Or install specific components
make core        # Core packages only
make neovim      # Neovim + your config
make emacs       # Emacs/Spacemacs + your config
make embedded    # Embedded dev tools
```

**Customize GitHub user**:
```bash
make all GITHUB_USER=your-username
```

### Option 3: Ansible Playbook (Recommended for Infrastructure-as-Code)

```bash
# Install Ansible if not present
sudo apt-get update
sudo apt-get install -y ansible

# Clone this repository
git clone https://github.com/0xbadc0fee/devenv-setup.git
cd devenv-setup

# Run playbook
ansible-playbook -i localhost, -c local --ask-become-pass devenv-setup.yml

# Or with custom variables
ansible-playbook -i localhost, -c local --ask-become-pass \
  --extra-vars "github_user=your-username install_clang=false" \
  devenv-setup.yml
```

## What Gets Installed

### Core Components (Always Installed)

- **Build Tools**: GCC, G++, Make, CMake
- **Development Utilities**: Git, Curl, Wget, Ripgrep, fd-find
- **System Tools**: Xclip, Python3, pip, pkg-config
- **Neovim**: Latest stable release with your kickstart.nvim configuration

### Optional Components (Prompted or Configurable)

- **CLANG/LLVM**: Complete toolchain (clang-14 on 22.04, clang-18 on 24.04)
- **Emacs/Spacemacs**: Editor with your dotspacemacs configuration
- **Embedded Tools**: minicom, screen, picocom, openocd, gdb-multiarch
- **Optional Tools**: tmux, htop, tree, jq, nodejs, npm

### Configuration Repositories Cloned

1. **kickstart.nvim** → `~/.config/nvim`
2. **dotspacemacs** → `~/.spacemacs.d`
3. **cDevSetup** → `~/.devsetup`
4. **2nd-brain** → `~/2nd-brain` (optional)

## Directory Structure

After installation:

```
$HOME/
├── .config/
│   ├── nvim/              # Neovim configuration (from kickstart.nvim)
│   └── nvim.backup.*      # Backup of previous config (if existed)
├── .emacs.d/              # Spacemacs installation
├── .spacemacs.d/          # Your dotspacemacs configuration
├── .devsetup/             # cDevSetup scripts and configurations
├── 2nd-brain/             # Knowledge base (optional)
└── .bashrc                # Updated with development aliases
```

## Configuration

### Customizing GitHub Repositories

All three methods support customizing the GitHub user:

**Bootstrap Script**:
```bash
export GITHUB_USER="your-username"
./bootstrap-devenv.sh
```

**Makefile**:
```bash
make all GITHUB_USER=your-username
```

**Ansible**:
```bash
ansible-playbook ... --extra-vars "github_user=your-username"
```

### Configuration File (bootstrap-config.sh)

For the bootstrap script, you can create a configuration file:

```bash
# bootstrap-config.sh
export GITHUB_USER="0xbadc0fee"
export INSTALL_CLANG="true"
export INSTALL_EMACS="true"
export INSTALL_EMBEDDED_TOOLS="true"
export INSTALL_OPTIONAL_TOOLS="true"
export CLONE_SECOND_BRAIN="true"

# Source it before running bootstrap
source bootstrap-config.sh
./bootstrap-devenv.sh
```

## Post-Installation

1. **Log out and back in** to apply group membership changes (dialout group for serial access)

2. **Complete Neovim setup**:
   ```bash
   nvim
   # Lazy package manager will install all plugins
   # Wait for completion, then restart Neovim
   ```

3. **Complete Emacs/Spacemacs setup** (if installed):
   ```bash
   emacs
   # Spacemacs will install all packages
   # Wait for completion (can take several minutes)
   ```

4. **Verify installations**:
   ```bash
   nvim --version
   emacs --version
   gcc --version
   clang --version  # if installed
   ```

5. **Test serial access** (if embedded tools installed):
   ```bash
   # Your user should now be in dialout group
   groups
   # Should show: ... dialout ...
   ```

## Aliases Added

The setup adds these aliases to `~/.bashrc`:

```bash
alias ll='ls -alF'
alias la='ls -A'
alias l='ls -CF'
alias vim='nvim'     # Use Neovim by default
alias vi='nvim'      # Use Neovim by default
alias serial='sudo minicom -D /dev/ttyUSB0 -b 115200'  # Quick serial access
```

## Updating Your Configuration

### Neovim

```bash
cd ~/.config/nvim
git pull
nvim  # Lazy will update plugins
```

### Spacemacs

```bash
# Update Spacemacs itself
cd ~/.emacs.d
git pull

# Update your configuration
cd ~/.spacemacs.d
git pull

# Open Emacs to update packages
emacs
# In Emacs: SPC f e R (to reload configuration)
```

### Development Scripts

```bash
cd ~/.devsetup
git pull
```

## Comparison of Methods

| Method | Pros | Cons | Best For |
|--------|------|------|----------|
| **Bootstrap Script** | Simple one-command, interactive, no dependencies | Less modular, harder to maintain | Quick setups, new VMs |
| **Makefile** | Modular targets, familiar syntax, granular control | Requires Make knowledge, some duplication | Iterative development, selective installs |
| **Ansible** | Declarative, idempotent, infrastructure-as-code, best for fleet management | Requires Ansible, steeper learning curve | Multiple machines, reproducible environments, teams |

## Recommendations

### For Your Use Case (Frequent VM Setup):

**Best Choice: Ansible Playbook**

Why?
1. **Idempotent**: Can run multiple times safely
2. **Declarative**: Clear description of desired state
3. **Selective**: Easy to enable/disable components
4. **Version Controlled**: Track changes to your setup
5. **Fleet Management**: Apply to multiple VMs consistently
6. **Documentation**: Playbook serves as documentation

### Alternative: Makefile

If you prefer not to learn Ansible, the Makefile approach offers excellent modularity:

```bash
# Quick minimal setup
make core neovim

# Full setup later
make emacs embedded optional
```

### Bootstrap Script

Great for quick, one-off setups when you need a system running fast.

## Advanced Usage

### Pre-seeding Configuration

Create a repository with all three automation files plus your configuration:

```
your-devenv-repo/
├── bootstrap-devenv.sh
├── bootstrap-config.sh
├── Makefile
├── devenv-setup.yml
└── README.md
```

Then on a new VM:
```bash
curl -fsSL your-repo-url/bootstrap-devenv.sh | bash
```

### Adding Custom Steps

Edit the appropriate file for your method:

**Bootstrap Script**: Add functions and call them in `main()`

**Makefile**: Add new targets and dependencies

**Ansible**: Add new tasks to the playbook

### Example: Adding ARM Toolchain

**Makefile**:
```makefile
arm-toolchain:
	@echo "Installing ARM GCC toolchain..."
	sudo apt-get install -y gcc-arm-none-eabi gdb-multiarch
	@echo "ARM toolchain installed"
```

**Ansible** (add to tasks):
```yaml
- name: Install ARM GCC toolchain
  apt:
    name:
      - gcc-arm-none-eabi
      - gdb-multiarch
    state: present
```

## Troubleshooting

### Neovim plugins not installing

```bash
# Clear Neovim data and retry
rm -rf ~/.local/share/nvim
nvim
```

### Emacs/Spacemacs packages failing

```bash
# Clear package cache
rm -rf ~/.emacs.d/.cache
rm -rf ~/.emacs.d/elpa
emacs
```

### Serial port access denied

```bash
# Verify group membership
groups
# Should show dialout

# If not, add manually and log out/in
sudo usermod -a -G dialout $USER
```

### CLANG not found after installation

```bash
# Check alternatives
sudo update-alternatives --config clang

# Or set manually
export PATH="/usr/bin:$PATH"
```

## Repository Structure

```
devenv-setup/
├── bootstrap-devenv.sh      # All-in-one shell script
├── bootstrap-config.sh      # Configuration file for bootstrap
├── Makefile                 # Modular installation targets
├── devenv-setup.yml         # Ansible playbook
└── README.md                # This file
```

## Contributing

Improvements welcome! Key areas:

1. Support for additional Ubuntu versions
2. More embedded toolchains (PlatformIO, ESP-IDF, etc.)
3. Additional editor configurations
4. Better error handling
5. Testing scripts

## License

MIT License - Feel free to modify and use for your needs.

## Author

Created for streamlining embedded development VM setup with consistent Neovim and Emacs configurations across Ubuntu 22.04 and 24.04 systems.
