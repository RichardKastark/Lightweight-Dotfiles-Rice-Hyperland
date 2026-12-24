-- Options are automatically loaded before lazy.nvim startup
-- Default options that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
-- Add any additional options here

-- Python
-- LSP a usar: "pyright" (default) o "basedpyright" (más estricto)
vim.g.lazyvim_python_lsp = "pyright"

-- Linter: "ruff" (default, más moderno) o "ruff_lsp" (legacy)
vim.g.lazyvim_python_ruff = "ruff"

-- Corrector ortográfico: configurar español e inglés para que no marque palabras en español como erróneas
vim.opt.spelllang = { "es", "en" }



