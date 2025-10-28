# Quick Start Guide - Ubuntu Development Environment

## TL;DR - Get Started in 60 Seconds

### Fastest Method (One Command):

```bash
# Download and run bootstrap script
curl -fsSL <your-github-url>/bootstrap-devenv.sh | bash
```

### Recommended Method (Best Long-term):

```bash
# 1. Install Ansible
sudo apt-get update && sudo apt-get install -y ansible

# 2. Get the playbook
wget <your-github-url>/devenv-setup.yml

# 3. Run it
ansible-playbook -i localhost, -c local --ask-become-pass devenv-setup.yml
```

### Most Control (Selective Installation):

```bash
# 1. Get the Makefile
wget <your-github-url>/Makefile

# 2. Install what you need
make neovim emacs embedded
```

## What You Get

✅ **Neovim** with your kickstart.nvim config  
✅ **Emacs/Spacemacs** with your dotspacemacs  
✅ **GCC toolchain** for embedded development  
✅ **Optional CLANG/LLVM** toolchain  
✅ **Embedded tools** (minicom, openocd, gdb-multiarch)  
✅ **Development utilities** (ripgrep, fd, tmux, etc.)  

## My Recommendation for You

Based on your frequent VM setup workflow, use the **Ansible approach**:

### Step 1: Create a GitHub repo with these files

```bash
your-devenv-automation/
├── devenv-setup.yml       # Ansible playbook (primary)
├── bootstrap-devenv.sh    # Backup/quick method
├── Makefile               # Alternative modular method
└── README.md
```

### Step 2: On each new VM, run:

```bash
# Install Ansible (one-time per VM)
sudo apt-get update && sudo apt-get install -y ansible git

# Clone your automation repo
git clone https://github.com/0xbadc0fee/devenv-automation.git
cd devenv-automation

# Run the playbook
ansible-playbook -i localhost, -c local --ask-become-pass devenv-setup.yml
```

### Step 3: Complete the setup

```bash
# Log out and back in (for serial port access)
logout

# After login, finalize Neovim
nvim
# Wait for plugins to install, then exit

# Finalize Emacs (if installed)
emacs
# Wait for packages to install
```

**Done!** Your development environment is ready.

## Why Ansible?

1. **Idempotent**: Run it multiple times safely - it won't break
2. **Fast**: Only changes what needs changing
3. **Declarative**: Clear description of desired state
4. **Customizable**: Easy to add/remove components
5. **Version Controlled**: Track your setup over time
6. **Scalable**: Apply to multiple VMs instantly

## Customization Examples

### Skip Emacs installation:

```bash
ansible-playbook ... --extra-vars "install_emacs=false"
```

### Use your own GitHub repos:

```bash
ansible-playbook ... --extra-vars "github_user=your-username"
```

### Minimal installation (just Neovim + GCC):

Edit `devenv-setup.yml` and set:
```yaml
vars:
  install_clang: false
  install_emacs: false
  install_embedded_tools: false
  install_optional_tools: false
```

## Time Estimates

- **Bootstrap Script**: ~5-10 minutes (depending on selections)
- **Makefile**: ~2-8 minutes (depending on targets)
- **Ansible Playbook**: ~5-10 minutes (complete setup)
- **Manual Plugin Installation** (Neovim): ~2-3 minutes
- **Manual Package Installation** (Emacs): ~5-10 minutes

**Total time to fully configured system**: ~15-20 minutes

Compare to your current manual process: probably 45-60+ minutes

## Priority Setup (Neovim + Emacs Only)

If you just need your editors configured quickly:

```bash
# Using Makefile
make neovim emacs

# Using Ansible (disable other components)
ansible-playbook ... --extra-vars "install_embedded_tools=false install_optional_tools=false"
```

## Next Steps After Setup

1. **Verify everything works**:
   ```bash
   nvim --version
   emacs --version
   gcc --version
   ```

2. **Test your configuration**:
   ```bash
   nvim test.c
   # Your keybindings should work
   ```

3. **Update your repos as needed**:
   ```bash
   cd ~/.config/nvim && git pull
   cd ~/.spacemacs.d && git pull
   ```

4. **Add VM-specific customization**:
   ```bash
   # Local overrides in ~/.config/nvim/lua/custom/
   # or ~/.spacemacs.d/init.el
   ```

## Pro Tips

1. **Keep a "golden" VM**: Set up once perfectly, then snapshot it
2. **Version your automation**: Track changes to your setup scripts
3. **Test changes in a VM first**: Before applying to production
4. **Document customizations**: Add comments in the automation files
5. **Regular updates**: Pull latest from your config repos weekly

## Questions?

- Neovim not starting? Check `~/.config/nvim/` for errors
- Emacs packages failing? Delete `~/.emacs.d/.cache` and retry
- Serial port access denied? Log out and back in (dialout group)
- CLANG not found? Run `sudo update-alternatives --config clang`
