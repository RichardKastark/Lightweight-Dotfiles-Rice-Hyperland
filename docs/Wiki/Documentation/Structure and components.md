# Rice Structure & Components

This document outlines the high-level architecture and components that constitute this lightweight Arch Linux + Hyprland environment.

---

## 1. Base System Architecture
* **Distribution:** Arch Linux (rolling release)
* **Disk Encryption:** LUKS via `cryptsetup`
* **Filesystem:** Btrfs with Subvolumes and Snapper snapshot support via `btrfs-progs`
* **Display Protocols:** Wayland natively, with `xorg-xwayland` for legacy compatibility
* **Security & Network:** OpenSSL, NetworkManager
* **Bootloader:** GRUB + `efibootmgr` with `grub-btrfs` snapshot boot entries
* **Session Greeter:** `greetd` + `tuigreet` configured at `/etc/greetd/config.toml`

---

## 2. Graphical Rice Components

### Core Daemons & Hardware Integration
* **Networking:** `NetworkManager` + Wi-Fi connection notify script
* **Bluetooth:** `bluez` + `bluez-utils`
* **Audio Server:** `pipewire`, `wireplumber`, and `alsa-utils`
* **Brightness & Media Controls:** `brightnessctl`, `playerctl`
* **Power Management:** `power-profiles-daemon` with automatic AC/Battery udev rules

### Desktop Portals & Secrets
* **Portals:** `xdg-desktop-portal`, `xdg-desktop-portal-hyprland`, `xdg-desktop-portal-gtk`, `xdg-desktop-portal-termfilechooser`
* **Keyring & Polkit:** `gnome-keyring` (secret store for Wi-Fi passphrases) and `hyprpolkitagent` (graphical elevation dialog)

### User Interface & Theming
* **Window Manager:** `hyprland` (configured with modular Lua scripts in `~/.config/hypr/`)
* **Color Engine:** `matugen` (Material Design 3 palette generated from active wallpaper)
* **Status Bar:** `waybar` (managed via systemd user service `waybar.service`)
* **Launcher & Menus:** `rofi-wayland` with `rofi-calc`, `rofi-emoji`, Wi-Fi, and Bluetooth scripts
* **Notifications:** `mako`
* **OSD Overlay:** `wob` (volume and brightness overlay bars)
* **Power Menu:** `wlogout` (clean 5-button layout)
* **Lockscreen & Idle:** `hyprlock` and `hypridle`
* **Wallpaper Daemon:** `awww`
* **Terminal Emulators:** `foot` (primary) and `kitty` (secondary)
* **File Manager:** `yazi` with rich terminal image/video previews
* **Music Player:** `mpd` and `rmpc`
* **Terminal Info:** `fastfetch` with custom rounded box and Arch ASCII logo
