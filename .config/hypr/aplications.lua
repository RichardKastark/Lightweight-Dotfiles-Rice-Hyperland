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

hl.on("hyprland.start", function()
	-- Clean any zombie hyprlock processes from previous session
	hl.exec_cmd("killall -9 hyprlock || true")
	hl.exec_cmd(
		"dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP && systemctl --user restart waybar"
	)
	-- Force Dark Mode theme propagation via GSettings
	hl.exec_cmd("gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark'")
	hl.exec_cmd("gsettings set org.gnome.desktop.interface gtk-theme 'Adwaita-dark'")
	-- Aplications
	hl.exec_cmd("wl-paste --type text --watch cliphist store")
	hl.exec_cmd("wl-paste --type image --watch cliphist store")
	hl.exec_cmd("awww-daemon")
	hl.exec_cmd("hypridle")
	hl.exec_cmd("hyprsunset")
	hl.exec_cmd("mpd &") -- User extras "mpd" is a daemon for rmpc music player
	-- Scripts
	hl.exec_cmd("~/.config/hypr/scripts/wallpaper.sh --init")
	hl.exec_cmd("~/.config/hypr/scripts/wob.sh &")
	hl.exec_cmd("~/.config/hypr/scripts/bt-notify.sh")
end)
