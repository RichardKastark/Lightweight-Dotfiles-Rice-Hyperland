-- Autocmds are automatically loaded on the VeryLazy event
-- Default autocmds that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/autocmds.lua
--
-- Add any additional autocmds here
-- with `vim.api.nvim_create_autocmd`
--
-- Or remove existing autocmds by their group name (which is prefixed with `lazyvim_` for the defaults)
-- e.g. vim.api.nvim_del_augroup_by_name("lazyvim_wrap_spell")

local function load_matugen()
    local path = os.getenv("HOME") .. "/.config/nvim/generated.lua"
    local ok, theme = pcall(dofile, path)
    if ok and theme and theme.setup then
        theme.setup()
    else
        vim.notify("Matugen aún no ha generado un tema — usando el colorscheme por defecto de LazyVim", vim.log.levels.INFO)
    end
end

load_matugen()

vim.api.nvim_create_autocmd("Signal", {
    pattern = "SIGUSR1",
    callback = load_matugen,
})
