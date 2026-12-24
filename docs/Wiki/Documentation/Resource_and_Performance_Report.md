# Resource & Performance Report

This report details system boot times, initialization profiles, and idle RAM consumption metrics for the graphical components, daemons, and background services that make up this lightweight desktop environment.

---

## ⚡ 1. Boot Performance (System Startup Times)

Initialization metrics reported by systemd analysis tools after the latest system restart:

*   **Total Boot Time (Firmware to Graphical Environment):** **23.52s**
    *   **Firmware (UEFI/BIOS Init):** 5.58s
    *   **Bootloader (GRUB):** 2.27s
    *   **Kernel (Linux):** 8.80s
    *   **Userspace (System Services Init):** 6.85s
*   **Time to reach the Login Target (greetd/tuigreet):** **6.33s** (within the userspace initialization envelope).

---

## 🔍 2. Critical Path Services (Systemd Blame Profiling)

The services that require the most time to initialize during the boot process:

| Time | Systemd Service Unit | Functional Role / Remarks |
| :--- | :--- | :--- |
| **2.38s** | `dbus-broker.service` | High-performance D-Bus message broker daemon (modern replacement for legacy dbus-daemon). |
| **1.46s** | `dev-mapper-cryptarch.device` | Decryption setup time required to unlock your principal **LUKS** encrypted partition. |
| **1.02s** | `systemd-tmpfiles-setup-dev-early.service`| Early hardware device tempfile setups under `/dev/`. |
| **0.84s** | `systemd-userdbd.service` | Systemd user database lookup daemon. |
| **0.47s** | `upower.service` | Power management service tracking batteries and external power supplies. |
| **0.36s** | `user@1000.service` | Systemd user manager init loop for your primary user ID (Richard). |
| **0.24s** | `power-profiles-daemon.service` | Energy profile switching service (switching power profiles on power events). |
| **0.22s** | `NetworkManager.service` | Active internet connection manager (WiFi/Ethernet). |

> ℹ️ **Note:** Hardware-accelerated LUKS decryption (`dev-mapper-cryptarch.device`) executes extremely quickly on your CPU, taking only 1.46 seconds to unlock the entire system partition.

---

## 🧠 3. Idle Memory Footprint (RAM Consumption)

### A. Graphical Environment (User Workspace)
The complete visual interface consumes **~320 MB of RAM** at idle. This is an exceptionally low footprint that easily aligns with the KISS objective of keeping base memory consumption under 1.0 - 1.2 GB.

| Process / Desktop Daemon | RAM Footprint (MB) | Role in the Rice |
| :--- | :--- | :--- |
| **`Hyprland`** | 172.0 MB | Tiling Wayland compositor and window manager. |
| **`waybar`** | 66.8 MB | Main visual status bar. |
| **`mako`** | 26.0 MB | Desktop notification daemon. |
| **`foot`** | 23.0 MB | Primary terminal shell host. |
| **`fish`** | 16.3 MB | Shell process running inside Foot. |
| **`hypridle`** | 6.5 MB | Inactivity detection daemon. |
| **`wob.sh` + `wob`** | 5.9 MB | Volume/Brightness OSD FIFO and daemon wrapper. |
| **`wl-paste` (cliphist)**| 3.9 MB | Background clipboard monitoring (two running instances). |
| **Total Graphical Stack** | **~320.5 MB** | **Exceptionally low RAM usage.** |

### B. Core System Daemons & Services
Background system services running outside the graphical session:

| Process Name | RAM Footprint (MB) | System Role |
| :--- | :--- | :--- |
| **`NetworkManager`** | 28.5 MB | Core network connection daemon. |
| **`greetd` + `tuigreet`**| 16.3 MB | Secure console-based login service (two running processes). |
| **`bluetoothd`** | 6.2 MB | System Bluetooth hardware service (`bluez`). |
| **`flatpak-portal`** | 17.7 MB | App isolation portal for Flatpak applications. |
| **Total Background Services** | **~68.7 MB** | |

---

## 📈 4. Performance Diagnosis Summary

1.  **Idle Resource Efficiency:** The base desktop is in a highly optimized state. The core visual stack demands less than 330 MB of memory. Combined with background services, the system's idle baseline sits at just **~390 MB** (excluding user apps such as browsers or code editors).
2.  **Fast Login Handoff:** The system service initialization time (userspace) of **6.85 seconds** is highly efficient. Opting for a console-based display manager (`greetd` + `tuigreet`) instead of bloated graphical managers (like GDM or SDDM) reduces login-to-desktop latency to a fraction of a second.
3.  **No Bottlenecks:** The longest-running boot services (`dbus-broker` and LUKS decryption) are required for modern IPC and data security. Their individual execution times are outstandingly low.
