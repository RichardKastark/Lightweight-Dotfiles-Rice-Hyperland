# Application & System Alternatives

This document provides a comprehensive, curated catalog of **alternative tools, packages, and applications** for every component of this lightweight Arch Linux rice. 

If any application configured in this rice ceases to be maintained, lacks a feature you need, or fails on your specific hardware, refer to the classified tables below to find a direct drop-in replacement aligned with the **KISS (Keep It Simple, Stupid)** and lightweight philosophy.

---

## 1. Core System & Hardware Drivers

### Graphics Drivers (GPU)
| Current Rice Component | Alternative Package(s) | Category / Notes |
| :--- | :--- | :--- |
| **`vulkan-radeon` + `mesa`** (AMD) | `vulkan-intel` + `mesa` | Intel Integrated / Arc graphics support. |
| | `nvidia` + `nvidia-utils` + `nvidia-dkms` | Proprietary NVIDIA drivers for dedicated GeForce/Quadro GPUs. |
| | `nouveau` (in-kernel) | Open-source fallback driver for older NVIDIA cards. |

### Bootloaders & Memory Compression
| Current Rice Component | Alternative Package(s) | Category / Notes |
| :--- | :--- | :--- |
| **`grub` + `grub-btrfs`** | `systemd-boot` | Ultra-minimal UEFI-only bootloader built into systemd; zero maintenance. |
| | `limine` | Modern, fast, and lightweight advanced x86/ARM bootloader. |
| **`zram-generator`** (zstd in RAM) | `zswap` (kernel built-in) | Compressed cache for swap pages; enabled via kernel parameters. |
| | Traditional swap partition / swapfile | Higher disk I/O; useful for large hibernation images. |

### Login & Display Managers (Greeters)
| Current Rice Component | Alternative Package(s) | Category / Notes |
| :--- | :--- | :--- |
| **`greetd` + `tuigreet`** | `ly` (*AUR* / official) | Extremely lightweight TUI display manager with animations and C simplicity. |
| | `lemurs` (*AUR*) | Customizable TUI display manager written in Rust. |
| | `sddm` | Feature-rich Qt-based graphical display manager (heavier RAM usage). |

---

## 2. Desktop Environment & Window Managers

### Compositor (Window Manager)
| Current Rice Component | Alternative Package(s) | Category / Notes |
| :--- | :--- | :--- |
| **`hyprland`** | `sway` | Highly stable, strictly i3-compatible Wayland compositor (pure C). |
| | `niri` (*AUR*) | Scrollable-tiling Wayland compositor inspired by PaperWM (Rust). |
| | `river` | Dynamic tiling Wayland compositor with dwm-like tag architecture. |
| | `wayfire` | 3D compositor inspired by Compiz with lightweight visual effects. |

### Status Bar
| Current Rice Component | Alternative Package(s) | Category / Notes |
| :--- | :--- | :--- |
| **`waybar`** | `ironbar` (*AUR*) | Customizable Wayland bar written in Rust with GTK4 and popover widgets. |
| | `eww` (*AUR*) | ElKowars wacky widgets; widget system using Yuck configuration. |
| | `ags` (Aylur's GTK Shell) | Modern TypeScript/GJS toolkit for building full shell panels. |
| | `yambar` | Extremely lightweight, minimalist modular bar for Wayland and X11. |

### Application Launchers & Menus
| Current Rice Component | Alternative Package(s) | Category / Notes |
| :--- | :--- | :--- |
| **`rofi-wayland`** | `fuzzel` | Blazing-fast, minimal dmenu-like launcher written in C for Wayland. |
| | `tofi` | High-performance, low-latency minimalist Wayland launcher. |
| | `wofi` | GTK-based application launcher and dmenu replacement for Wayland. |
| | `walker` (*AUR*) | Fast Wayland application runner with clipboard, emojis, and calculator. |

### Notifications & Daemons
| Current Rice Component | Alternative Package(s) | Category / Notes |
| :--- | :--- | :--- |
| **`mako`** | `dunst` | Traditional, highly configurable lightweight notification daemon. |
| | `swaync` (SwayNotificationCenter) | GTK-based notification center with control panel widgets. |
| | `fnott` | Minimalist notification daemon with keyboard navigation support. |

### Lockscreen & Idle Daemons
| Current Rice Component | Alternative Package(s) | Category / Notes |
| :--- | :--- | :--- |
| **`hyprlock` + `hypridle`** | `swaylock-effects` (*AUR*) | Fast Wayland lockscreen with blur, pixelation, and screenshot effects. |
| | `gtklock` | GTK-based Wayland lockscreen supporting modular widgets (music, clock). |
| | `swayidle` | Canonical Wayland idle management daemon for automated timeouts. |

### On-Screen Display (OSD)
| Current Rice Component | Alternative Package(s) | Category / Notes |
| :--- | :--- | :--- |
| **`wob` + `pamixer`** | `swayosd` (*AUR*) | Sleek, modern OSD overlay with pill-shaped volume, caps-lock, and brightness bars. |
| | `avizo` (*AUR*) | Lightweight notification-style OSD service for Wayland. |

### Power Menu & Session Management
| Current Rice Component | Alternative Package(s) | Category / Notes |
| :--- | :--- | :--- |
| **`wlogout`** (5-button minimal) | `rofi` (power menu script) | Simple dmenu-based power options without needing a separate daemon. |
| | `nwg-bar` (*AUR*) | Highly customizable GTK-based button bar for session logout/shutdown. |

### Wallpaper Daemons
| Current Rice Component | Alternative Package(s) | Category / Notes |
| :--- | :--- | :--- |
| **`awww`** | `swww` (*AUR*) | High-performance Wayland wallpaper daemon featuring animated transitions. |
| | `hyprpaper` | Fast, lightweight wallpaper utility developed by the Hyprland team. |
| | `mpvpaper` | Wallpaper daemon allowing video/live GIF wallpapers rendered via MPV. |
| | `swaybg` | Standard, static wallpaper utility for wlroots-based compositors. |

---

## 3. Shell, Terminals & CLI Utilities

### Shells
| Current Rice Component | Alternative Package(s) | Category / Notes |
| :--- | :--- | :--- |
| **`fish`** | `zsh` + `zsh-autosuggestions` | Feature-rich POSIX-compatible shell with powerful plugin ecosystems. |
| | `bash` | Universal standard shell available on every Linux installation. |
| | `nushell` | Modern data-oriented shell parsing outputs into structured tables. |

### Terminal Emulators
| Current Rice Component | Alternative Package(s) | Category / Notes |
| :--- | :--- | :--- |
| **`foot` & `kitty`** | `alacritty` | GPU-accelerated terminal emulator focused on simplicity and performance. |
| | `wezterm` | Highly configurable terminal with Lua scripting and built-in multiplexer. |
| | `ghostty` (*AUR*) | Modern, native, fast terminal emulator utilizing Zig and platform shaders. |

### System Monitoring & Fetchers
| Current Rice Component | Alternative Package(s) | Category / Notes |
| :--- | :--- | :--- |
| **`btop`** | `htop` | Classic, fast terminal process viewer. |
| | `bottom` (`btm`) | Customizable cross-platform graphical process/system monitor in Rust. |
| | `glances` | Python-based system monitor with web server and API support. |
| **`fastfetch`** (custom rounded layout) | `neofetch` / `hyfetch` | Classic CLI system information fetcher (unmaintained upstream). |
| | `macchina` | Blazing-fast CLI system information fetcher written in Rust. |

### File Managers
| Current Rice Component | Alternative Package(s) | Category / Notes |
| :--- | :--- | :--- |
| **`yazi`** (terminal file manager) | `lf` | Fast, lightweight terminal file manager written in Go inspired by ranger. |
| | `ranger` | Python-based CLI file manager with Vi keybindings and preview tabs. |
| | `superfile` (*AUR*) | Modern terminal file manager with visual dual panes and mouse support. |
| | `thunar` | Clean, lightweight GTK GUI file manager with minimal dependencies. |
| | `pcmanfm-qt` | Extremely lightweight Qt-based GUI file manager. |

### Clipboard Managers
| Current Rice Component | Alternative Package(s) | Category / Notes |
| :--- | :--- | :--- |
| **`wl-clipboard` + `cliphist`** | `clipman` | Lightweight Wayland clipboard manager with dmenu integration. |
| | `wl-clip-persist` (*AUR*) | Keeps clipboard content alive after closing the source application. |

### Screenshot & Screen Recording
| Current Rice Component | Alternative Package(s) | Category / Notes |
| :--- | :--- | :--- |
| **`grim` + `slurp` + `satty`** | `swappy` | Lightweight Wayland screenshot annotation tool. |
| | `hyprshot` (*AUR*) | Convenient CLI wrapper for grim and slurp built for Hyprland. |
| **`wf-recorder`** | `wl-screenrec` (*AUR*) | High-performance hardware-accelerated screen recorder for Wayland. |
| | `obs-studio` | Professional streaming and recording suite (full GUI). |

### Blue Light Filter (Night Light)
| Current Rice Component | Alternative Package(s) | Category / Notes |
| :--- | :--- | :--- |
| **`hyprsunset`** | `gammastep` | Wayland-native red-shift utility with geoclue and time automation. |
| | `wlsunset` | Minimalist day/night gamma adjustments for Wayland compositors. |

---

## 4. Productivity & User Applications

### Text Editors & Code IDEs
| Current Rice Component | Alternative Package(s) | Category / Notes |
| :--- | :--- | :--- |
| **`gedit`** (clean, fast GUI text editor) | `gnome-text-editor` | Modern libadwaita text editor replacing gedit in newer GNOME releases. |
| | `kate` | Powerful, modular text editor from KDE with syntax highlighting and LSP. |
| | `featherpad` | Lightweight, dependency-free Qt text editor. |
| **`nvim`** (terminal code editor) | `helix` | Modern modal text editor with built-in LSP, tree-sitter, and multiple selections. |
| | `micro` | Intuitive terminal text editor with standard `Ctrl+C`/`Ctrl+V` keybindings. |
| **`code`** (VS Code Open Source) | `zed` (*AUR*) | High-performance, multiplayer code editor written in Rust with GPU rendering. |
| | `lapce` (*AUR*) | Lightning-fast open-source desktop code editor written in Rust. |

### Document, PDF & Office Suites
| Current Rice Component | Alternative Package(s) | Category / Notes |
| :--- | :--- | :--- |
| **`masterpdfeditor5`** (*AUR*) | `zathura` + `zathura-pdf-mupdf` | Minimalist keyboard-driven document viewer with vim-like navigation. |
| | `sioyek` | Keyboard-oriented PDF viewer optimized for reading technical books and papers. |
| | `evince` | Clean GNOME document viewer supporting PDF, PostScript, and DJVU. |
| | `okular` | Feature-packed document viewer from KDE with annotation and signing tools. |
| **`libreoffice-fresh`** | `onlyoffice-bin` (*AUR*) | High-fidelity Microsoft Office format compatibility. |
| | Google Docs / Office 365 Web | Cloud-based office suites via your web browser. |

### Web Browsers
| Current Rice Component | Alternative Package(s) | Category / Notes |
| :--- | :--- | :--- |
| **`google-chrome`** | `firefox` | Open-source, privacy-respecting browser with container tabs support. |
| | `chromium` | Fully open-source base of Google Chrome without proprietary Google blobs. |
| | `brave-bin` (*AUR*) | Chromium-based browser with built-in ad-blocking and privacy protections. |
| | `librewolf` (*AUR*) | Hardened Firefox fork focusing on privacy, security, and telemetry removal. |

### Image & Media Players
| Current Rice Component | Alternative Package(s) | Category / Notes |
| :--- | :--- | :--- |
| **`gthumb`** | `loupe` | Modern, clean GNOME image viewer with smooth hardware-accelerated zooming. |
| | `feh` / `imv` | Minimalist X11/Wayland CLI image viewers for fast inspection. |
| **`mpv`** | `celluloid` | Sleek GTK frontend for MPV matching GNOME/Wayland aesthetics. |
| | `vlc` | Robust media player capable of repairing and playing corrupted video streams. |

### Music & Audio Management
| Current Rice Component | Alternative Package(s) | Category / Notes |
| :--- | :--- | :--- |
| **`mpd` + `rmpc`** | `cmus` | Very fast, ncurses-based standalone music player. |
| | `spotify-player` (*AUR*) | Fast terminal Spotify client with playback streaming. |
| | `ncspot` (*AUR*) | ncurses Spotify client written in Rust. |

---

## 5. Mobile Device & External Filesystem Integration

If you want to plug in smartphones, cameras, or foreign USB drives and manage files in **Yazi** or your file manager, install these targeted drivers:

### Android Devices (MTP / PTP)
```bash
sudo pacman -S --needed libmtp simple-mtpfs android-udev-rules
```
*Mounting an Android phone:*
```bash
mkdir -p ~/Phone
simple-mtpfs ~/Phone
# When done:
fusermount -u ~/Phone
```

### Apple iOS / iPhone (AFC Support)
```bash
sudo pacman -S --needed libimobiledevice ifuse usbmuxd
sudo systemctl enable --now usbmuxd
```
*Mounting an iPhone:*
```bash
mkdir -p ~/iPhone
ifuse ~/iPhone
# When done:
fusermount -u ~/iPhone
```

### External Drives (NTFS & exFAT)
```bash
sudo pacman -S --needed ntfs-3g exfatprogs
```

---

## 6. Flathub / Flatpak Application Counterparts

If you prefer sandboxed versions of popular GUI apps without managing compile dependencies:

| Software | Flatpak Package Name | Flathub Install Command |
| :--- | :--- | :--- |
| **Obsidian** | `md.obsidian.Obsidian` | `flatpak install flathub md.obsidian.Obsidian` |
| **Anki** | `net.ankiweb.Anki` | `flatpak install flathub net.ankiweb.Anki` |
| **LibreOffice** | `org.libreoffice.LibreOffice` | `flatpak install flathub org.libreoffice.LibreOffice` |
| **Gedit** | `org.gnome.gedit` | `flatpak install flathub org.gnome.gedit` |
| **VS Code** | `com.visualstudio.code` | `flatpak install flathub com.visualstudio.code` |
| **VLC** | `org.videolan.VLC` | `flatpak install flathub org.videolan.VLC` |
| **MPV** | `io.mpv.Mpv` | `flatpak install flathub io.mpv.Mpv` |
| **Brave** | `com.brave.Browser` | `flatpak install flathub com.brave.Browser` |
| **Discord** | `com.discordapp.Discord` | `flatpak install flathub com.discordapp.Discord` |
| **Zotero** | `org.zotero.Zotero` | `flatpak install flathub org.zotero.Zotero` |
| **Prism Launcher** | `org.prismlauncher.PrismLauncher` | `flatpak install flathub org.prismlauncher.PrismLauncher` |
