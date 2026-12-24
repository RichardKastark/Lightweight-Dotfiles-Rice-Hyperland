# Detailed Rice Documentation (Hyprland & Wayland)

This document serves as a comprehensive inventory of all graphical tools, backend daemons, system integrations (systemd, udev, NetworkManager), and custom scripts that power your ultra-lightweight Wayland desktop environment.

---

## 🛠️ 1. Tools and Packages Inventory

The following table details the origins of your software, their RAM footprint measured at idle, and their functional mechanisms:

| Tool / Package | Source | RAM Footprint (Idle) | Functional Description & System Role |
| :--- | :--- | :--- | :--- |
| **`Hyprland`** | Pacman (`extra`) | ~172.0 MB | Dynamic tiling Wayland compositor. Manages physical window layout tiling, window animations, borders, workspaces, and GPU-driven rendering. |
| **`waybar`** | Pacman (`extra`) | ~66.8 MB | Highly customizable status bar. Displays workspaces, active window title, system time, battery percentage, network connection, and volume levels. |
| **`mako`** | Pacman (`extra`) | ~26.0 MB | Extremely lightweight notification daemon built specifically for Wayland. Delivers desktop notices. |
| **`foot`** | Pacman (`extra`) | ~23.0 MB | Blazing fast, minimal terminal emulator featuring full support for the Kitty image protocol (used by Yazi for terminal image previews). |
| **`fish`** | Pacman (`extra`) | ~16.3 MB | Interactive user-friendly shell featuring syntax highlighting, autosuggestions, and tab completions out of the box. |
| **`yazi`** | Pacman (`extra`) | 0 MB (on close) | Terminal file manager written in Rust, utilizing async loading and terminal image rendering. |
| **`greetd` + `tuigreet`** | Pacman (`extra`) | ~12.5 MB | Console-based login daemon and TUI frontend. Operates on `tty1` to securely start your user session and launch Hyprland. |
| **`hypridle`** | Pacman (`extra`) | ~6.5 MB | Idle management daemon. Listens for keyboard/mouse inactivity to trigger screen locking, dimming, or system suspension. |
| **`hyprsunset`** | Pacman (`extra`) | ~5.8 MB | Blue light filter utility. Modifies screen color temperature dynamically for eye comfort. |
| **`wob`** | Pacman (`extra`) | ~2.5 MB | Wayland On-Screen Display overlay. Renders clean volume and brightness progress bars dynamically. |
| **`awww`** | Pacman (`extra`) | ~2.4 MB | Wallpapers management daemon (`awww-daemon`) that renders high-definition backdrops. |
| **`cliphist`** | Pacman (`extra`) | ~3.9 MB | Clipboard history manager. Persists copied text and image data securely in a local binary cache. |
| **`matugen`** | Pacman (`extra`) | 0 MB (runs on-demand)| Material Design 3 color palette generator. Extracts color schemes from wallpapers to theme the system on the fly. |
| **`rmpc`** | AUR (`rmpc-git`) | 0 MB (on close) | Beautiful, responsive Rust-based terminal client for MPD (Music Player Daemon). |
| **`mpd`** | Pacman (`extra`) | ~10.2 MB | Music Player Daemon. Plays audio in the background, controlled via clients like `rmpc`. |
| **`wlogout`** | AUR | 0 MB (runs on-demand)| CSS-themed graphical overlay logout menu for shutting down, restarting, or locking. |
| **`xdg-desktop-portal-termfilechooser`** | AUR | 0 MB (runs on-demand)| Portal backend providing file dialog triggers inside terminal applications using Yazi. |
| **`satty` + `grim` + `slurp`** | Pacman (`extra`) | 0 MB (runs on-demand)| Wayland screenshot suite. Grim captures, Slurp crops selection regions, and Satty provides markup. |
| **`wf-recorder`** | Pacman (`extra`) | 0 MB (runs on-demand)| GPU-accelerated screen recording utility supporting custom audio sources. |

---

## 📜 2. Custom Helper Scripts & Interconnections

The smart behavior of your desktop environment is achieved by piping data between minimal backend tools using these scripts:

| Script Name | Location | Primary Role | Data Flow / Interconnections |
| :--- | :--- | :--- | :--- |
| **`wallpaper.sh`** | `~/.config/hypr/scripts/` | Wallpaper selector and theme manager. Prompts selection through Rofi or sets a random image. | 1. Sends target image path to `awww`. <br> 2. Calls `matugen` to extract MD3 colors. <br> 3. Triggers `mako` & `neovim` to live-reload configurations. <br> 4. Signals `waybar` (via `SIGUSR2`) to refresh CSS colors. |
| **`volume_brightness.sh`** | `~/.config/hypr/scripts/` | Hardware controller adjusting laptop volume, microphone mute, or screen brightness. | 1. Modifies hardware settings via `brightnessctl` or `pamixer`. <br> 2. Extracts current percentages. <br> 3. Pipes output to `/tmp/wobpipe` for Wob to render instantly. |
| **`wob.sh`** | `~/.config/hypr/scripts/` | Runtimes daemon initializing WOB OSD listeners. | 1. Creates a FIFO pipe at `/tmp/wobpipe`. <br> 2. Runs `wob` in the background listening to the pipe. |
| **`screenrecord.sh`** | `~/.config/hypr/scripts/` | Records screen output alongside computer system audio. | 1. Queries process ID of `wf-recorder` via `pgrep`. <br> 2. If running, stops recording cleanly using `kill -INT`. <br> 3. If idle, queries default sound monitor and launches `wf-recorder --audio`. |
| **`screenrecord-mic.sh`** | `~/.config/hypr/scripts/` | Records screen output combining both system audio and mic output simultaneously. | 1. Uses `pactl` to load a virtual mixed sink (`Combined`) and set up Pipewire loopbacks. <br> 2. Points `wf-recorder` to record from `Combined.monitor`. <br> 3. On stop, unloads mixed sinks and loopbacks cleanly. |
| **`battery-check.sh`** | `~/.config/hypr/scripts/` | Battery health warning script. | 1. Reads battery levels from `/sys/class/power_supply/`. <br> 2. Sends alerts via `mako` if battery falls below 20%, 10%, or 5% while discharging. |
| **`bt-notify.sh`** | `~/.config/hypr/scripts/` | Monitors Bluetooth connection events. | 1. Listens to DBus system events. <br> 2. Sends desktop notifications via `mako` listing connected/disconnected device names. |
| **`cliphist-rofi-img`** | `~/.config/hypr/scripts/` | Graphical Rofi menu for cliphist data. | 1. Feeds cliphist cache list to Rofi. <br> 2. Converts images in cache using `magick` for visual list previews. <br> 3. Copies chosen item back into primary copy registers. |

---

## ⚙️ 3. Low-Level System Integrations (Systemd & Hardware Triggers)

To avoid heavy background services and reduce resource usage, we rely on event-driven configurations:

1.  **Optimized Battery Monitoring (Systemd Timer):**
    Instead of running a continuous background loop (`while true; sleep 60;`) which wastes CPU cycles, we utilize a systemd timer at user space:
    *   **`~/.config/systemd/user/battery-check.service`**: Triggers a single run of the `battery-check.sh` script.
    *   **`~/.config/systemd/user/battery-check.timer`**: Triggers the service every 2 minutes. Once the script finishes, the process terminates completely, freeing RAM and CPU.
2.  **Event-Driven Network Notifications (NetworkManager Dispatcher):**
    *   **Location:** `/etc/NetworkManager/dispatcher.d/50-wifi-notify`
    *   **Mechanism:** NetworkManager automatically executes this script upon interface changes (connection, disconnection, or SSID changes). The script catches the event and sends a lightweight notification popup through Mako.
3.  **Automatic Performance Profiles (Udev Rules):**
    *   **Location:** `/etc/udev/rules.d/99-power-profile.rules`
    *   **Mechanism:** Listens for kernel power AC adapter triggers. When the laptop charger is plugged or unplugged, Udev automatically calls `power-profiles-daemon` to toggle energy profiles (e.g., "performance" when plugged in, "power-saver" on battery) and notifies the user via Mako.
