# DOTFILES

My personal Linux dotfiles configuration v1.0

A complete setup for a modern Linux development environment with:
- **Window Managers**: Awesome, BSPWM, Openbox
- **Terminal & Shell**: Kitty, Ghostty, Zsh (plain, no framework)
- **Editor**: Neovim with LSP, DAP, Treesitter
- **UI Enhancements**: Polybar, Starship, Picom compositor
- **Customization**: Multiple themes for Awesome WM, custom fonts

---

## 📋 Prerequisites

- Linux (tested on Fedora / Arch-based distributions)
- `git` and `curl` installed
- `zsh` installed (plain zsh — **no** Oh My Zsh)
- Zsh plugins: `zsh-autosuggestions` and `zsh-syntax-highlighting`
  (`sudo dnf install zsh-autosuggestions zsh-syntax-highlighting`)
- For Neovim setup: `nvim 0.9+`

## 🚀 Quick Installation

Run the automated installation script:

```bash
./install.sh
```

This script will:
1. Check prerequisites and install the Zsh plugins
2. Set up the shell, terminal and prompt configs
3. Guide you through optional component installations

Or follow the [Manual Installation](#manual-installation) section below.

## 📂 Directory Structure

```
dotfiles/
├── nvim/              # Neovim configuration (LSP, DAP, Treesitter)
├── awesome/           # Awesome WM configs with multiple themes
├── bspwm/             # BSPWM window manager setup
├── openbox/           # Openbox WM with custom scripts
├── kde-touchpad-lid-fix/ # Fix: touchpad apagado al cerrar la tapa (KDE Plasma)
├── fonts/             # Custom fonts (Iosevka, Azuki, etc.)
├── config.ghostty     # Ghostty terminal config
├── kitty.conf         # Kitty terminal config
├── picom.conf         # Compositor configuration
├── starship.toml      # Starship prompt configuration
└── README.md          # This file
```

## 🔧 Manual Installation

### Install Zsh and Plugins (Fedora)

No framework: `.zshrc` is plain zsh (completion via `compinit`, no Oh My Zsh).
Just install zsh and the two plugins from the distro packages:

```bash
sudo dnf install zsh zsh-autosuggestions zsh-syntax-highlighting
```

They are sourced directly from the system paths at the bottom of `~/.zshrc`
(syntax highlighting must stay last):

```bash
ZSH_AUTOSUGGEST_STRATEGY=(history)
ZSH_AUTOSUGGEST_BUFFER_MAX_SIZE=20
[[ -r /usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh ]] \
  && source /usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh

# Always last
[[ -r /usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh ]] \
  && source /usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
```

Other distributions ship the same files under `/usr/share/...`
(Arch: `pacman -S zsh-autosuggestions zsh-syntax-highlighting`).

### Install Configuration Files

Create symbolic links in your home directory:

```bash
# Shell
ln -sf ~/dotfiles/.zshrc ~/.zshrc

# Neovim
ln -sf ~/dotfiles/nvim ~/.config/nvim

# Terminal emulators
ln -sf ~/dotfiles/kitty.conf ~/.config/kitty/kitty.conf
ln -sf ~/dotfiles/config.ghostty ~/.config/ghostty/config

# Starship prompt
ln -sf ~/dotfiles/starship.toml ~/.config/starship.toml

# Window Managers (choose one or more)
ln -sf ~/dotfiles/awesome ~/.config/awesome
ln -sf ~/dotfiles/bspwm ~/.config/bspwm
ln -sf ~/dotfiles/openbox ~/.config/openbox
```

## 🎨 Awesome WM Themes

Available themes in `awesome/themes/`:
- Blackburn
- Copland
- Dremora
- Holo
- Multicolor
- Powerarrow
- Powerarrow Dark
- Rainbow
- Steamburn
- Vertex

Change theme by editing `awesome/rc.lua`

## 🔌 Neovim Plugins

Managed with Packer. Key plugins:
- **LSP**: Native LSP configuration
- **DAP**: Debugger support
- **Treesitter**: Better syntax highlighting
- **Telescope**: Fuzzy finder
- **Lualine**: Status line
- **Bufferline**: Buffer management
- **Nvim-tree**: File explorer

## 🐧 KDE Plasma fixes

Each fix lives in its own folder and is applied with a single command (no root).

### Touchpad stays off after closing the lid

On HP Pavilion laptops the firmware sends a "touchpad off" event when the lid
closes; Plasma applies it and persists `Enabled=false` in `~/.config/kcminputrc`,
so the touchpad stays dead after waking up. A user service re-enables it when the
system resumes.

```bash
cd ~/Documents/dotfiles/kde-touchpad-lid-fix && ./install.sh
```

Details and uninstall: [kde-touchpad-lid-fix/README.md](kde-touchpad-lid-fix/README.md)

## 📝 Notes

- Tested on Arch Linux (may work on other distributions)
- Customize paths and settings according to your setup
- Some window managers may require additional dependencies

## 📄 License

Feel free to use and modify these dotfiles for your own setup.

