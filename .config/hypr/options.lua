-------------------------------
---- ENVIRONMENT VARIABLES ----
-------------------------------

-- See https://wiki.hypr.land/Configuring/Advanced-and-Cool/Environment-variables/

-- Cursor and GTK themes
hl.env("XCURSOR_THEME", "Kitty")
hl.env("XCURSOR_SIZE", "16")
hl.env("HYPRCURSOR_THEME", "Kitty")
hl.env("HYPRCURSOR_SIZE", "16")
hl.env("GTK_USE_PORTAL", "1")
hl.env("GTK_THEME", "Adwaita:dark")

-- Electron and Chromium apps
hl.env("ELECTRON_OZONE_PLATFORM_HINT", "auto")
hl.env("NO_AT_BRIDGE", "1")

-- Qt applications
hl.env("QT_QPA_PLATFORM", "wayland;xcb")
hl.env("QT_AUTO_SCREEN_SCALE_FACTOR", "1")
hl.env("QT_WAYLAND_DISABLE_WINDOWDECORATION", "1")

-- GTK and Clutter backends
hl.env("GDK_BACKEND", "wayland,x11,*")
hl.env("CLUTTER_BACKEND", "wayland")

-- SDL games and engines
hl.env("SDL_VIDEODRIVER", "wayland")

-- XDG session identification
hl.env("XDG_CURRENT_DESKTOP", "Hyprland")
hl.env("XDG_SESSION_TYPE", "wayland")
hl.env("XDG_SESSION_DESKTOP", "Hyprland")


-----------------------
----- PERMISSIONS -----
-----------------------

-- See https://wiki.hypr.land/Configuring/Advanced-and-Cool/Permissions/
-- Please note permission changes here require a Hyprland restart and are not applied on-the-fly
-- for security reasons

-- hl.config({
--   ecosystem = {
--     enforce_permissions = true,
--   },
-- })

-- hl.permission("/usr/(bin|local/bin)/grim", "screencopy", "allow")
-- hl.permission("/usr/(lib|libexec|lib64)/xdg-desktop-portal-hyprland", "screencopy", "allow")
-- hl.permission("/usr/(bin|local/bin)/hyprpm", "plugin", "allow")

----------------
----  MISC  ----
----------------

hl.config({
    xwayland = {
        force_zero_scaling = true,
    },
    render = {
        direct_scanout = 2,              -- Auto: bypass compositor for fullscreen games/video
    },
    misc = {
        force_default_wallpaper = 0,     -- Disable default mascot wallpapers (awww handles wallpaper)
        disable_hyprland_logo   = true,  -- Disable default Hyprland logo background texture
        focus_on_activate       = true,  -- Focus existing windows (e.g. single-instance apps) when activated
    },
})


