---------------------
---- MY PROGRAMS ----
---------------------

local mainMod = "SUPER" -- Sets "Windows" key as main modifier
-- Set programs that you use
local terminal = "foot"
local altTerminal = "kitty bash"
local fileManager = "foot -e yazi"
local menu = "rofi -show drun"
local locker = "hyprlock"
local editor = "kitty nvim"
local music = "foot -e rmpc"
local logout = "wlogout"
local calc = "rofi -show calc -modi calc -no-show-match -no-sort -calc-command \"echo -n '{result}' | wl-copy\""
local emoji = "rofi -show emoji -modi emoji"
local monitor = "foot -e btop"
local slurp = 'slurp $(cat ~/.config/slurp/colors 2>/dev/null) -F "JetBrainsMono Nerd Font"'

---------------------
---- KEYBINDINGS ----
---------------------

-- Example binds, see https://wiki.hypr.land/Configuring/Basics/Binds/ for more

--- Recording
-- Area capture → annotate with satty → save
hl.bind("Print", hl.dsp.exec_cmd('grim -g "$(' .. slurp .. ')" -t ppm - | satty --filename - --output-filename ~/Pictures/Screenshots/satty-$(date +%Y%m%d-%H%M%S).png'))
-- Area capture → direct to clipboard (without annotating, faster)
hl.bind(mainMod .. " + Print", hl.dsp.exec_cmd('grim -g "$(' .. slurp .. ')" - | wl-copy && notify-send "Screenshot copied" "Area copied to clipboard"'))
hl.bind(mainMod .. " + H", hl.dsp.exec_cmd('grim -g "$(' .. slurp .. ')" - | wl-copy && notify-send "Screenshot copied" "Area copied to clipboard"'))
-- Area capture → direct to file in ~/Pictures/Screenshots/
hl.bind(mainMod .. " + SHIFT + Print", hl.dsp.exec_cmd('grim -g "$(' .. slurp .. ')" ~/Pictures/Screenshots/screenshot-$(date +%Y%m%d-%H%M%S).png && notify-send "Screenshot saved" "Area saved in Screenshots"'))
hl.bind(mainMod .. " + SHIFT + H", hl.dsp.exec_cmd('grim -g "$(' .. slurp .. ')" ~/Pictures/Screenshots/screenshot-$(date +%Y%m%d-%H%M%S).png && notify-send "Screenshot saved" "Area saved in Screenshots"'))
-- Fullscreen capture → direct to clipboard (fast)
hl.bind(mainMod .. " + P", hl.dsp.exec_cmd('grim - | wl-copy && notify-send "Screenshot copied" "Fullscreen copied to clipboard"'))
-- Fullscreen capture → direct to file in ~/Pictures/Screenshots/
hl.bind(mainMod .. " + SHIFT + P", hl.dsp.exec_cmd('grim ~/Pictures/Screenshots/screenshot-$(date +%Y%m%d-%H%M%S).png && notify-send "Screenshot saved" "Fullscreen"'))
-- Screenrecord 
hl.bind(mainMod .. " + R", hl.dsp.exec_cmd("~/.config/hypr/scripts/screenrecord.sh"))
-- Screenrecord + Mic
hl.bind(mainMod .. " + SHIFT + R", hl.dsp.exec_cmd("~/.config/hypr/scripts/screenrecord-mic.sh"))
-- Voicerecord only
hl.bind(mainMod .. " + CTRL + SHIFT + R", hl.dsp.exec_cmd("~/.config/hypr/scripts/voicerecord.sh"))

--- Execution commands
-- Menus 
hl.bind(mainMod .. " + Space", hl.dsp.exec_cmd(menu))
hl.bind(mainMod .. " + K", hl.dsp.exec_cmd(calc))
hl.bind(mainMod .. " + SHIFT + E", hl.dsp.exec_cmd(emoji))
hl.bind(mainMod .. " + V", hl.dsp.exec_cmd("~/.config/hypr/scripts/cliphist-rofi-img"))
hl.bind(mainMod .. " + D", hl.dsp.exec_cmd("~/.config/hypr/scripts/rofi-math.sh"))
hl.bind(mainMod .. " + B", hl.dsp.exec_cmd("~/.config/hypr/scripts/rofi-bluetooth"))
hl.bind(mainMod .. " + I", hl.dsp.exec_cmd("~/.config/hypr/scripts/rofi-wifi"))
-- Applications
hl.bind(mainMod .. " + Q", hl.dsp.exec_cmd(terminal))
hl.bind(mainMod .. " + SHIFT + Q", hl.dsp.exec_cmd(altTerminal))
hl.bind(mainMod .. " + E", hl.dsp.exec_cmd(fileManager))
hl.bind(mainMod .. " + N", hl.dsp.exec_cmd(editor))
hl.bind(mainMod .. " + L", hl.dsp.exec_cmd(locker))
hl.bind(mainMod .. " + SHIFT + M", hl.dsp.exec_cmd(music))
hl.bind(mainMod .. " + O", hl.dsp.exec_cmd(logout))
hl.bind(mainMod .. " + T", hl.dsp.exec_cmd(monitor))
-- Scripts
hl.bind(mainMod .. " + W", hl.dsp.exec_cmd("~/.config/hypr/scripts/wallpaper.sh"))
hl.bind(mainMod .. " + SHIFT + T", hl.dsp.exec_cmd("~/.config/hypr/scripts/toggle-transparency.sh"))

--- Window commands
-- Basic Window Commands
hl.bind(mainMod .. " + F", hl.dsp.window.fullscreen({ mode = "fullscreen", action = "toggle" }))
hl.bind(mainMod .. " + M", hl.dsp.window.fullscreen({ mode = "maximized", action = "toggle" }))
hl.bind(mainMod .. " + C", hl.dsp.window.close())
hl.bind(mainMod .. " + J", hl.dsp.layout("togglesplit")) -- dwindle only
hl.bind(mainMod .. " + comma", function()
	hl.dispatch(hl.dsp.window.float({ action = "toggle" }))
	hl.dispatch(hl.dsp.window.resize({ x = 900, y = 600, relative = false }))
	hl.dispatch(hl.dsp.window.center())
end)
hl.bind(mainMod .. " + period", hl.dsp.window.pseudo())
hl.bind(mainMod .. " + equal", hl.dsp.layout("splitratio +0.05"))
hl.bind(mainMod .. " + minus", hl.dsp.layout("splitratio -0.05"))

-- Move focus with mainMod + arrow keys
hl.bind(mainMod .. " + left", hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + right", hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + up", hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + down", hl.dsp.focus({ direction = "down" }))

--- Switch workspaces with mainMod + [0-9]
-- Move active window to a workspace with mainMod + SHIFT + [0-9]
for i = 1, 10 do
	local key = i % 10 -- 10 maps to key 0
	hl.bind(mainMod .. " + " .. key, hl.dsp.focus({ workspace = i }))
	hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
end

-- Scroll through existing workspaces with mainMod + scroll
hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + mouse_up", hl.dsp.focus({ workspace = "e-1" }))

--- Edit workspaces
-- Special workspace (scratchpad)
hl.bind(mainMod .. " + S", hl.dsp.workspace.toggle_special("magic"))
hl.bind(mainMod .. " + SHIFT + S", hl.dsp.window.move({ workspace = "special:magic" }))


-- Move/resize windows with mainMod + LMB/RMB and dragging
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

--- Extras
-- Laptop multimedia keys for volume and LCD brightness with WOB, script: ~/.config/hypr/scripts/volume_brightness.sh
hl.bind(
	"XF86AudioRaiseVolume",
	hl.dsp.exec_cmd("~/.config/hypr/scripts/volume_brightness.sh volume_up"),
	{ locked = true, repeating = true }
)
hl.bind(
	"XF86AudioLowerVolume",
	hl.dsp.exec_cmd("~/.config/hypr/scripts/volume_brightness.sh volume_down"),
	{ locked = true, repeating = true }
)
hl.bind(
	"XF86AudioMute",
	hl.dsp.exec_cmd("~/.config/hypr/scripts/volume_brightness.sh volume_mute"),
	{ locked = true, repeating = true }
)
hl.bind(
	"XF86AudioMicMute",
	hl.dsp.exec_cmd("~/.config/hypr/scripts/volume_brightness.sh mic_mute"),
	{ locked = true, repeating = true }
)
hl.bind(
	"XF86MonBrightnessUp",
	hl.dsp.exec_cmd("~/.config/hypr/scripts/volume_brightness.sh brightness_up"),
	{ locked = true, repeating = true }
)
hl.bind(
	"XF86MonBrightnessDown",
	hl.dsp.exec_cmd("~/.config/hypr/scripts/volume_brightness.sh brightness_down"),
	{ locked = true, repeating = true }
)

-- SUPER volume and LCD brightness keybinds
hl.bind(
	mainMod .. " + SHIFT + U",
	hl.dsp.exec_cmd("~/.config/hypr/scripts/volume_brightness.sh brightness_up"),
	{ locked = true, repeating = true }
)
hl.bind(
	mainMod .. " + SHIFT + Y",
	hl.dsp.exec_cmd("~/.config/hypr/scripts/volume_brightness.sh brightness_down"),
	{ locked = true, repeating = true }
)
hl.bind(
	mainMod .. " + SHIFT + equal",
	hl.dsp.exec_cmd("~/.config/hypr/scripts/volume_brightness.sh volume_up"),
	{ locked = true, repeating = true }
)
hl.bind(
	mainMod .. " + SHIFT + minus",
	hl.dsp.exec_cmd("~/.config/hypr/scripts/volume_brightness.sh volume_down"),
	{ locked = true, repeating = true }
)
hl.bind(
	mainMod .. " + SHIFT + BackSpace",
	hl.dsp.exec_cmd("~/.config/hypr/scripts/volume_brightness.sh volume_mute"),
	{ locked = true }
)

-- Requires playerctl
hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"), { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"), { locked = true })

-- Blue light filter control (hyprsunset)
hl.bind(mainMod .. " + U", hl.dsp.exec_cmd("hyprctl hyprsunset temperature -500"), { locked = true, repeating = true })
hl.bind(mainMod .. " + Y", hl.dsp.exec_cmd("hyprctl hyprsunset temperature +500"), { locked = true, repeating = true })
