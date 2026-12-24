-- Configuración centralizada de LSP, Mason, linters y formatters
-- Nota: vim.g.lazyvim_python_lsp y vim.g.lazyvim_python_ruff siguen en lua/config/options.lua
-- porque LazyVim los lee antes de cargar los plugins.
return {
  -- Mason: instalación automática de LSPs, linters, formatters y debuggers
  {
    "mason-org/mason.nvim",
    opts = function(_, opts)
      opts.ensure_installed = opts.ensure_installed or {}
      vim.list_extend(opts.ensure_installed, {
        -- Python
        "pyright",
        "ruff",
        "debugpy",

        -- C/C++
        "clangd",
        "clang-format",
        "codelldb",

        -- Markdown
        "marksman",
        "markdown-toc",

        -- Lua
        "lua-language-server",
        "stylua",

        -- Shell
        "shfmt",
      })
    end,
  },

  -- Linters (nvim-lint)
  {
    "mfussenegger/nvim-lint",
    opts = {
      linters_by_ft = {
        -- Desactivar markdownlint para evitar ruido visual en tus notas
        markdown = {},
      },
    },
  },

  -- Agrega aquí futuros overrides de neovim/nvim-lspconfig o stevearc/conform.nvim
}
