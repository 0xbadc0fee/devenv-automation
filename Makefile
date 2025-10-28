# Makefile for Ubuntu Development Environment Setup
# Supports: Ubuntu 22.04 and 24.04
#
# Usage:
#   make all          - Complete installation
#   make core         - Install core packages only
#   make neovim       - Install and configure Neovim
#   make emacs        - Install and configure Emacs/Spacemacs
#   make embedded     - Install embedded development tools
#   make clean        - Remove temporary files
#   make backup       - Backup current configurations

.PHONY: all core neovim emacs embedded optional clean backup help

# Configuration
GITHUB_USER ?= 0xbadc0fee
REPO_BASE = https://github.com/$(GITHUB_USER)
BACKUP_DIR = $(HOME)/.config-backups/$(shell date +%Y%m%d-%H%M%S)

# Colors
RED = \033[0;31m
GREEN = \033[0;32m
YELLOW = \033[1;33m
BLUE = \033[0;34m
NC = \033[0m

help:
	@echo "$(BLUE)Ubuntu Development Environment Setup$(NC)"
	@echo ""
	@echo "$(GREEN)Available targets:$(NC)"
	@echo "  make all          - Complete installation (recommended)"
	@echo "  make core         - Install core development packages"
	@echo "  make gcc          - Install GCC toolchain"
	@echo "  make clang        - Install CLANG/LLVM toolchain"
	@echo "  make neovim       - Install and configure Neovim"
	@echo "  make emacs        - Install and configure Emacs/Spacemacs"
	@echo "  make embedded     - Install embedded development tools"
	@echo "  make optional     - Install optional tools"
	@echo "  make backup       - Backup existing configurations"
	@echo "  make clean        - Clean temporary files"
	@echo ""
	@echo "$(YELLOW)Configuration:$(NC)"
	@echo "  Set GITHUB_USER=<username> to use your repositories"
	@echo "  Example: make all GITHUB_USER=0xbadc0fee"

all: backup core gcc neovim emacs embedded optional
	@echo "$(GREEN)Setup complete!$(NC)"
	@echo "$(YELLOW)Next steps:$(NC)"
	@echo "  1. Log out and back in"
	@echo "  2. Run 'nvim' to complete plugin installation"
	@echo "  3. Run 'emacs' to complete package installation"

backup:
	@echo "$(BLUE)Creating backup of existing configurations...$(NC)"
	@mkdir -p $(BACKUP_DIR)
	@if [ -d $(HOME)/.config/nvim ]; then \
		cp -r $(HOME)/.config/nvim $(BACKUP_DIR)/nvim; \
		echo "$(GREEN)Backed up Neovim config$(NC)"; \
	fi
	@if [ -d $(HOME)/.emacs.d ]; then \
		cp -r $(HOME)/.emacs.d $(BACKUP_DIR)/emacs.d; \
		echo "$(GREEN)Backed up Emacs config$(NC)"; \
	fi
	@if [ -f $(HOME)/.spacemacs ]; then \
		cp $(HOME)/.spacemacs $(BACKUP_DIR)/spacemacs; \
		echo "$(GREEN)Backed up Spacemacs config$(NC)"; \
	fi

core:
	@echo "$(BLUE)Installing core development packages...$(NC)"
	sudo apt-get update
	sudo apt-get install -y \
		build-essential \
		git \
		curl \
		wget \
		unzip \
		ripgrep \
		fd-find \
		xclip \
		python3 \
		python3-pip \
		cmake \
		pkg-config \
		libssl-dev
	@echo "$(GREEN)Core packages installed$(NC)"

gcc:
	@echo "$(BLUE)Installing GCC development tools...$(NC)"
	sudo apt-get install -y \
		gcc \
		g++ \
		make \
		gcc-multilib \
		g++-multilib \
		gdb \
		valgrind
	@gcc --version
	@echo "$(GREEN)GCC tools installed$(NC)"

clang:
	@echo "$(BLUE)Installing CLANG/LLVM tools...$(NC)"
	@if grep -q "22.04" /etc/os-release; then \
		sudo apt-get install -y clang-14 lldb-14 lld-14 clang-format-14 clang-tidy-14; \
		sudo update-alternatives --install /usr/bin/clang clang /usr/bin/clang-14 100; \
	elif grep -q "24.04" /etc/os-release; then \
		sudo apt-get install -y clang-18 lldb-18 lld-18 clang-format-18 clang-tidy-18; \
		sudo update-alternatives --install /usr/bin/clang clang /usr/bin/clang-18 100; \
	fi
	@clang --version
	@echo "$(GREEN)CLANG tools installed$(NC)"

neovim:
	@echo "$(BLUE)Installing Neovim...$(NC)"
	@cd /tmp && curl -LO https://github.com/neovim/neovim/releases/latest/download/nvim-linux64.tar.gz
	@sudo rm -rf /opt/nvim-linux64 2>/dev/null || true
	@sudo tar -C /opt -xzf /tmp/nvim-linux64.tar.gz
	@sudo ln -sf /opt/nvim-linux64/bin/nvim /usr/local/bin/nvim
	@nvim --version | head -n 1
	@echo "$(GREEN)Neovim installed$(NC)"
	@echo "$(BLUE)Configuring Neovim...$(NC)"
	@if [ -d $(HOME)/.config/nvim ]; then \
		mv $(HOME)/.config/nvim $(HOME)/.config/nvim.backup.$$(date +%s); \
	fi
	@git clone $(REPO_BASE)/kickstart.nvim.git $(HOME)/.config/nvim
	@echo "$(GREEN)Neovim configured$(NC)"

emacs:
	@echo "$(BLUE)Installing Emacs...$(NC)"
	@if grep -q "22.04" /etc/os-release; then \
		sudo add-apt-repository -y ppa:kelleyk/emacs; \
		sudo apt-get update; \
		sudo apt-get install -y emacs28; \
	elif grep -q "24.04" /etc/os-release; then \
		sudo apt-get install -y emacs; \
	fi
	@emacs --version | head -n 1
	@echo "$(GREEN)Emacs installed$(NC)"
	@echo "$(BLUE)Configuring Spacemacs...$(NC)"
	@if [ -d $(HOME)/.emacs.d ]; then \
		mv $(HOME)/.emacs.d $(HOME)/.emacs.d.backup.$$(date +%s); \
	fi
	@git clone https://github.com/syl20bnr/spacemacs $(HOME)/.emacs.d
	@if [ -d $(HOME)/.spacemacs.d ]; then \
		mv $(HOME)/.spacemacs.d $(HOME)/.spacemacs.d.backup.$$(date +%s); \
	fi
	@git clone $(REPO_BASE)/dotspacemacs.git $(HOME)/.spacemacs.d
	@echo "$(GREEN)Spacemacs configured$(NC)"

embedded:
	@echo "$(BLUE)Installing embedded development tools...$(NC)"
	sudo apt-get install -y \
		minicom \
		screen \
		picocom \
		openocd \
		gdb-multiarch
	@sudo usermod -a -G dialout $(USER)
	@echo "$(GREEN)Embedded tools installed$(NC)"
	@echo "$(YELLOW)Log out and back in for dialout group access$(NC)"

optional:
	@echo "$(BLUE)Installing optional tools...$(NC)"
	sudo apt-get install -y \
		tmux \
		htop \
		tree \
		jq \
		shellcheck \
		nodejs \
		npm
	@echo "$(GREEN)Optional tools installed$(NC)"

clean:
	@echo "$(BLUE)Cleaning temporary files...$(NC)"
	@rm -f /tmp/nvim-linux64.tar.gz
	@echo "$(GREEN)Cleanup complete$(NC)"

.PHONY: version-check
version-check:
	@echo "$(BLUE)System Information:$(NC)"
	@echo "OS: $$(grep PRETTY_NAME /etc/os-release | cut -d'"' -f2)"
	@echo "Kernel: $$(uname -r)"
	@if command -v nvim >/dev/null; then \
		echo "Neovim: $$(nvim --version | head -n1)"; \
	else \
		echo "Neovim: Not installed"; \
	fi
	@if command -v emacs >/dev/null; then \
		echo "Emacs: $$(emacs --version | head -n1)"; \
	else \
		echo "Emacs: Not installed"; \
	fi
	@if command -v gcc >/dev/null; then \
		echo "GCC: $$(gcc --version | head -n1)"; \
	else \
		echo "GCC: Not installed"; \
	fi
