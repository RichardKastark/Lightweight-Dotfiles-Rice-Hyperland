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
	-- Ensure laptop internal keyboard always starts enabled on boot/login
	hl.device({ name = "at-translated-set-2-keyboard", enabled = true })
	hl.exec_cmd("rm -f \"${XDG_RUNTIME_DIR:-/run/user/$(id -u)}/kb-watch.active\" && systemctl --user stop kb-watch.service || true")
	hl.exec_cmd(
		"dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP && systemctl --user restart waybar hyprpolkitagent"
	)
	-- Force Dark Mode theme propagation via GSettings
	hl.exec_cmd("gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark'")
	hl.exec_cmd("gsettings set org.gnome.desktop.interface gtk-theme 'Adwaita-dark'")
	hl.exec_cmd("gsettings set org.gnome.desktop.interface cursor-theme 'Kitty'")
	hl.exec_cmd("gsettings set org.gnome.desktop.interface cursor-size 16")
	hl.exec_cmd("hyprctl setcursor Kitty 16")
	-- Aplications
	hl.exec_cmd("wl-clip-persist --clipboard regular --ignore-event-on-error")
	hl.exec_cmd("wl-paste --type text --watch cliphist store")
	hl.exec_cmd("wl-paste --type image --watch ~/.config/hypr/scripts/cliphist-store-image.sh")
	hl.exec_cmd("awww-daemon")
	hl.exec_cmd("hypridle")
	hl.exec_cmd("hyprsunset")
	-- Scripts
	hl.exec_cmd("~/.config/hypr/scripts/wallpaper.sh --init")
	hl.exec_cmd("~/.config/hypr/scripts/wob.sh &")
	hl.exec_cmd("~/.config/hypr/scripts/bt-notify.sh")
end)

-- Preserve kb-off state across Hyprland config reloads if FreeWolf is still connected
hl.on("config.reloaded", function()
	local runtime_dir = os.getenv("XDG_RUNTIME_DIR")
	if not runtime_dir then
		return
	end
	local state_file = runtime_dir .. "/kb-watch.active"
	local f = io.open(state_file, "r")
	if not f then
		return
	end
	f:close()

	local has_freewolf = false
	for _, dev in ipairs(hl.get_devices()) do
		if dev.type == "keyboard" and dev.name then
			local lower = dev.name:lower()
			local is_freewolf = (
				lower:find("freewolf", 1, true)
				or lower:find("free-wolf", 1, true)
				or lower:find("free_wolf", 1, true)
				or lower:find("free wolf", 1, true)
				or lower:find("f68", 1, true)
			) ~= nil
			local is_subdev = (
				lower:find("system-control", 1, true)
				or lower:find("consumer-control", 1, true)
			) ~= nil
			if is_freewolf and not is_subdev then
				has_freewolf = true
				break
			end
		end
	end

	if has_freewolf then
		hl.device({ name = "at-translated-set-2-keyboard", enabled = false })
	else
		os.remove(state_file)
		hl.device({ name = "at-translated-set-2-keyboard", enabled = true })
		hl.exec_cmd("systemctl --user stop kb-watch.service || true")
	end
end)
