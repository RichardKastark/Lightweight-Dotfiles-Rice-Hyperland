# System Applications and Configurations (Arch Linux + Hyprland)

## 🎯 Rice Philosophy
* **No Heavy Dependencies:** Eliminates monolithic, memory-heavy desktop environments (GNOME, KDE).
* **Minimalist & Centralized Configs:** No convoluted, interdependent script tangles. Theme colors are strictly centralized via a single engine (**Matugen**), paired with clean CSS and minimalist themes.
* **Dynamic Palette:** Colors dynamically derived on-the-fly from your current wallpaper.
* **Extremely Lightweight:** Minimum RAM consumption (~300–350 MB for the GUI, under **1.0–1.2 GB** base system total at idle). Extends battery life and runs effortlessly on laptops.
* **Essential Tools Only (KISS):** Zero decorative bloat. Tools only exist if they fulfill a concrete utility.
* **Minimal Background Daemons:** Eliminates persistent looping pollers. Tasks like battery monitoring run on periodic systemd timers.
* **High Modularity:** Components are easily swappable without breaking other parts.
* **Vanilla Standards:** Everything lives in standard XDG locations (`~/.config/`, `/etc/`).
* **Active Upstream Maintenance:** Built primarily on official Arch Linux repositories, minimizing AUR dependencies.
* **Open Source:** 100% open-source software with verifiable codebases.

---

# 1. Base System Architecture (Arch Linux)

## Core & Kernel
| Package | Role & Description |
| :--- | :--- |
| **`linux`** | Arch Linux kernel. |
| **`linux-headers`**, **`dkms`**, **`acpi_call-dkms`**, **`linux-firmware`** | Kernel headers, DKMS module compiling, hardware ACPI switches, and hardware firmware. |
| **`base`** | Core system package set for Arch Linux. |
| **`cryptsetup`** | LUKS disk encryption and partition management. |
| **`btrfs-progs`** | Btrfs filesystem utilities and snapshot management. |
| **`sudo`**, **`nano`**, **`make`**, **`git`** | Essential terminal administrative and compilation tools. |
| **`openssl`** | Cryptographic network security, SSL/TLS protocols. |
| **`xdg-user-dirs`** | Standardized user space directory generator (`Downloads/`, `Documents/`, etc.). |
| **`base-devel`** | Package build tools and compilers for AUR packaging. |

## Graphics Drivers
| Package | Description |
| :--- | :--- |
| **`mesa`** | Open-source implementation of OpenGL and Vulkan APIs. |
| **`vulkan-radeon`** | Vulkan graphics driver for AMD Radeon GPUs. |

## Bootloader
| Package                      | Description                                                                      |
| :--------------------------- | :------------------------------------------------------------------------------- |
| **`grub`**, **`efibootmgr`** | Unified Extensible Firmware Interface (UEFI) bootloader.                         |
| **`grub-btrfs`**             | Automatically detects Btrfs snapshots and adds them as bootable entries in GRUB. |

## Memory Optimization & OOM Protection
| Package | Description |
| :--- | :--- |
| **`zram-generator`** | Dynamic zstd-compressed swap storage in RAM. |
| **`earlyoom`** | Early Out-Of-Memory prevention daemon (terminates runaway processes before system lockup). |

## Security & Maintenance
| Package | Description |
| :--- | :--- |
| **`ufw`** | Uncomplicated Firewall. |
| **`snapper`** | Automated Btrfs snapshot creation for rollback capabilities. |
| **`fprintd`** | Fingerprint reader daemon for biometric PAM authentication. |

## Hardware & Environment Daemons
| Package | Description |
| :--- | :--- |
| **`pipewire`**, **`pipewire-pulse`**, **`wireplumber`**, **`alsa-utils`** | Low-latency audio server, PulseAudio replacement, session manager, and ALSA utilities. |
| **`bluez`**, **`bluez-utils`** | Bluetooth stack daemon and CLI utilities. |
| **`networkmanager`** | Dynamic network detection and connection manager. |
| **`udisks2`** | Storage drive operations and disk partition daemon. |
| **`usbutils`** | USB hardware inspection utilities (`lsusb`). |

## Package Managers (Flatpak & AUR Helper)
| Tool | Installation / Setup |
| :--- | :--- |
| **`flatpak`** | Sandboxed user application manager.<br>`flatpak remote-add --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo` |
| **`paru`** (*AUR*) | Feature-packed AUR helper written in Rust.<br>`git clone https://aur.archlinux.org/paru.git && cd paru && makepkg -si` |

## Base System & Boot Configurations
| Configuration Target | File Path |
| :--- | :--- |
| **Locale & Language** | `/etc/locale.gen`<br>`/etc/locale.conf` |
| **Hostname & Resolution** | `/etc/hosts`<br>`/etc/hostname` |
| **initramfs (LUKS + Btrfs)** | `/etc/mkinitcpio.conf` |
| **GRUB Kernel Arguments** | `/etc/default/grub`<br>`grub-mkconfig -o /boot/grub/grub.cfg` |
| **ZRAM Compression Config** | `/etc/systemd/zram-generator.conf` (zstd compression) |
| **User Directory Layout** | `xdg-user-dirs-update` |
| **Shutdown & Greetd Overrides** | `/etc/systemd/system.conf.d/timeout.conf` (15s timeout limit)<br>`/etc/systemd/system/greetd.service.d/override.conf` (clean TTY1 startup) |
| **Daemons Optimization** | Masked `at-spi-dbus-bus.service` (accessibility daemon disabled for speed)<br>Disabled `systemd-userdbd.service` |

---

# 2. Graphical Desktop Environment (Rice)

## Display Protocol & Window Manager
| Component | Package | Active Configurations |
| :--- | :--- | :--- |
| **Protocol** | `wayland`, `xorg-xwayland` | Core Wayland display protocol + X11 legacy compatibility layer. |
| **Compositor** | `hyprland` | `~/.config/hypr/hyprland.lua`<br>`~/.config/hypr/options.lua`<br>`~/.config/hypr/keybinds.lua`<br>`~/.config/hypr/monitors.lua`<br>`~/.config/hypr/windowrules.lua`<br>`~/.config/hypr/aplications.lua`<br>`~/.config/hypr/look.lua`<br>`~/.config/hypr/colors.lua` |

## Display & Login Manager
| Package | Configuration Path | Function |
| :--- | :--- | :--- |
| **`greetd` + `greetd-tuigreet`** | `/etc/greetd/config.toml` | Minimalist, terminal-based greeter on `tty1` launching Wayland sessions. |

## Credential & Authentication Agents
| Package | Function |
| :--- | :--- |
| **`gnome-keyring`** | Secure credential and Wi-Fi passphrase secret service. |
| **`hyprpolkitagent`** | Clean graphical elevation dialog for sudo / polkit requests. |

## Terminal & Shell Architecture
| Category | Package | Configurations |
| :--- | :--- | :--- |
| **Interactive Shell** | `fish` | `~/.config/fish/config.fish`<br>`~/.config/fish/functions/fish_prompt.fish` |
| **Fallback Shell** | `bash` | `~/.bashrc`<br>`~/.inputrc` |
| **Terminal Emulators** | `foot` (primary), `kitty` (secondary) | `~/.config/foot/foot.ini`<br>`~/.config/kitty/kitty.conf` |

## Power, Audio & Brightness Hardware Controls
| Package | Function |
| :--- | :--- |
| **`brightnessctl`**, **`playerctl`** | Hardware backlight control and media playback control (`Play/Pause`, `Next`). |
| **`power-profiles-daemon`** | Power switching management between Performance, Balanced, and Power-Saver. |

## XDG Desktop Portals
| Package | Configuration Path | Function |
| :--- | :--- | :--- |
| **`xdg-desktop-portal`** | `~/.config/xdg-desktop-portal/portals.conf` | Desktop portal multiplexer. |
| **`xdg-desktop-portal-hyprland`** | None (auto-loaded) | Wayland screen capture and window sharing. |
| **`xdg-desktop-portal-gtk`** | None (auto-loaded) | File chooser dialogs and GTK settings sync. |
| **`xdg-desktop-portal-termfilechooser`** (*AUR*) | `~/.config/xdg-desktop-portal-termfilechooser/config`<br>`~/.config/xdg-desktop-portal-termfilechooser/yazi-wrapper.sh` | Bridges browser/GUI file picker prompts directly to Yazi inside Foot. |

## Centralized Dynamic Color Engine (Matugen)
Matugen extracts Material Design 3 palettes from wallpapers and compiles theme files:

| Target Component | Template File (`~/.config/matugen/templates/`) | Generated Destination |
| :--- | :--- | :--- |
| **Foot** | `foot-colors.ini` | `~/.config/foot/colors.ini` |
| **Kitty** | `kitty-colors.conf` | `~/.config/kitty/colors.conf` |
| **Hyprland** | `hyprland-colors.lua` | `~/.config/hypr/colors.lua` |
| **Waybar** | `waybar-colors.css` | `~/.config/waybar/colors.css` |
| **Wlogout** | `wlogout-colors.css` | `~/.config/wlogout/colors.css` |
| **Rofi** | `rofi-colors.rasi` | `~/.config/rofi/colors.rasi` |
| **Mako** | `mako-colors.ini` | `~/.config/mako/colors.ini` |
| **Wob** | `wob.ini` | `~/.config/wob/wob.ini` |
| **Cava** | `cava-config` | `~/.config/cava/config` |
| **Btop** | `btop-matugen.theme` | `~/.config/btop/themes/matugen.theme` |
| **Hyprlock** | `hyprlock-colors.conf` | `~/.config/hypr/hyprlock-colors.conf` |
| **GTK 3.0** | `gtk-colors.css` | `~/.config/gtk-3.0/gtk.css` |
| **GTK 4.0** | `gtk-colors.css` | `~/.config/gtk-4.0/gtk.css` |
| **Yazi** | `yazi-theme.toml` | `~/.config/yazi/theme.toml` |
| **Rmpc** | `rmpc-theme.ron` | `~/.config/rmpc/theme.ron` |
| **Neovim** | `nvim-colors.lua` | `~/.config/nvim/generated.lua` |

## Fonts & Cursors
| Element | Package / Theme | Paths & Configurations |
| :--- | :--- | :--- |
| **Fonts** | `ttf-jetbrains-mono-nerd`<br>`noto-fonts-emoji`<br>`noto-fonts-cjk` | `~/.config/foot/foot.ini`<br>`~/.config/waybar/style.css`<br>`~/.config/rofi/config.rasi` |
| **Cursors** | `Kitty` (or `Adwaita`) | `~/.local/share/icons/`<br>`~/.config/hypr/options.lua`<br>`~/.config/gtk-3.0/settings.ini` |

## Menus & Application Launchers
| Package | Configurations / Scripts | Function |
| :--- | :--- | :--- |
| **`rofi-wayland`**<br>`rofi-calc`<br>`rofi-emoji` | `~/.config/rofi/config.rasi`<br>`~/.config/rofi/colors.rasi`<br>`~/.config/hypr/scripts/rofi-bluetooth`<br>`~/.config/hypr/scripts/rofi-wifi`<br>`~/.config/hypr/scripts/cliphist-rofi-img`<br>`~/.config/hypr/scripts/rofi-math.sh`<br>`~/.config/rofi/math-symbols.txt` | Universal launcher menu:<br>• App drawer<br>• Wi-Fi connection manager<br>• Bluetooth device pairing<br>• Clipboard history viewer<br>• Live math & emoji picker |
| **`awww`** + **`imagemagick`** | `~/.config/hypr/scripts/wallpaper.sh`<br>`~/.config/hypr/current_wallpaper` | Wallpaper selection menu in Rofi with thumbnail generation and Matugen theming. |

## Interactive Status Bar
| Package | Configurations | Service |
| :--- | :--- | :--- |
| **`waybar`** | `~/.config/waybar/config.jsonc`<br>`~/.config/waybar/style.css` | Managed via user service: `~/.config/systemd/user/waybar.service`<br>(`systemctl --user enable waybar.service`) |

## File Manager & Preview Stack
| Package | Role |
| :--- | :--- |
| **`yazi`** | Modern terminal file manager (`~/.config/yazi/yazi.toml`) with native openers configured for `gedit`, `nvim`, `code`, `libreoffice`, and `masterpdfeditor5`. |
| **`ffmpeg`**, **`jq`**, **`fd`**, **`ripgrep`**, **`fzf`**, **`poppler`**, **`xclip`**, **`resvg`**, **`chafa`**, **`perl-image-exiftool`** | Preview backends for PDFs, SVGs, audio tags, video stills, and JSON trees in Yazi. |

## Screen Capture & Annotation
| Package | Configuration Path | Function |
| :--- | :--- | :--- |
| **`wl-clipboard`**, **`cliphist`** | `~/.config/cliphist/config` | Text and image clipboard history. |
| **`grim`**, **`slurp`**, **`satty`** | `~/.config/hypr/keybinds.lua` | Screen area clipping and image annotation tool. |
| **`wf-recorder`** | `~/.config/hypr/scripts/screenrecord.sh`<br>`~/.config/hypr/scripts/screenrecord-mic.sh` | High-performance screen recorder supporting system and microphone audio. |

## Desktop Notifications (Mako)
| Component | Path | Role |
| :--- | :--- | :--- |
| **Daemon** | `~/.config/mako/config` | Lightweight Wayland notification daemon (`libnotify`). |
| **Wi-Fi Events** | `/etc/NetworkManager/dispatcher.d/50-wifi-notify` | Notifies user upon network connect/disconnect. |
| **AC Power Events** | `/etc/udev/rules.d/99-power-profile.rules` | Automatically switches power profiles and alerts on charger plug/unplug. |
| **Battery Warnings** | `~/.config/hypr/scripts/battery-check.sh`<br>`~/.config/systemd/user/battery-check.service`<br>`~/.config/systemd/user/battery-check.timer` | Dispatches alerts at low battery percentages via a battery timer. |
| **Bluetooth Events** | `~/.config/hypr/scripts/bt-notify.sh` | Notifies when Bluetooth devices connect or disconnect. |

## On-Screen Display (Wob)
| Package | Configurations | Function |
| :--- | :--- | :--- |
| **`wob`**, **`pamixer`** | `~/.config/wob/wob.ini`<br>`~/.config/hypr/scripts/wob.sh`<br>`~/.config/hypr/scripts/volume_brightness.sh` | Pill-shaped volume and brightness overlay bars. |

## Lockscreen & Session Menu
| Package | Configurations | Function |
| :--- | :--- | :--- |
| **`wlogout`** (*AUR*) | `~/.config/wlogout/layout`<br>`~/.config/wlogout/style.css`<br>`~/.config/wlogout/colors.css` | Clean 5-button power menu: Lock, Logout, Suspend, Reboot, Shutdown. |
| **`hyprlock`**, **`hypridle`** | `~/.config/hypr/hyprlock.conf`<br>`~/.config/hypr/hypridle.conf` | Automated display dimming, locking, and system sleep. |

## Local Music Player
| Package | Configurations | Function |
| :--- | :--- | :--- |
| **`mpd`**, **`rmpc`** | `~/.config/mpd/mpd.conf`<br>`~/.config/rmpc/config.ron`<br>`~/.config/rmpc/theme.ron` | Music Player Daemon and modern TUI client.<br>`systemctl --user enable --now mpd.service` |

## Terminal Customization & Visualizers
| Package | Configuration Path | Function |
| :--- | :--- | :--- |
| **`fastfetch`** | `~/.config/fastfetch/config.jsonc` | Minimalist rounded box layout with Arch ASCII logo and Lua right-aligned dynamic metrics. |
| **`btop`** | `~/.config/matugen/config.toml` | Resource and process monitor with dynamic palette. |
| **`cava`** | `~/.config/cava/config` | Audio visualizer synchronized with Matugen colors. |
| **`hyprsunset`** | `~/.config/hypr/keybinds.lua` | Blue light filter for eye strain reduction. |
| **`hyprpicker`** | None | Wayland color picker for grabbing HEX/RGB values on screen. |

---

# 3. Optional Functional User Applications

## External Display & Screen Management
| Package | Category & Role |
| :--- | :--- |
| **`nwg-displays`** | GUI monitor layout manager and workspace assignment tool for Hyprland. |

## Internal Management & System Maintenance
| Package | Category & Role |
| :--- | :--- |
| **`7zip`**, **`unzip`**, **`unrar`**, **`p7zip`** | Universal archive compression and decompression utilities. |
| **`gdu`** | Fast terminal disk usage analyzer written in Go. |
| **`duf`** | Intuitive, colorized disk usage and partition viewer for the terminal. |
| **`powertop`** | Hardware energy diagnosis and power consumption profiler. |
| **`reflector`** | Automated Arch Linux pacman mirror list fetcher and speed ranking utility. |
| **`flatseal`** | Graphical permissions and sandboxing manager for Flatpak applications. |
| **`qalculate-gtk`** | Powerful, feature-rich yet lightweight desktop calculator. |

## Media Viewing & Playback
| Package | Category & Role |
| :--- | :--- |
| **`mpv`** | High-performance, minimalist Wayland-native video player. |
| **`gthumb`**, **`gst-plugins-ugly`**, **`gst-libav`** | GTK image viewer with basic editing, thumbnailing, and multimedia format decoding. |

## Document Editing & Viewing
| Package | Category & Role |
| :--- | :--- |
| **`masterpdfeditor`** (*AUR*) / **`masterpdfeditor5`**, **`qt6-5compat`** | Comprehensive PDF document viewer, form filler, and page editor. |
| **`libreoffice-fresh`** | Full-featured office suite (Writer, Calc, Impress) with high Microsoft Office format compatibility. |

## Code & Text Editors
| Package | Category & Role |
| :--- | :--- |
| **`visual-studio-code-bin`** (*AUR*) | Microsoft Visual Studio Code binary IDE with marketplace extension support. |
| **`gedit`** | Straightforward, clean GUI text editor configured as default system text opener. |

## Web Browsing
| Package | Category & Role |
| :--- | :--- |
| **`google-chrome`** (*AUR*) | Modern Chromium-based web browser. |

