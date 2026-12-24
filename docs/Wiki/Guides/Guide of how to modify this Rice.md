# Guide: How to Customize and Modify this Rice

This guide provides step-by-step instructions on how to customize, modify, and extend this Lightweight Rice to suit your visual and functional preferences.

---

## 1. Wallpapers & Theming (Matugen)

The most distinctive feature of this rice is the automatic extraction of Material Design 3 color palettes from your wallpaper.

### A. How to Add Wallpapers
Your wallpaper collection is located at:
[Pictures/Wallpapers/](file:///home/richard/Pictures/Wallpapers/)

Simply copy new `.jpg`, `.png`, or `.webp` files into that directory. The wallpaper selection script will automatically index them.

### B. Changing Your Wallpaper
*   Press **`SUPER + W`** to open the Rofi wallpaper selection menu.
*   Select your preferred wallpaper. Once selected, the script will update the backdrop and trigger **Matugen** to regenerate theme configuration files.

### C. Modifying Template Styles
Matugen uses template files to compile custom styles. If you want to change how colors are mapped to your terminal, status bar, or notifications, modify the templates located at:
`~/.config/matugen/templates/`

*   After editing a template, you can regenerate configurations manually by running:
    ```bash
    matugen image /path/to/your/wallpaper.jpg
    ```

---

## 2. Modifying the Status Bar (Waybar)

Waybar handles the visual layout of your status indicators.

*   **Layout & Modules:** To add, remove, or reorder elements (like workspaces, clock, CPU, or network indicators), edit:
    [waybar/config.jsonc](file:///home/richard/.config/waybar/config.jsonc)
*   **Visual Styling:** To edit padding, borders, opacity, or hover effects, edit:
    [waybar/style.css](file:///home/richard/.config/waybar/style.css)

> 💡 **Tip:** After saving your changes to Waybar config files, you can restart Waybar to apply the changes by running:
> ```bash
> killall waybar && waybar &
> ```

---

## 3. Customizing Terminal Shells

### A. Fish Shell (Primary TUI)
Fish configurations (aliases, prompt overrides, PATH exports) are located at:
*   [fish/config.fish](file:///home/richard/.config/fish/config.fish)
*   [fish/functions/fish_prompt.fish](file:///home/richard/.config/fish/functions/fish_prompt.fish)

To add aliases, open `config.fish` and add lines like:
```fish
alias gs="git status"
alias l="ls -la"
```

### B. Bash Shell (Fallback)
If you run scripts using Bash or switch to the backup TTY sessions, configure your environments using:
*   `~/.bashrc` (interactive configurations)
*   `~/.inputrc` (custom keyboard shortcuts for line-editing, tab completion settings)

---

## 4. Notifications & Volume/Brightness OSD

*   **Notification Settings:** You can modify notification behavior (durations, icon sizes, border radius, fonts) inside:
    `~/.config/mako/config`
    Apply changes instantly by running:
    ```bash
    makoctl reload
    ```
*   **Wob Progress Indicators:** Customize the position, width, height, background colors, and border settings of the volume/brightness OSD bars inside:
    `~/.config/wob/wob.ini`

---

## 5. System Behaviour & Keybindings

*   **Window Layouts, Gaps, and Graphics Options:** Edit window borders, gaps, active color borders, and animation spring speeds inside:
    [options.lua](file:///home/richard/.config/hypr/options.lua)
*   **Autostart Scripts:** Configure programs that should launch on startup (such as pipewire, keyrings, or agents) inside:
    [aplications.lua](file:///home/richard/.config/hypr/aplications.lua)
*   **Keybindings:** Modify keyboard shortcuts, launch commands, or swap programs for specific key combinations inside:
    [keybinds.lua](file:///home/richard/.config/hypr/keybinds.lua)
