local M = {}

function M.setup()
    vim.cmd("hi clear")
    if vim.fn.exists("syntax_on") == 1 then
        vim.cmd("syntax reset")
    end
    vim.o.background = "dark"
    vim.g.colors_name = "matugen"

    local set_hl = vim.api.nvim_set_hl

    set_hl(0, "Normal",       { fg = "{{colors.on_surface.default.hex}}", bg = "{{colors.surface.default.hex}}" })
    set_hl(0, "NormalFloat",  { fg = "{{colors.on_surface.default.hex}}", bg = "{{colors.surface_container.default.hex}}" })
    set_hl(0, "Cursor",       { fg = "{{colors.surface.default.hex}}", bg = "{{colors.primary.default.hex}}" })
    set_hl(0, "CursorLine",   { bg = "{{colors.surface_container.default.hex}}" })
    set_hl(0, "Visual",       { bg = "{{colors.primary_container.default.hex}}" })
    set_hl(0, "LineNr",       { fg = "{{colors.outline.default.hex}}" })
    set_hl(0, "CursorLineNr", { fg = "{{colors.primary.default.hex}}", bold = true })
    set_hl(0, "Comment",      { fg = "{{colors.outline.default.hex}}", italic = true })
    set_hl(0, "String",       { fg = "{{colors.primary.default.hex}}" })
    set_hl(0, "Function",     { fg = "{{colors.secondary.default.hex}}" })
    set_hl(0, "Keyword",      { fg = "{{colors.tertiary.default.hex}}", bold = true })
    set_hl(0, "Type",         { fg = "{{colors.tertiary.default.hex}}" })
    set_hl(0, "Constant",     { fg = "{{colors.secondary.default.hex}}" })
    set_hl(0, "Error",        { fg = "{{colors.error.default.hex}}", bold = true })
    set_hl(0, "Pmenu",        { fg = "{{colors.on_surface.default.hex}}", bg = "{{colors.surface_container.default.hex}}" })
    set_hl(0, "PmenuSel",     { fg = "{{colors.surface.default.hex}}", bg = "{{colors.primary.default.hex}}" })
    set_hl(0, "StatusLine",   { fg = "{{colors.on_surface.default.hex}}", bg = "{{colors.surface_container_high.default.hex}}" })
end

return M
