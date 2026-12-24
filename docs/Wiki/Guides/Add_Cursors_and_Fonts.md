# Cursor and Font Management Guide

This guide explains how to install, organize, and apply custom **cursors** and **fonts** across your graphical environment without installing bloated package sets.

---

## Part 1: Cursor Management 🖱️

### 1. Installation Paths
Instead of installing large cursor collections from the AUR, you can download a single theme package from sources like [Gnome-Look.org](https://www.gnome-look.org/) and place it here:

*   **User Space (Recommended & Cleaner):** `~/.local/share/icons/` (or the legacy path `~/.icons/`).
*   **System Wide:** `/usr/share/icons/`.

### 2. Manual Installation Steps
1.  Download the cursor theme archive (normally `.tar.gz` or `.zip`).
2.  Extract the archive. The resulting folder must contain the theme metadata file `index.theme` and a subfolder named `cursors`.
3.  Move the extracted theme directory into `~/.local/share/icons/` (create this directory using `mkdir -p ~/.local/share/icons` if it does not exist).

### 3. Applying the Cursor in Hyprland
To ensure consistent cursor rendering across all applications (tiled apps, floating dialogs, and GTK apps), configure the cursor in three specific files:

#### A. Hyprland Option Variables
Open `~/.config/hypr/options.lua` and define the theme name and pixel size:
```lua
hl.env("XCURSOR_THEME", "Your-Cursor-Theme-Folder")
hl.env("XCURSOR_SIZE", "24")

-- For modern Hyprcursor format support
hl.env("HYPRCURSOR_THEME", "Your-Cursor-Theme-Folder")
hl.env("HYPRCURSOR_SIZE", "24")
```

#### B. Workspace Startup
Open `~/.config/hypr/aplications.lua` and ensure `hyprctl setcursor` runs on startup to force immediate rendering:
```lua
hl.on("hyprland.start", function()
    -- ... other commands ...
    hl.exec_cmd("hyprctl setcursor Your-Cursor-Theme-Folder 24")
end)
```

#### C. GTK Toolkit Compatibility
GTK applications (web browsers, file managers, etc.) read styles from toolkit configurations. Edit both `~/.config/gtk-3.0/settings.ini` and `~/.config/gtk-4.0/settings.ini`:
```ini
gtk-cursor-theme-name=Your-Cursor-Theme-Folder
gtk-cursor-theme-size=24
```

---

## Part 2: Font Management 🔤

### 1. Installation Paths
Download custom font files (such as `.ttf` or `.otf` files from Google Fonts or Nerd Fonts) and place them in:

*   **User Space (Recommended):** `~/.local/share/fonts/` (or the legacy path `~/.fonts/`).
*   **System Wide:** `/usr/share/fonts/`.

### 2. Manual Installation Steps
1.  Download and extract your preferred font package.
2.  Move the font files into `~/.local/share/fonts/` (you can organize them into subfolders, e.g., `~/.local/share/fonts/MyCustomFont/`).
3.  Update the system font cache immediately by running:
    ```bash
    fc-cache -fv
    ```

### 3. Modifying Font Styles in Your Rice
Since Hyprland is a window manager, it does not manage or draw system interface fonts directly. To change fonts globally, update the configs of each tool:

*   **Foot Terminal:** Open `~/.config/foot/foot.ini` and edit:
    ```ini
    font=Your Font Name:size=11
    ```
*   **Waybar Status Bar:** Open `~/.config/waybar/style.css` and change the font at the top of the file:
    ```css
    * {
      font-family: "Your Font Name";
      font-size: 14px;
    }
    ```
*   **Rofi Application Launcher:** Open `~/.config/rofi/config.rasi` and edit the font parameter under configuration:
    ```rasi
    font: "Your Font Name 12";
    ```
*   **Hyprlock Lock Screen:** Open `~/.config/hypr/hyprlock.conf` and update `font_family` in the labels:
    ```ini
    label {
        font_family = Your Font Name
        ...
    }
    ```
*   **GTK Toolkit Applications:** Edit both `~/.config/gtk-3.0/settings.ini` and `~/.config/gtk-4.0/settings.ini`:
    ```ini
    gtk-font-name=Your Font Name 11
    ```
