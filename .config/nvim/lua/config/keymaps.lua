-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here

vim.keymap.set("i", "<C-l>", "<Esc>", { desc = "Salir de insert" })

-- Compilar y ejecutar el archivo actual (C y Python) usando Snacks.terminal
vim.keymap.set("n", "<leader>r", function()
  local dir = vim.fn.expand("%:p:h")
  local file = vim.fn.expand("%:t")
  local file_no_ext = vim.fn.expand("%:t:r")
  local ft = vim.bo.filetype

  if ft == "c" then
    vim.cmd("write")
    -- Compila usando la regla implícita de make y ejecuta el ejecutable generado
    local cmd = { "sh", "-c", 'make -- "$1" && "./$1"', "sh", file_no_ext }
    Snacks.terminal.open(cmd, { cwd = dir, auto_close = false })
  elseif ft == "python" then
    vim.cmd("write")
    Snacks.terminal.open({ "python3", file }, { cwd = dir, auto_close = false })
  else
    vim.notify("Tipo de archivo no soportado para ejecución automática", vim.log.levels.WARN)
  end
end, { desc = "Run current C or Python file" })

