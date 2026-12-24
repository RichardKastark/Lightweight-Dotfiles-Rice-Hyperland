# Lightweight Dotfiles & Rice for Hyprland (Wayland)

A highly optimized, ultra-lightweight tiling window manager environment built on top of **Hyprland** and **Wayland**. This rice focuses strictly on the **KISS (Keep It Simple, Stupid)** philosophy: minimal background daemon processes, clean configuration files, modularity, dynamic Material You theming, and an extremely low memory footprint (<320 MB GUI idle, <1.0–1.2 GB total system).

---

## 📑 Index
1. [Philosophy](#1-philosophy)
2. [Interface Components](#2-interface-components)
3. [Configuration Architecture](#3-configuration-architecture)
4. [Installation Guide](#4-installation-guide)
5. [System-Level Configurations (root_configs/etc)](#5-system-level-configurations-rootsudo-required)
6. [Wallpapers Repository (Decoupled Architecture)](#6-wallpapers-repository-decoupled-architecture)
7. [Git Maintenance & Publishing Workflow](#7-git-maintenance--publishing-workflow)
8. [Documentation Index (docs/)](#8-documentation-index-docs)

---

## 1. Philosophy
* **Minimal RAM Consumption:** Consumes only **~320 MB of RAM** at idle for the entire graphical user interface, keeping total system usage well under **1.0 - 1.2 GB**. Perfect for laptops to preserve battery life and maximize hardware longevity.
* **Centralized Dynamic Palette:** Powered by **Matugen** (Material Design 3 generator). Setting a wallpaper automatically derives and updates the colors of your terminal (Foot, Kitty), status bar (Waybar), app launcher (Rofi), notification daemon (Mako), Neovim, widgets (Wlogout), visualizer (Cava), and lockscreen on-the-fly.
* **KISS (Keep It Simple, Stupid):** No bloated desktop environment suites. Configurations are clean, modular, and human-readable without convoluted script spaghetti.
* **Daemon & Process Efficiency:** Minimal persistent background daemons. We avoid CPU-intensive loops; tasks like battery monitoring run on periodic user systemd timers.
* **Modular Architecture:** Swap components (terminals, editors, launchers) effortlessly without breaking dependencies.
* **Decoupled Wallpapers:** The repository contains only dotfiles (<300 KB total clone size). High-definition wallpapers are housed in a dedicated companion repository to keep this codebase featherweight.

---

## 2. Interface Components

Here is the exact software stack used to build this minimal desktop environment:

| Component / Package | Function & Description |
| :--- | :--- |
| **`Hyprland`** | Dynamic tiling Wayland compositor managing window layouts, borders, and animations. Configured via modular Lua. |
| **`waybar`** | Custom, lightweight status bar managed via systemd user service (`waybar.service`). |
| **`foot`** | Fast and extremely lightweight primary terminal emulator with Kitty image protocol support. |
| **`kitty`** | Secondary GPU-accelerated terminal emulator for heavy workflows and Neovim editing. |
| **`fish`** | Interactive shell with auto-suggestions, syntax highlighting, and clean prompt overrides. |
| **`greetd` + `tuigreet`** | Console-based login manager (TUI) providing a secure graphical handoff on `tty1`. |
| **`mako`** | Lightweight Wayland-native notification daemon. |
| **`rofi-wayland`** | Keyboard-driven application launcher, Wi-Fi menu, Bluetooth pairing, calculator, and clipboard history. |
| **`yazi`** | Modern terminal file manager written in Rust with native openers configured for Gedit, Neovim, VS Code, and PDF tools. |
| **`gedit`** | Default GUI text editor for quick notes, text file editing, and desktop integration. |
| **`mpd` + `rmpc`** | Music Player Daemon background service and modern Rust TUI client for local audio libraries. |
| **`cava`** | Console-based Audio Visualizer synchronized with dynamic Matugen color schemes. |
| **`matugen`** | Dynamic color scheme generator parsing Material Design 3 palettes from wallpapers. |
| **`hyprlock` & `hypridle`** | Native lock screen and system idle management (supports biometric `fprintd` natively). |
| **`hyprsunset`** | Blue light filter utility adjusting monitor color temperature for eye comfort. |
| **`wob`** | Minimalist On-Screen Display overlay showing volume and brightness bars. |
| **`awww`** | Background daemon managing and rendering wallpapers. |
| **`cliphist`** | Clipboard manager storing text and images in a local binary cache. |
| **`wlogout`** | Clean, minimalist 5-button Wayland logout overlay (Lock, Logout, Suspend, Reboot, Shutdown). |
| **`satty` + `grim` + `slurp`** | Lightweight screenshot suite for cropping and marking annotations. |
| **`wf-recorder`** | High-performance screen recorder supporting system and microphone audio. |
| **`fastfetch`** | Clean terminal system info fetcher with Arch ASCII logo, rounded border layout, and Lua dynamic alignment. |
| **`btop`** | Terminal-based interactive system resource and process monitor. |

### Helper & Decorative CLI Utilities
* **`pamixer`**: CLI audio mixer used by volume scripts.
* **`libnotify`**: Notification utility used by battery, Wi-Fi, and Bluetooth scripts (`notify-send`).
* **`xdg-desktop-portal`** (+ **`-hyprland`**, **`-gtk`**, **`-termfilechooser`**): XDG portals managing screen sharing, GTK settings compatibility, and terminal file dialogs.
* **`pipes.sh`**, **`tty-clock`**, **`unimatrix-git`**, **`cbonsai`**: Lightweight terminal visualizers for customization and aesthetic purposes.
* **Yazi Previews Suite**: `ffmpeg`, `jq`, `fd`, `ripgrep`, `fzf`, `poppler`, `xsel`, `resvg`, `chafa`, and `perl-image-exiftool` for terminal preview utilities.

### Optional Functional User Applications
The interactive installer can optionally install daily productivity applications and system maintenance tools:
* **Display Configuration**: `nwg-displays` (GUI monitor arrangement and workspace routing).
* **System Maintenance & Diagnostics**: `gdu` (fast disk usage analyzer), `duf` (disk and partition viewer), `powertop` (power consumption profiler), `reflector` (pacman mirror ranking), `flatseal` (Flatpak permissions manager).
* **Utilities & Compression**: `qalculate-gtk` (advanced desktop calculator), `7zip`, `unzip`, `unrar` (archive management).
* **Media & Documents**: `mpv` (video player), `gthumb` (image viewer), `libreoffice-fresh` (office suite), `masterpdfeditor` (*AUR*, PDF editor).
* **Development & Web**: `visual-studio-code-bin` (*AUR*), `google-chrome` (*AUR*).


---

## 3. Configuration Architecture

The repository is structured to match the standard directory layout for easy installation:

* `.config/`: User-level application configurations. Place directly in your home directory config (`~/.config/`).
* Home files (`.bashrc`, `.inputrc`): Shell configuration files placed directly in your user root home directory (`~/`).
* `root_configs/`: System-level configuration files outside the home directory (specifically inside `/etc/`).
* `docs/`: Comprehensive technical documentation, alternatives, component breakdowns, and wiki guides.

### Preferred Text Editor Customization
In `.config/hypr/aplications.lua`, you can customize your preferred text editor:
```lua
editor = "kitty nvim"
```
Change this string to whatever terminal or GUI text editor you prefer (e.g. `"gedit"`, `"foot -e nano"`, `"code"`). The keybind `SUPER + N` in `keybinds.lua` will automatically execute your chosen editor.

### File Associations & Default Editor (gedit)
This rice includes `~/.config/mimeapps.list` to configure default file associations. Plain text files, markdown documents, and code files default to **gedit** (`org.gnome.gedit.desktop`).

### Systemd User Services (Waybar & Battery Monitor)
Waybar and battery alerts are managed through systemd user units:
```bash
systemctl --user enable waybar.service
systemctl --user enable --now battery-check.timer
```

---

## 4. Installation Guide

### Option A: Automatic Installation (Recommended)

The interactive `install.sh` script backs up existing configurations, installs pacman and AUR dependencies (supporting `paru` and `yay`), copies all dotfiles, applies dynamic username substitutions, deploys root optimizations, and prompts to clone the wallpaper pack from GitHub.

```bash
# 1. Clone this repository (<300 KB clone size)
git clone https://github.com/RichardKastark/Lightweight-Dotfiles-Rice-Hyperland.git
cd Lightweight-Dotfiles-Rice-Hyperland

# 2. Make executable and run
chmod +x install.sh
./install.sh
```

---

### Option B: Manual Installation

#### Step 1: Install Official Repository Packages
```bash
sudo pacman -S --needed \
  hyprland waybar mako foot kitty fish greetd greetd-tuigreet hyprlock hypridle hyprsunset \
  brightnessctl playerctl power-profiles-daemon networkmanager bluez bluez-utils usbutils udisks2 \
  wl-clipboard cliphist grim slurp satty wf-recorder fastfetch btop imagemagick bash-completion \
  gedit rofi-wayland rofi-calc rofi-emoji matugen mpd awww rmpc pamixer libnotify \
  xdg-desktop-portal xdg-desktop-portal-hyprland xdg-desktop-portal-gtk ffmpeg jq fd ripgrep \
  fzf poppler xsel resvg chafa perl-image-exiftool wob cava \
  ttf-jetbrains-mono-nerd noto-fonts-emoji noto-fonts-cjk
```

#### Step 2: Install AUR Packages
Using `paru` or `yay`:
```bash
paru -S --needed wlogout xdg-desktop-portal-termfilechooser pipes.sh tty-clock unimatrix-git cbonsai
```

#### Step 3: Deploy Dotfiles
```bash
mkdir -p ~/.config
cp -r .config/* ~/.config/
cp .bashrc ~/
cp .inputrc ~/

# Enable systemd user units
systemctl --user enable --now waybar.service
systemctl --user enable --now battery-check.timer
```

#### Step 4: Music Player Setup (MPD & RMPC)
```bash
mkdir -p ~/.local/share/mpd/playlists
touch ~/.local/share/mpd/database
systemctl --user enable --now mpd.service
```

---

## 5. System-Level Configurations (Root/Sudo Required)

These templates reside under `root_configs/etc/` and optimize system startup, timeouts, and hardware behavior:

1. **Lightweight Login (greetd/tuigreet):**
   ```bash
   sudo mkdir -p /etc/greetd /etc/systemd/system/greetd.service.d
   sudo cp root_configs/etc/greetd/config.toml /etc/greetd/config.toml
   sudo cp root_configs/etc/systemd/system/greetd.service.d/override.conf /etc/systemd/system/greetd.service.d/override.conf
   sudo systemctl enable greetd.service
   ```

2. **Network Wi-Fi Notifications:**
   ```bash
   sudo mkdir -p /etc/NetworkManager/dispatcher.d
   sudo cp root_configs/etc/NetworkManager/dispatcher.d/50-wifi-notify /etc/NetworkManager/dispatcher.d/50-wifi-notify
   sudo chmod +x /etc/NetworkManager/dispatcher.d/50-wifi-notify
   ```

3. **Shutdown Timeout (15s limit to prevent hangs):**
   ```bash
   sudo mkdir -p /etc/systemd/system.conf.d
   sudo cp root_configs/etc/systemd/system.conf.d/timeout.conf /etc/systemd/system.conf.d/timeout.conf
   ```

4. **ZRAM Memory Compression (zstd in RAM):**
   ```bash
   sudo cp root_configs/etc/systemd/zram-generator.conf /etc/systemd/zram-generator.conf
   ```

5. **Automatic Power Profiles (Udev rules):**
   ```bash
   sudo cp root_configs/etc/udev/rules.d/99-power-profile.rules /etc/udev/rules.d/99-power-profile.rules
   sudo udevadm control --reload-rules && sudo udevadm trigger
   ```

---

## 6. Wallpapers Repository (Decoupled Architecture)

High-definition wallpapers are housed in a dedicated companion repository so the dotfiles repository remains lightweight (<300 KB):

```bash
# Clone the wallpapers pack directly into your Pictures directory
git clone --depth 1 https://github.com/RichardKastark/Arch_Wallpapers.git ~/Pictures/Wallpapers

# Initialize Matugen palette
matugen image ~/Pictures/Wallpapers/painting.jpg
```

Press **`SUPER + W`** at any time to open the Rofi wallpaper picker and dynamically update the system theme.

---

## 7. Git Maintenance & Publishing Workflow

To synchronize active configurations and push changes to GitHub cleanly:

```bash
# 1. Run the synchronization script
python3 /home/richard/Sync/Code/Scripts/Github_scripts/arch_system.py

# 2. Review and commit
cd /home/richard/Sync/Code/GitHub/Arch_Rice
git status
git add .
git commit -m "Update: latest dotfiles and documentation"
git push origin main
```

For complete instructions and wallpaper maintenance, see [GIT_WORKFLOW.md](GIT_WORKFLOW.md).

---

## 8. Documentation Index (docs/)

All technical documentation has been translated into universal English and organized in the `docs/` directory:

* **[docs/Alternatives.md](docs/Alternatives.md):** Complete catalog of lightweight alternatives for every component (drivers, window managers, launchers, office, tools).
* **[docs/System Arch Linux Aplications and Configs.md](docs/System%20Arch%20Linux%20Aplications%20and%20Configs.md):** Full inventory of all installed system packages, kernel parameters, and ricing components.
* **[docs/install.md](docs/install.md):** Step-by-step breakdown of manual installation commands.
* **[docs/Wiki/Documentation/Keybinds.md](docs/Wiki/Documentation/Keybinds.md):** Complete reference of Hyprland keyboard shortcuts.
* **[docs/Wiki/Documentation/Detailed_Rice_Documentation.md](docs/Wiki/Documentation/Detailed_Rice_Documentation.md):** In-depth technical architecture breakdown and idle memory benchmarks.
* **[docs/Wiki/Guides/](docs/Wiki/Guides/):** Practical guides on customizing fonts/cursors, hiding unwanted launcher shortcuts, and silencing boot logs.
