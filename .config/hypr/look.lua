--------------------------------
---- LOOK/TRANSPARENCY/BLUR ----
--------------------------------

-- Refer to https://wiki.hypr.land/Configuring/Basics/Variables/

-- Windows look 

local colors = require("colors")

hl.config({
    general = {
        gaps_in  = 3,
        gaps_out = 10,

        border_size = 2,

        col = {
            active_border   = { colors = {colors.active_border, colors.active_border2}, angle = 45 },
            inactive_border = colors.inactive_border,
        },
        resize_on_border = false, -- Set to true to enable resizing windows by clicking and dragging on borders and gaps
        allow_tearing = false, -- Please see https://wiki.hypr.land/Configuring/Advanced-and-Cool/Tearing/ before you turn this on
        layout = "dwindle",
    },

    decoration = {
        rounding       = 15,
        rounding_power = 3,

-- Change transparency of focused and unfocused windows

        active_opacity   = 0.9,
        inactive_opacity = 0.7,

        shadow = {
            enabled      = true,
            range        = 4,
            render_power = 3,
            color        = 0xee1a1a1a,
        },

        blur = {
            enabled   = true,
            size      = 3,
            passes    = 1,
            vibrancy  = 0.1696,
        },

        wobble = {
            enabled   = true,
            mesh      = 12,
            stiffness = 200,
            damping   = 12,
            mass      = 1,
            intensity = 0.2,
        },
    },

    animations = {
        enabled = true,
    },
})

-- Keep terminals transparent regardless of global opacity overrides (When SUPER + SHIFT + T)

hl.window_rule({
    name  = "transparent-kitty",
    match = { class = "^(kitty)$" },

    opacity = "0.85 0.85 override",
})

hl.window_rule({
    name  = "transparent-foot",
    match = { class = "^(foot)$" },

    opacity = "0.85 0.85 override",
})

