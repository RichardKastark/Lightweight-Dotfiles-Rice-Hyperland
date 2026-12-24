# Hiding Unnecessary Applications in Rofi / Wofi

In Linux desktop environments, application launchers (like Rofi, Wofi, or Fuzzel) scan `.desktop` files in your system directories to construct their menu lists.

Many core system packages install secondary shortcut files that clutter your launcher (such as Avahi servers or terminal modes). The standard, clean method to hide these shortcuts without uninstalling their parent packages is to **copy the `.desktop` file to your local user directory and append the directive `NoDisplay=true`**.

---

## ❓ Is this configured in Rofi?

**NO. You do not hide applications in `config.rasi` or `colors.rasi`.**

The hide directive must be declared directly inside the `.desktop` file of the specific application you want to hide, but **only in your user space copy** located in:
`~/.local/share/applications/`

### Example of a modified `.desktop` file:

If you open `~/.local/share/applications/bssh.desktop` with a text editor, you will see a structure like this:

```ini
[Desktop Entry]
Version=1.0
Type=Application
Name=Avahi SSH Server Browser
Comment=Browse for Zeroconf-enabled SSH Servers
Exec=bssh
Terminal=false
Icon=network-wired
Categories=GNOME;GTK;System;Monitor;

# ---> ADD THIS LINE AT THE END OF THE FILE <---
NoDisplay=true
```

---

## 1. Directory Priority (How Launchers Search)

Launchers scan application folders in a specific order of priority:
1.  **User-specific local overrides (Highest Priority):** `~/.local/share/applications/`
2.  **System-wide packages (Pacman/AUR):** `/usr/share/applications/`
3.  **System-wide Flatpak exports:** `/var/lib/flatpak/exports/share/applications/`
4.  **User-specific Flatpak exports:** `~/.local/share/flatpak/exports/share/applications/`

By copying a system `.desktop` file to directory #1 and adding `NoDisplay=true`, the launcher overrides the system default and hides the application.

---

## 2. Common Applications to Hide

### Avahi Net Services (Installed as dependencies for networking/printing)
*   `avahi-discover.desktop` (Avahi Zeroconf Browser)
*   `bssh.desktop` (Avahi SSH Server Browser)
*   `bvnc.desktop` (Avahi VNC Server Browser)

### Hardware Locality (Installed as a QEMU/libvirt virtualization dependency)
*   `lstopo.desktop` (Hardware Locality visual display)

### Foot Terminal Sub-modes (Installed alongside Foot)
*   `foot-server.desktop` (Foot Server daemon mode)
*   `footclient.desktop` (Foot Client mode)

### Calibre Sub-tools (Installed via Calibre Flatpak)
*   `com.calibre_ebook.calibre.ebook-edit.desktop` (E-book Editor)
*   `com.calibre_ebook.calibre.ebook-viewer.desktop` (E-book Viewer)
*   `com.calibre_ebook.calibre.lrfviewer.desktop` (LRF Viewer)

---

## 3. Automation Scripts for Quick Setup

You can copy and run these commands in your terminal to automatically duplicate and hide these common applications:

### Hide Avahi, lstopo, and Foot Sub-modes (Pacman)
```bash
# Ensure local applications directory exists
mkdir -p ~/.local/share/applications

# Copy and append NoDisplay=true
for app in avahi-discover bssh bvnc lstopo foot-server footclient; do
    if [ -f "/usr/share/applications/$app.desktop" ]; then
        cp "/usr/share/applications/$app.desktop" ~/.local/share/applications/
        echo "NoDisplay=true" >> ~/.local/share/applications/$app.desktop
    fi
done
```

### Hide Calibre Sub-tools (Flatpak)
```bash
for app in ebook-edit ebook-viewer LRFviewer; do
    flatpak_app="com.calibre_ebook.calibre"
    if [ "$app" = "ebook-edit" ]; then file="com.calibre_ebook.calibre.ebook-edit.desktop"; fi
    if [ "$app" = "ebook-viewer" ]; then file="com.calibre_ebook.calibre.ebook-viewer.desktop"; fi
    if [ "$app" = "LRFviewer" ]; then file="com.calibre_ebook.calibre.lrfviewer.desktop"; fi
    
    if [ -f "/var/lib/flatpak/exports/share/applications/$file" ]; then
        cp "/var/lib/flatpak/exports/share/applications/$file" ~/.local/share/applications/
        echo "NoDisplay=true" >> ~/.local/share/applications/$file
    fi
done
```

---

## 4. Restoring Applications in the Future

If you want to make an application visible again in Rofi/Wofi, simply delete its local copy from your user directory:

```bash
rm ~/.local/share/applications/application_name.desktop
```

Rofi will immediately fall back to the system default configuration and show the application in the menu.
