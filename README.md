# Lightweight Dotfiles & Rice for Hyprland (Wayland)

A highly optimized, ultra-lightweight tiling window manager environment built on top of **Hyprland** and **Wayland**. This rice focuses on the KISS (Keep It Simple, Stupid) philosophy: minimal daemon processes, simple configuration files, modularity, and an extremely low memory footprint.

---

## Index
1. [Philosophy](#philosophy)
2. [Interface Components](#interface-components)
3. [Configuration Architecture](#configuration-architecture)
4. [Installation Guide](#installation-guide)
5. [System-Level Configurations (Root/Sudo required)](#system-level-configurations-rootsudo-required)
6. [Repository Wiki Guides](#repository-wiki-guides)

---

## 1. Philosophy
*   **Minimal RAM Consumption:** Consumes only **~320 MB of RAM** at idle for the entire graphical user interface, keeping the overall system idle usage well under your target threshold of 1.0 - 1.2 GB.
*   **Centralized Dynamic Color Palette:** Powered by **Matugen** (Material Design 3 color generator). When you change your wallpaper, the colors of your terminal, status bar, app launcher, notification daemon, Neovim, and widgets update automatically to match.
*   **KISS & Modularity:** No overly complicated or intertwined bash scripts. Every configuration file is clean, modular, and easy to read, modify, or swap out.
*   **Daemon Efficiency:** We avoid CPU-draining loops. For example, battery monitoring is run via a systemd timer rather than a persistent background loop, waking up periodically to do its check and then exiting.

---

## 2. Interface Components

Here is the exact software stack used to build this minimal desktop environment:

| Component / Package | Function & Description |
| :--- | :--- |
| **`Hyprland`** | Tiling Wayland compositor managing window layouts, borders, and animations. Configured via Lua. |
| **`waybar`** | Custom, lightweight status bar showing workspaces, battery, network, and clock. |
| **`foot`** | Fast and extremely lightweight terminal emulator with kitty image protocol support. |
| **`fish`** | Interactive and user-friendly shell with auto-suggestions and syntax highlighting. |
| **`greetd` + `tuigreet`** | Console-based login manager (TUI) providing a secure graphical handoff. |
| **`mako`** | Lightweight Wayland-native notification daemon. |
| **`rofi-wayland`** | Keyboard-driven application launcher and custom menu engine. |
| **`yazi`** | Blazing fast terminal file manager written in Rust. |
| **`gedit`** | Default GUI text editor for quick notes and text file modifications. |
| **`mpd`** | Music Player Daemon. Background service managing the music database and playback. |
| **`rmpc`** | Rust Music Player Client. A beautiful, modern, and highly customizable terminal (TUI) music client. |
| **`cava`** | Console-based Audio Visualizer for ALSA, MPD, or PulseAudio/PipeWire. |
| **`matugen`** | Dynamic color scheme generator parsing Material Design 3 palettes from wallpapers. |
| **`hyprlock` & `hypridle`** | Native lock screen and system idle management (supports fprintd natively). |
| **`hyprsunset`** | Blue light filter utility adjusting monitor color temperature. |
| **`wob`** | Minimalist On-Screen Display overlay showing volume and brightness bars. |
| **`awww`** | Background daemon managing and rendering wallpapers. |
| **`cliphist`** | Clipboard manager storing text and images in local cache. |
| **`wlogout`** | Wayland graphical overlay logout menu. |
| **`satty` + `grim` + `slurp`** | Lightweight screenshot suite for cropping and marking annotations. |
| **`wf-recorder`** | High-performance screen recorder supporting system audio and microphone. |
| **`fastfetch` & `btop`** | Terminal-based system info display and system resources monitor. |

---

## 3. Configuration Architecture
The repository is structured to match the standard directory layout for easy installation:

*   `.config/`: User-level application configurations. Place directly in your home directory config (`~/.config/`).
*   Home files (`.bashrc`, `.inputrc`): Shell configuration files to be placed directly in your user root home directory (`~/`).
*   `Root_Configs/`: System-level configuration files outside the home directory (specifically inside `/etc/`). These require administrative permissions (sudo) to be deployed.
*   `Pictures/`: The wallpaper pack used by the dynamic coloring scripts. Place directly in your user root home directory (`~/Pictures/Wallpapers/`).

### Preferred Text Editor Customization
This rice allows you to easily configure your favorite text editor.
In `.config/hypr/aplications.lua`, you will find the following global variable definition:
```lua
editor = "kitty nvim"
```
Change this string to whatever terminal or GUI text editor you prefer (e.g. `"foot -e nano"`, `"code"`). The keybind `SUPER + N` in `keybinds.lua` will automatically execute your chosen editor.

### File Associations & Default Editor (gedit)
This rice includes `~/.config/mimeapps.list` to configure default file associations. By default, plain text files, markdown documents, and other code extensions are mapped to launch with **gedit** (`org.gnome.gedit.desktop`) to provide a clean and straightforward GUI text editing experience.

---

## 4. Installation Guide

This rice offers two installation methods: an automated script that configures everything dynamically (recommended), or a manual step-by-step installation for fine-grained control.

### Option A: Automatic Installation (Recommended)

The easiest way to install this rice is to run the interactive `install.sh` script. It will ask for confirmation before modifying components, back up your current configurations, install pacman and AUR dependencies (supporting both `paru` and `yay`), copy all dotfiles, and dynamically substitute hardcoded usernames and paths to match your local profile.

#### Fast Clone (Excluding Wallpapers)
If you want to avoid downloading the heavy wallpapers folder and make the initial clone instant, you can use Git's **sparse-checkout** to exclude the `Pictures/` directory. The installer will ask you if you want to download them on-the-fly later:

```bash
# Clone without checkout (fast index transfer)
git clone --filter=blob:none --no-checkout https://github.com/RichardKastark/Lightweight-Dotfiles-Rice-Hyperland.git
cd Lightweight-Dotfiles-Rice-Hyperland

# Initialize sparse-checkout and exclude Pictures
git sparse-checkout init --cone
git sparse-checkout set '/*' '!/Pictures/'
git checkout main

# Make the installer executable and run
chmod +x install.sh
./install.sh
```

*(Alternatively, you can do a full clone using: `git clone https://github.com/RichardKastark/Lightweight-Dotfiles-Rice-Hyperland.git`)*

---

### Option B: Manual Installation

If you prefer to configure the system step-by-step, follow these instructions:

#### Step 1: Base Arch Linux Setup
Ensure you have a working base Arch Linux installation with Wayland and your preferred graphics drivers installed.

#### Step 2: Install Repository Packages
Install the core packages and utilities (including **gedit**, **rofi-wayland**, **matugen**, **mpd**, **awww**, and **rmpc** from official repositories):
```bash
sudo pacman -S hyprland waybar mako foot fish greetd greetd-tuigreet hyprlock hypridle hyprsunset brightnessctl playerctl power-profiles-daemon networkmanager bluez bluez-utils usbutils udisks2 wl-clipboard cliphist grim slurp satty wf-recorder fastfetch btop imagemagick bash-completion gedit rofi-wayland matugen mpd awww rmpc
```

Install AUR packages using your favorite AUR helper (e.g., `paru`):
```bash
paru -S wlogout xdg-desktop-portal-termfilechooser
```

#### Step 3: Deploy Home Dotfiles
Clone the repository and copy the configurations to your user's home directory:
```bash
# Clone this repository
git clone https://github.com/RichardKastark/Lightweight-Dotfiles-Rice-Hyperland.git
cd Lightweight-Dotfiles-Rice-Hyperland

# Copy .config files (overwrite existing defaults if any)
mkdir -p ~/.config
cp -r .config/* ~/.config/

# Copy home configuration files
cp .bashrc ~/
cp .inputrc ~/

# Copy Wallpapers directory
cp -r Pictures ~/
```

*Note: If you are not using the automatic installer, you must manually edit `/home/richard` references in `~/.config/gtk-3.0/bookmarks` and `~/.config/xdg-desktop-portal-termfilechooser/config` to match your own username.*

#### Step 4: Music Player Setup (MPD & RMPC)
This rice integrates **MPD (Music Player Daemon)** as the background music server and **RMPC** as the frontend terminal client. Follow these steps to configure them:

1. Create the necessary local database directory and files for MPD:
   ```bash
   mkdir -p ~/.local/share/mpd/playlists
   touch ~/.local/share/mpd/database
   ```
2. Enable and start the MPD user-level systemd service:
   ```bash
   systemctl --user enable --now mpd.service
   ```
3. To start listening and managing your library, open your terminal and launch the client:
   ```bash
   rmpc
   ```
   *Note: Ensure your local music is stored in `~/Music` as configured in `~/.config/mpd/mpd.conf`.*

---

## 5. System-Level Configurations (Root/Sudo Required)

These configurations must reside under `/etc/` to integrate with system-level services (like udev, greetd, and NetworkManager):

1.  **Lightweight Login (greetd/tuigreet):**
    Copy `/etc/greetd/config.toml` from the `Root_Configs` directory:
    ```bash
    sudo cp Root_Configs/etc/greetd/config.toml /etc/greetd/config.toml
    sudo systemctl enable greetd.service
    ```
2.  **Network Notifications:**
    Copy the NetworkManager dispatcher script to notify connections:
    ```bash
    sudo cp Root_Configs/etc/NetworkManager/dispatcher.d/50-wifi-notify /etc/NetworkManager/dispatcher.d/50-wifi-notify
    sudo chmod +x /etc/NetworkManager/dispatcher.d/50-wifi-notify
    ```
3.  **Automatic Performance Profiles (Udev rules):**
    Copy the udev rule to automatically toggle between performance profiles (when plugged in) and energy saving (on battery):
    ```bash
    sudo cp Root_Configs/etc/udev/rules.d/99-power-profile.rules /etc/udev/rules.d/99-power-profile.rules
    sudo udevadm control --reload-rules && sudo udevadm trigger
    ```

---

## 6. Repository Wiki Guides

For detailed explanations of the inner workings of this rice, head to the **Wiki** section of this repository. The Wiki contains advanced documentation and optimization guides including:

*   **Detailed Rice Architecture:** A deep dive into the scripts, systemd timers, and data flows between components.
*   **Performance & Resource Usage Report:** Detailed diagnostics on boot speeds (systemd blame) and RAM footprints.
*   **Guides:**
    *   *Add Cursors and Fonts:* Managing and setting custom fonts/cursors consistently across Wayland and GTK applications.
    *   *Hide Unnecessary Apps in Rofi:* Cleaning up the application launcher menu using custom `.desktop` rules.
    *   *Silence Hyprland Boot Logs:* Discarding TTY boot logs/logos when launching and exiting Hyprland for a clean console experience.
