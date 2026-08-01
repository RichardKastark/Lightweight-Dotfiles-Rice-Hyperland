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
*   **Minimal RAM Consumption:** Extremely lightweight. Consumes only **~320 MB of RAM** at idle for the entire graphical user interface, keeping the overall system idle usage well under the **1.0 - 1.2 GB** threshold. Perfect for laptops to preserve battery life and hardware longevity.
*   **Centralized Dynamic Color Palette:** Powered by **Matugen** (Material Design 3 color generator). Setting a wallpaper automatically generates and updates the colors of your terminal (foot, kitty), status bar (waybar), app launcher (rofi), notification daemon (mako), Neovim, widgets (wlogout), audio (cava), and lockscreen on-the-fly.
*   **KISS (Keep It Simple, Stupid):** No bloated, heavy graphical desktop environment packages. Configurations are clean, straightforward, and minimal. We use visual elements that serve an actual utility rather than pure decoration.
*   **Daemon & Process Efficiency:** Minimal persistent background daemons. We avoid CPU-intensive loops. For instance, battery checks are performed periodically via user systemd timers rather than looping scripts.
*   **Modular Architecture:** You can easily swap components (like terminals, editors, launchers) to your taste. Configurations are not tightly coupled, avoiding complex script spaghetti.
    *   *Note:* **Waybar** and **wlogout** are the only relatively complex parts of this rice.
    *   *Maintenance:* Clean and straightforward configuration files make it trivial to maintain, adapt, and migrate to newer package versions (easily done with the help of AI).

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

### Helper & Decorative CLI Utilities
*   **`pamixer`**: CLI audio mixer used by volume scripts.
*   **`libnotify`**: Notification utility used by battery, wifi, and bluetooth scripts (provides `notify-send`).
*   **`xdg-desktop-portal`** (+ **`-hyprland`**, **`-gtk`**, **`-termfilechooser`**): XDG portals managing screen sharing, GTK settings compatibility, and terminal file dialogs.
*   **`pipes.sh`**, **`tty-clock`**, **`unimatrix`**: Lightweight terminal visualizers for customization and aesthetic purposes (installed from AUR).
*   **Yazi Previews Suite**: `ffmpeg` (videos), `jq` (JSON files), `fd` & `ripgrep` (searching), `fzf` (fuzzy navigation), `poppler` (PDF support), and `xsel` (X11 clipboard) for advanced preview utilities.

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

### Systemd User Services (Waybar)
This rice manages Waybar using a systemd user service instead of traditional compositor startup binds. The service configuration is deployed at `.config/systemd/user/waybar.service` and is enabled for your user via:
```bash
systemctl --user enable waybar.service
```
This is handled automatically by the `install.sh` script.

---

## 4. Installation Guide

This rice offers two installation methods: an automated script that configures everything dynamically (recommended), or a manual step-by-step installation for fine-grained control.

### Option A: Automatic Installation (Recommended)

The easiest way to install this rice is to run the interactive `install.sh` script. It will ask for confirmation before modifying components, back up your current configurations, install pacman and AUR dependencies (supporting both `paru` and `yay`), copy all dotfiles, and dynamically substitute hardcoded usernames and paths to match your local profile. It will also ask if you want to automatically download and configure the wallpapers from its dedicated repository on GitHub.

To run the automatic installer, simply clone this repository and execute the script:

```bash
# Clone this repository (since wallpapers are in a separate repo, this clone is extremely lightweight and fast)
git clone https://github.com/RichardKastark/Lightweight-Dotfiles-Rice-Hyperland.git
cd Lightweight-Dotfiles-Rice-Hyperland

# Make the installer executable and run it
chmod +x install.sh
./install.sh
```

---

### Option B: Manual Installation

If you prefer to configure the system step-by-step, follow these instructions:

#### Step 1: Base Arch Linux Setup
Ensure you have a working base Arch Linux installation with Wayland and your preferred graphics drivers installed.

#### Step 2: Install Repository Packages
Install the core packages and utilities (including **gedit**, **rofi-wayland**, **matugen**, **mpd**, **awww**, **rmpc**, sound, and portal tools from official repositories):
```bash
sudo pacman -S hyprland waybar mako foot fish greetd greetd-tuigreet hyprlock hypridle hyprsunset brightnessctl playerctl power-profiles-daemon networkmanager bluez bluez-utils usbutils udisks2 wl-clipboard cliphist grim slurp satty wf-recorder fastfetch btop imagemagick bash-completion gedit rofi-wayland matugen mpd awww rmpc pamixer libnotify xdg-desktop-portal xdg-desktop-portal-hyprland xdg-desktop-portal-gtk ffmpeg jq fd ripgrep fzf poppler xsel wob cava
```

Install AUR packages using your favorite AUR helper (e.g., `paru`):
```bash
paru -S wlogout xdg-desktop-portal-termfilechooser pipes.sh tty-clock unimatrix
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

# Enable Waybar systemd user service
systemctl --user enable --now waybar.service
```

*Note: If you are not using the automatic installer, you must manually edit `/home/richard` references in `~/.config/gtk-3.0/bookmarks` and `~/.config/xdg-desktop-portal-termfilechooser/config` to match your own username. You will also need to manually clone your wallpapers repository to `~/Pictures/Wallpapers`.*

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
