# System Resource Consumption & Storage Footprint (Base + Rice Only)

This document provides a detailed breakdown of the estimated **RAM consumption** and **storage footprint** for a clean installation of the Arch Linux base system combined with this Hyprland setup ("rice"). 

It **excludes** all user applications (such as Flatpaks, Snaps, IDEs like Zed/RStudio, Docker, and developer language compilers).

---

## 1. RAM Consumption (Base + Rice Only)

The base setup is stripped of unnecessary background services, making it extremely efficient on memory.

### Idle State (Fresh Boot)
* **Estimated Usage:** **~800 MiB - 1.0 GiB**
* **Active Components:**
  * Kernel (`linux-lts`) and minimal kernel worker processes.
  * Hyprland Window Manager (`hyprland`).
  * Status Bar (`waybar`), notification system (`mako`), and OSD (`wob`).
  * System tools: `udev`, `dbus-broker`, `networkmanager`, `bluez` (Bluetooth).
  * Audio server: `pipewire` & `wireplumber`.
  * Desktop services: `hypridle`, `cliphist` (clipboard watcher), and `awww-daemon`.

---

## 2. Storage Footprint (Base + Rice Only)

The total estimated storage size for a clean base system + rice is **~7.65 GB** before BTRFS compression.

### Layered Breakdown

| Category / Layer | Estimated Size | Included Packages & Description |
| :--- | :--- | :--- |
| **Layer 1: Base Linux & Drivers** | **~4.65 GB** | `base`, kernel (`linux-lts`), firmware, base network utilities (`networkmanager`), filesystem tools (`btrfs-progs`, `cryptsetup`), compiler essentials (`base-devel`, `git`, `nano`), and AMD drivers (`mesa` + `vulkan-radeon`). |
| **Layer 2: GUI & Rice Environment** | **~2.50 GB** | Hyprland compositor, Waybar, Rofi, Mako, Wob, Pipewire, Wireplumber, and core terminals (Foot + Kitty). Includes fonts (`noto-fonts`, CJK/Emoji variants, JetBrains Nerd Font) and default system icons. |
| **Layer 3: CLI Tools & Rice Scripts** | **~0.25 GB** | CLI widgets (`fastfetch`, `btop`, `cava`, `unimatrix`), screenshot utilities (`grim`, `slurp`, `satty`, `wl-clipboard`, `cliphist`), and your custom shell scripting environment. |
| **Layer 4: Security & Utility Services** | **~0.25 GB** | Snapper, `grub-btrfs`, `ufw` firewall, `gnome-keyring`, `hyprpolkitagent` (privilege prompt), fingerprint services (`fprintd`), and the AUR helper `paru`. |

### ⚡ BTRFS + ZSTD Compression Optimization
Because the system is configured to mount subvolumes using **BTRFS with ZSTD compression** (`compress=zstd` in `/etc/fstab`), the actual physical space occupied on the Solid State Drive (SSD) is significantly reduced.
* **Actual Physical SSD Space Occupied:** **~5.8 GB - 6.2 GB**

---

## 3. Key Takeaways

1. **Ultra-Lightweight Footprint:** Requiring only ~6 GB of actual physical disk space and less than 1.0 GB of RAM on boot, this system is ideal for maximizing battery life and performance on laptops.
2. **Font Weight:** System fonts (specifically the Google Noto CJK/Emoji packs and JetBrains Nerd Fonts) account for nearly 15% of the total storage footprint in this clean setup. However, they are essential for rendering console glyphs and multilingual content correctly.
3. **No Background Bloat:** The system boots directly into an empty desktop with only 5 daemon services running, leaving maximum hardware resources available for any programming runtimes or applications you choose to launch.
