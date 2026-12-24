# Keyboard Shortcuts & Customization Guide

All graphical shortcuts in your Wayland environment are configured in a single Lua file:
[keybinds.lua](file:///home/richard/.config/hypr/keybinds.lua)

This guide organizes all active keybindings by category and explains how to customize them to change programs or keys.

---

## 1. Keybindings Index

In the tables below, **`SUPER`** refers to the Windows key (or Command key on macOS keyboards).

### A. Window Management & Layouts
| Shortcut | Action | Description |
| :--- | :--- | :--- |
| **`SUPER + C`** | Close window | Closes the currently focused application window. |
| **`SUPER + F`** | Toggle Fullscreen | Expands the window to fill the entire screen, hiding Waybar. |
| **`SUPER + M`** | Toggle Maximized | Maximizes the window while keeping Waybar visible. |
| **`SUPER + J`** | Toggle Split Axis | Toggles between horizontal and vertical window splitting layout. |
| **`SUPER + ,`** (comma) | Float Window | Toggles floating mode, resizes the window to `900x600`, and centers it. |
| **`SUPER + .`** (period)| Pseudo Mode | Toggles pseudo-tiling (window maintains its aspect ratio). |
| **`SUPER + =`** | Split Ratio + | Increments the split size of the current window. |
| **`SUPER + -`** | Split Ratio - | Decrements the split size of the current window. |
| **`SUPER + Arrow Keys`**| Focus Navigation | Moves focus to the window in the direction of the arrow key. |
| **`SUPER + [1-0]`** | Switch Workspace | Switches workspace focus from 1 through 10. |
| **`SUPER + SHIFT + [1-0]`**| Move Window | Sends the focused window to the selected workspace (1-10). |
| **`SUPER + S`** | Toggle Scratchpad | Shows or hides the special "magic" scratchpad workspace. |
| **`SUPER + SHIFT + S`** | Move to Scratchpad | Moves the focused window into the "magic" scratchpad workspace. |
| **`SUPER + Mouse LMB`** | Drag Window | Hold key and left-click drag to move floating windows. |
| **`SUPER + Mouse RMB`** | Resize Window | Hold key and right-click drag to resize floating windows. |

### B. Application Launching
| Shortcut | Application | Target Command / Script |
| :--- | :--- | :--- |
| **`SUPER + Q`** | Primary Terminal | Launches `foot` (lightweight terminal). |
| **`SUPER + SHIFT + Q`**| Alternative Terminal| Launches `kitty` running bash. |
| **`SUPER + Space`** | App Launcher | Launches `rofi -show drun` (menu selector). |
| **`SUPER + E`** | File Manager | Launches `yazi` file manager inside `foot`. |
| **`SUPER + N`** | Text Editor | Launches the globally configured editor (`editor` variable). |
| **`SUPER + B`** | Bluetooth Menu | Launches Rofi Bluetooth connection manager. |
| **`SUPER + I`** | WiFi Menu | Launches Rofi WiFi network selector. |
| **`SUPER + L`** | Lock Screen | Launches `hyprlock` screen locker. |
| **`SUPER + W`** | Wallpaper Menu | Opens Rofi wallpaper selection menu. |
| **`SUPER + V`** | Clipboard History | Opens clipboard history selector (text and images). |

### C. Screen Capture & Recording
| Shortcut | Capture Type | Target Command / Script |
| :--- | :--- | :--- |
| **`Print`** | Crop Area to Markup | Crops screen region and opens it in `satty` for annotations. |
| **`SUPER + Print`** | Crop Area to Clipboard| Crops screen region and copies the image to the clipboard. |
| **`SUPER + SHIFT + Print`**| Crop Area to File | Crops region and saves it directly to `~/Pictures/Screenshots/`. |
| **`SUPER + P`** | Fullscreen to Clipboard| Copies full screen capture directly to clipboard. |
| **`SUPER + SHIFT + P`** | Fullscreen to File | Saves full screen capture to `~/Pictures/Screenshots/`. |
| **`SUPER + R`** | Screen Record (Audio)| Starts/Stops recording screen with system audio using `wf-recorder`. |
| **`SUPER + SHIFT + R`**| Screen Record (Mic) | Starts/Stops recording screen with system audio + microphone. |

### D. Laptop Hardware & Media Controls
| Keys | Hardware Action | Backend Command |
| :--- | :--- | :--- |
| **`XF86AudioRaiseVolume`** | Volume Up (+5%) | Triggers `volume_brightness.sh volume_up` (shows OSD). |
| **`XF86AudioLowerVolume`** | Volume Down (-5%) | Triggers `volume_brightness.sh volume_down` (shows OSD). |
| **`XF86AudioMute`** | Mute/Unmute Audio | Triggers `volume_brightness.sh volume_mute` (shows OSD). |
| **`XF86AudioMicMute`** | Mute/Unmute Mic | Triggers `volume_brightness.sh mic_mute` (shows OSD). |
| **`XF86MonBrightnessUp`** | Brightness Up (+5%) | Triggers `volume_brightness.sh brightness_up` (shows OSD). |
| **`XF86MonBrightnessDown`**| Brightness Down (-5%) | Triggers `volume_brightness.sh brightness_down` (shows OSD). |
| **`XF86AudioPlay` / `Pause`**| Play/Pause Media | Triggers `playerctl play-pause` for active media players. |
| **`XF86AudioNext`** | Next Track | Triggers `playerctl next`. |
| **`XF86AudioPrev`** | Previous Track | Triggers `playerctl previous`. |
| **`SUPER + U`** | Increase Warmth | Shifts screen color temperature warmer (blue light filter). |
| **`SUPER + Y`** | Decrease Warmth | Shifts screen color temperature cooler (standard blue light). |

---

## 2. Customizing Keybindings

You can easily modify what key combinations launch specific programs or change the default programs.

### A. Swapping Default Applications
To change the default programs used by keybinds, open `keybinds.lua` and locate the **MY PROGRAMS** section at the very top:
```lua
---------------------
---- MY PROGRAMS ----
---------------------

local terminal    = "foot"
local altTerminal = "kitty bash"
local fileManager = "foot -e yazi"
local menu        = "rofi -show drun"
local locker      = "hyprlock" 
```
Simply change the command inside the quotation marks (for example, change `"foot"` to `"kitty"` or `"rofi -show drun"` to `"wofi --show drun"`). All related binds will update automatically.

### B. Customizing the Global Text Editor
Unlike other programs, the primary text editor is declared as a global variable in:
[aplications.lua](file:///home/richard/.config/hypr/aplications.lua)

Look for this line at the top:
```lua
editor = "kitty nvim"
```
Change `"kitty nvim"` to your editor of choice (e.g., `"code"` for VS Code, `"foot -e nano"`, or `"geany"`). The `SUPER + N` shortcut will automatically load the updated program.

### C. Changing the Key Combinations
Hyprland keybind declarations use the following Lua syntax:
```lua
hl.bind(keys, action, options)
```

To modify a shortcut combination, edit the keys parameter:
*   Use **`mainMod`** to represent the `SUPER` key (Windows key).
*   Combine modifier keys using `..` in Lua (e.g., `mainMod .. " + SHIFT + G"`).
*   Keys must match standard X11 key names (e.g., `"Q"`, `"Space"`, `"Print"`, `"comma"`, `"period"`).

#### Examples:
1.  **Change Terminal shortcut from `SUPER + Q` to `SUPER + Return`**:
    *   *Before:* `hl.bind(mainMod .. " + Q", hl.dsp.exec_cmd(terminal))`
    *   *After:* `hl.bind(mainMod .. " + Return", hl.dsp.exec_cmd(terminal))`
2.  **Add a new shortcut to open a web browser (`SUPER + B`)**:
    ```lua
    hl.bind(mainMod .. " + B", hl.dsp.exec_cmd("firefox"))
    ```
