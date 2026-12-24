# Step-by-Step Installation Guide

This document explains the interactive installation process and how to configure this lightweight Wayland rice manually or automatically using the included `install.sh` script.

---

## 🚀 Quick Automated Installation

```bash
# 1. Clone this repository (ultra-lightweight, <300 KB)
git clone https://github.com/RichardKastark/Lightweight-Dotfiles-Rice-Hyperland.git
cd Lightweight-Dotfiles-Rice-Hyperland

# 2. Run the interactive installer
./install.sh
```

> **Note:** The installer asks for confirmation at each stage before making changes, creates an automated timestamped backup of your current `~/.config`, and prompts for `sudo` only when configuring system files.

---

## 🛠️ Detailed Installation Stages (What the Installer Does)

### 1. User Directory & Configuration Backup
- Creates a timestamped backup: `~/.config.backup-YYYYMMDD-HHMMSS/`
- Updates XDG user directories:
  ```bash
  xdg-user-dirs-update
  ```

### 2. Lightweight Display Manager (greetd + tuigreet)
- Deploys the greeter configuration and systemd service drop-in:
  ```bash
  sudo mkdir -p /etc/greetd
  sudo cp root_configs/etc/greetd/config.toml /etc/greetd/config.toml
  sudo mkdir -p /etc/systemd/system/greetd.service.d
  sudo cp root_configs/etc/systemd/system/greetd.service.d/override.conf /etc/systemd/system/greetd.service.d/override.conf
  sudo systemctl enable greetd.service
  ```

### 3. Networking & Desktop Notifications
- Installs NetworkManager and deploys the Wi-Fi connection dispatcher notification script:
  ```bash
  sudo pacman -S --needed networkmanager
  sudo systemctl enable NetworkManager
  sudo mkdir -p /etc/NetworkManager/dispatcher.d
  sudo cp root_configs/etc/NetworkManager/dispatcher.d/50-wifi-notify /etc/NetworkManager/dispatcher.d/50-wifi-notify
  sudo chmod +x /etc/NetworkManager/dispatcher.d/50-wifi-notify
  ```

### 4. Audio Architecture (PipeWire)
- Deploys PipeWire, WirePlumber, and ALSA integration:
  ```bash
  sudo pacman -S --needed pipewire pipewire-pulse wireplumber alsa-utils
  systemctl --user enable pipewire pipewire-pulse wireplumber
  ```

### 5. Bluetooth & Hardware Ports
- Installs Bluetooth daemon and USB/storage handling:
  ```bash
  sudo pacman -S --needed bluez bluez-utils usbutils udisks2
  sudo systemctl enable bluetooth
  ```

### 6. Authentication & Keyring Agent
- Installs GNOME Keyring (secret agent for Wi-Fi passwords) and Hyprpolkitagent (graphical elevation prompts):
  ```bash
  sudo pacman -S --needed gnome-keyring hyprpolkitagent
  systemctl --user enable gnome-keyring-daemon.service
  systemctl --user enable --now hyprpolkitagent.service
  ```

### 7. AUR Helper (Paru / Yay)
- Detects if `paru` or `yay` is present. If missing, prompts to build and install either from source.
- Installs necessary AUR packages:
  ```bash
  paru -S --needed wlogout xdg-desktop-portal-termfilechooser
  ```

### 8. Core Rice Packages & Utilities
- Installs all graphical utilities, window manager, fonts, and preview helpers:
  ```bash
  sudo pacman -S --needed hyprland waybar mako foot fish hyprlock hypridle hyprsunset \
    brightnessctl playerctl power-profiles-daemon wl-clipboard cliphist grim slurp satty \
    wf-recorder fastfetch btop imagemagick bash-completion gedit rofi-wayland matugen \
    mpd awww rmpc pamixer libnotify xdg-desktop-portal xdg-desktop-portal-hyprland \
    xdg-desktop-portal-gtk ffmpeg jq fd ripgrep fzf poppler xsel wob cava \
    ttf-jetbrains-mono-nerd noto-fonts-emoji noto-fonts-cjk
  ```

### 9. Deploy User Dotfiles
- Copies `.config/` directories into `~/.config/`.
- Deploys shell environments `~/.bashrc` and `~/.inputrc`.
- Dynamically substitutes `/home/richard` occurrences in `bookmarks` and `termfilechooser` to match your active user account.
- Enables the Waybar user service:
  ```bash
  systemctl --user enable waybar.service
  ```

### 10. Wallpapers Pack Setup
- Downloads the dedicated high-definition wallpaper pack into `~/Pictures/Wallpapers` from its dedicated GitHub repository:
  ```bash
  git clone --depth 1 https://github.com/RichardKastark/Arch_Wallpapers.git ~/Pictures/Wallpapers
  ```
- Dynamically initializes the Matugen color scheme and sets the active wallpaper symlink:
  ```bash
  matugen image ~/Pictures/Wallpapers/painting.jpg
  ```

### 11. Local Music Player (MPD + RMPC)
- Initializes MPD local playlists and database file:
  ```bash
  mkdir -p ~/.local/share/mpd/playlists
  touch ~/.local/share/mpd/database
  systemctl --user enable --now mpd.service
  ```

### 12. Hardware Optimization & Power Rules
- Deploys system shutdown timeout (15s limit) and Udev rule for automatic battery/AC profile switching:
  ```bash
  sudo mkdir -p /etc/systemd/system.conf.d
  sudo cp root_configs/etc/systemd/system.conf.d/timeout.conf /etc/systemd/system.conf.d/timeout.conf
  sudo cp root_configs/etc/udev/rules.d/99-power-profile.rules /etc/udev/rules.d/99-power-profile.rules
  sudo udevadm control --reload-rules && sudo udevadm trigger
  ```

### 13. Optional Functional User Applications (Productivity & Utilities)
- You can optionally install daily productivity tools, media view plugins, and maintenance utilities:
  ```bash
  sudo pacman -S --needed nwg-displays 7zip unzip unrar gdu duf powertop reflector \
    flatseal qalculate-gtk mpv gthumb gst-plugins-ugly gst-libav libreoffice-fresh
  ```
  And optional AUR packages:
  ```bash
  paru -S --needed visual-studio-code-bin google-chrome masterpdfeditor
  ```


---

## 🔄 Finalizing the Installation

Once installation completes, reload Hyprland or reboot your machine:
```bash
hyprctl reload
# Or reboot:
sudo reboot
```
