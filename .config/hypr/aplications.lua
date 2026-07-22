-- Set your preferred text editor (accessible globally in keybinds.lua)
-- See https://wiki.hypr.land/Configuring/Basics/Autostart/

-- Autostart necessary processes (like notifications daemons, status bars, etc.)
-- Or execute your favorite apps at launch like this:
--
-- hl.on("hyprland.start", function ()
--   hl.exec_cmd(terminal)
--   hl.exec_cmd("nm-applet")
--   hl.exec_cmd("waybar & hyprpaper & firefox")
-- end)

-- Start Waybar in the background when booting Hyprland

hl.on("hyprland.start", function()
	hl.exec_cmd(
		"dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP && systemctl --user restart waybar"
	)
	hl.exec_cmd("wl-paste --type text --watch cliphist store")
	hl.exec_cmd("wl-paste --type image --watch cliphist store")
	hl.exec_cmd("awww-daemon")
	hl.exec_cmd("~/.config/hypr/scripts/wallpaper.sh --init")
	hl.exec_cmd("hypridle")
	hl.exec_cmd("hyprsunset")
	hl.exec_cmd("mako") -- optional, D-Bus activates it automatically if not added here
	hl.exec_cmd("~/.config/hypr/scripts/wob.sh &")
	hl.exec_cmd("~/.config/hypr/scripts/bt-notify.sh")
	-- User extras "mpd" is a daemon for rmpc music player
	hl.exec_cmd("mpd &")
	-- If you add swayosd-server, swww or the cursor later, they go in here:
	-- hl.exec_cmd("hyprctl setcursor Bibata-Modern-Ice 24")
end)
