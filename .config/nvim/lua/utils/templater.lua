local M = {}

local days_es = {
  ["Sunday"] = "Domingo",
  ["Monday"] = "Lunes",
  ["Tuesday"] = "Martes",
  ["Wednesday"] = "Miércoles",
  ["Thursday"] = "Jueves",
  ["Friday"] = "Viernes",
  ["Saturday"] = "Sábado",
}

local function format_date(arg)
  local fmt = arg:gsub('"', ""):gsub("'", ""):gsub("%s+", "")
  if fmt == "DD-MM-YYYY" then
    return os.date("%d-%m-%Y")
  elseif fmt == "dddd" then
    local day = os.date("%A")
    return days_es[day] or day
  elseif fmt == "" then
    return os.date("%d-%m-%Y %H:%M")
  else
    return os.date("%d-%m-%Y")
  end
end

-- Parsea dinámicamente tags de Templater (<% ... %>) en el buffer actual
function M.parse_templater_tags()
  local bufnr = vim.api.nvim_get_current_buf()
  if not vim.api.nvim_get_option_value("modifiable", { buf = bufnr }) then
    return
  end

  local lines = vim.api.nvim_buf_get_lines(bufnr, 0, -1, false)
  local changed = false

  for i, line in ipairs(lines) do
    local new_line = line

    -- 1. Reemplazar <% tp.file.creation_date("...") %> o <% tp.file.creation_date() %>
    new_line = new_line:gsub("<%%s*tp%.file%.creation_date%(([^)]*)%)%s*%%>", format_date)

    -- 2. Reemplazar <% tp.date.now("...") %> o <% tp.date.now() %>
    new_line = new_line:gsub("<%%s*tp%.date%.now%(([^)]*)%)%s*%%>", format_date)

    -- 3. Reemplazar <% tp.file.title %>
    new_line = new_line:gsub("<%%s*tp%.file%.title%s*%%>", function()
      return vim.fn.expand("%:t:r")
    end)

    if new_line ~= line then
      lines[i] = new_line
      changed = true
    end
  end

  if changed then
    vim.api.nvim_buf_set_lines(bufnr, 0, -1, false, lines)
    vim.cmd("silent! write")
  end
end

return M
