# Silencing Boot Logs and ASCII Logo on Hyprland Launch

This guide documents how to silence the ASCII header art, keyboard compiler warnings (`xkbcomp`), and session start debug details that print to the system console (`tty1`) when starting or exiting Hyprland.

---

## 🛠️ Main Command

This command directly modifies system Wayland session launch targets:

```bash
sudo sed -i 's|Exec=/usr/bin/start-hyprland|Exec=sh -c "/usr/bin/start-hyprland > /dev/null 2>\&1"|' /usr/share/wayland-sessions/hyprland.desktop && sudo sed -i 's|Exec=uwsm start -e -D Hyprland hyprland.desktop|Exec=sh -c "uwsm start -e -D Hyprland hyprland.desktop > /dev/null 2>\&1"|' /usr/share/wayland-sessions/hyprland-uwsm.desktop
```

---

## 📂 Modified Desktop Files

The command edits the standard files read by your login manager (**greetd / tuigreet**):

### 1. `/usr/share/wayland-sessions/hyprland.desktop`
*   **Before (Original):**
    ```ini
    [Desktop Entry]
    Name=Hyprland
    Comment=An intelligent dynamic tiling Wayland compositor
    Exec=/usr/bin/start-hyprland
    Type=Application
    DesktopNames=Hyprland
    Keywords=tiling;wayland;compositor;
    ```
*   **After (Silenced):**
    ```ini
    [Desktop Entry]
    Name=Hyprland
    Comment=An intelligent dynamic tiling Wayland compositor
    Exec=sh -c "/usr/bin/start-hyprland > /dev/null 2>&1"
    Type=Application
    DesktopNames=Hyprland
    Keywords=tiling;wayland;compositor;
    ```

### 2. `/usr/share/wayland-sessions/hyprland-uwsm.desktop`
*   **Before (Original):**
    ```ini
    [Desktop Entry]
    Name=Hyprland (uwsm-managed)
    Comment=An intelligent dynamic tiling Wayland compositor
    Exec=uwsm start -e -D Hyprland hyprland.desktop
    TryExec=uwsm
    DesktopNames=Hyprland
    Type=Application
    ```
*   **After (Silenced):**
    ```ini
    [Desktop Entry]
    Name=Hyprland (uwsm-managed)
    Comment=An intelligent dynamic tiling Wayland compositor
    Exec=sh -c "uwsm start -e -D Hyprland hyprland.desktop > /dev/null 2>&1"
    TryExec=uwsm
    DesktopNames=Hyprland
    Type=Application
    ```

---

## 💡 How It Works (Technical Details)

*   **Output Redirection (`> /dev/null 2>&1`):**
    *   `> /dev/null` discards standard output (`stdout`), which includes the boot ASCII logo and system environment printouts.
    *   `2>&1` redirects standard error (`stderr`, where keyboard layout warning messages are sent) to the same null sink, discarding them.
*   **Shell Wrapper Execution (`sh -c`):**
    *   This wrapper is required so that the display manager interprets the redirection symbols (`>` and `&`) as shell operators rather than passing them as literal text arguments to the binary.
*   **Debugging Logs Preserved:**
    *   This is a safe modification. You do not lose troubleshooting diagnostics since Hyprland continues to write full debug logs to its runtime directories automatically:
        `$XDG_RUNTIME_DIR/hypr/$HYPRLAND_INSTANCE_SIGNATURE/hyprland.log`
        (Usually resolved dynamically at `/run/user/1000/hypr/.../hyprland.log`).
