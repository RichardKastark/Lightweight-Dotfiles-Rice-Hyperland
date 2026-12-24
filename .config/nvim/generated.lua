local M = {}

function M.setup()
    vim.cmd("hi clear")
    if vim.fn.exists("syntax_on") == 1 then
        vim.cmd("syntax reset")
    end
    vim.o.background = "dark"
    vim.g.colors_name = "matugen"

    local set_hl = vim.api.nvim_set_hl

    set_hl(0, "Normal",       { fg = "#e4e2e3", bg = "#131314" })
    set_hl(0, "NormalFloat",  { fg = "#e4e2e3", bg = "#1f2021" })
    set_hl(0, "Cursor",       { fg = "#131314", bg = "#bdc8d4" })
    set_hl(0, "CursorLine",   { bg = "#1f2021" })
    set_hl(0, "Visual",       { bg = "#3d4852" })
    set_hl(0, "LineNr",       { fg = "#919091" })
    set_hl(0, "CursorLineNr", { fg = "#bdc8d4", bold = true })
    set_hl(0, "Comment",      { fg = "#919091", italic = true })
    set_hl(0, "String",       { fg = "#bdc8d4" })
    set_hl(0, "Function",     { fg = "#c1c7ce" })
    set_hl(0, "Keyword",      { fg = "#b8c8d9", bold = true })
    set_hl(0, "Type",         { fg = "#b8c8d9" })
    set_hl(0, "Constant",     { fg = "#c1c7ce" })
    set_hl(0, "Error",        { fg = "#ffb4ab", bold = true })
    set_hl(0, "Pmenu",        { fg = "#e4e2e3", bg = "#1f2021" })
    set_hl(0, "PmenuSel",     { fg = "#131314", bg = "#bdc8d4" })
    set_hl(0, "StatusLine",   { fg = "#e4e2e3", bg = "#292a2b" })
end

return M
