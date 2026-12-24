-- Configuración centralizada de notas: Obsidian, tablas Markdown e imágenes con Snacks
local vault_name = "SiMoriorNoEram"
local vault_path = vim.fn.expand("~/Sync/" .. vault_name)
local media_folder = "Obsidian General Configurations/Media"
local templates_folder = "Obsidian General Configurations/Templater"

return {
  -- Integración principal con Obsidian
  {
    "epwalsh/obsidian.nvim",
    version = "*",
    lazy = true,
    ft = "markdown",
    dependencies = {
      "nvim-lua/plenary.nvim",
    },
    opts = {
      workspaces = {
        {
          name = vault_name,
          path = vault_path,
        },
      },

      -- Autocompletado nativo (LazyVim usa blink.cmp)
      completion = {
        nvim_cmp = false,
        min_chars = 2,
      },

      -- Manejo de attachments (imágenes)
      attachments = {
        img_folder = media_folder,

        img_name_func = function()
          local name = vim.fn.input("Nombre de la imagen: ")
          if name == "" then
            return tostring(os.time())
          else
            return name:gsub(" ", "-")
          end
        end,

        img_text_func = function(_, path)
          local name = vim.fs.basename(tostring(path))
          return string.format("![[%s]]", name)
        end,
      },

      -- Templates de Obsidian
      templates = {
        folder = templates_folder,
        date_format = "%d-%m-%Y",
        time_format = "%H:%M",
      },

      -- Integración de picker
      picker = {
        name = "snacks.picker",
      },
    },
    keys = {
      { "<leader>on", "<cmd>ObsidianNew<cr>", desc = "Nueva nota" },
      { "<leader>os", "<cmd>ObsidianSearch<cr>", desc = "Buscar notas" },
      { "<leader>oq", "<cmd>ObsidianQuickSwitch<cr>", desc = "Cambiar nota" },
      { "<leader>ob", "<cmd>ObsidianBacklinks<cr>", desc = "Backlinks de la nota" },
      { "<leader>ot", "<cmd>ObsidianTemplate<cr>", desc = "Insertar template" },
      { "<leader>op", "<cmd>ObsidianPasteImg<cr>", desc = "Pegar imagen desde el portapapeles" },
      { "<leader>oo", "<cmd>ObsidianOpen<cr>", desc = "Abrir en la app de Obsidian" },
      { "<leader>od", "<cmd>ObsidianToday<cr>", desc = "Nota diaria de hoy" },
      { "<leader>ox", "<cmd>ObsidianParseTemplater<cr>", desc = "Parsear tags de Templater" },
    },
    config = function(_, opts)
      local templater = require("utils.templater")
      require("obsidian").setup(opts)

      -- Comando manual para procesar tags de Templater
      vim.api.nvim_create_user_command("ObsidianParseTemplater", templater.parse_templater_tags, {})

      -- Autocomando para procesar Templater automáticamente en notas del vault
      vim.api.nvim_create_autocmd({ "BufReadPost", "BufNewFile", "BufWritePre" }, {
        group = vim.api.nvim_create_augroup("ObsidianTemplaterParser", { clear = true }),
        pattern = vault_path .. "/**/*.md",
        callback = function()
          vim.defer_fn(templater.parse_templater_tags, 50)
        end,
      })
    end,
  },

  -- Edición de tablas en Markdown
  {
    "SCJangra/table-nvim",
    ft = "markdown",
    opts = {}, -- atajos por defecto con Alt
  },

  -- Visualización de imágenes inline en Markdown/Obsidian usando Snacks + Kitty
  {
    "folke/snacks.nvim",
    opts = {
      image = {
        enabled = true,
        doc = {
          inline = true,
        },
        meta = {
          io = "kitty",
        },
        resolve = function(path, src)
          -- 1. Intentar resolver mediante la API oficial de obsidian.nvim si ya está cargada
          local ok, api = pcall(require, "obsidian.api")
          if ok and api.path_is_note(path) then
            local resolved = api.resolve_attachment_path(src)
            if resolved then
              return tostring(resolved)
            end
          end

          -- 2. Fallback directo al directorio de Media del vault
          if path:find("/Sync/" .. vault_name .. "/", 1, true) then
            local clean_src = src:gsub("%%20", " "):gsub("^file://", "")
            local filename = vim.fs.basename(clean_src)
            local full_path = vault_path .. "/" .. media_folder .. "/" .. filename

            if vim.uv.fs_stat(full_path) then
              return full_path
            end
          end
        end,
      },
    },
  },
}
