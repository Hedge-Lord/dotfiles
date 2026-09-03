-- =========================================
-- Basic options
-- =========================================
vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.clipboard = "unnamedplus"
vim.opt.expandtab = true
vim.opt.shiftwidth = 2
vim.opt.tabstop = 2
vim.opt.smartindent = true
vim.opt.wrap = false
vim.opt.termguicolors = true
vim.opt.cursorline = true
vim.opt.splitright = true
vim.opt.splitbelow = true

-- Faster updatetime for LSP, etc.
vim.opt.updatetime = 250

-- Leader
vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- Reload config on write
vim.api.nvim_create_autocmd("BufWritePost", {
  pattern = vim.fn.expand("$MYVIMRC"),
  command = "source $MYVIMRC",
})

-- =========================================
-- Keymaps (basic)
-- =========================================
local map = vim.keymap.set

-- Better window navigation
map("n", "<C-h>", "<C-w>h", { silent = true })
map("n", "<C-j>", "<C-w>j", { silent = true })
map("n", "<C-k>", "<C-w>k", { silent = true })
map("n", "<C-l>", "<C-w>l", { silent = true })

-- Clear search highlights
map("n", "<Esc>", "<cmd>nohlsearch<CR>", { silent = true })

-- =========================================
-- Bootstrap lazy.nvim
-- =========================================
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.uv.fs_stat(lazypath) then
  vim.fn.system({
    "git", "clone", "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git",
    lazypath,
  })
end
vim.opt.rtp:prepend(lazypath)

-- =========================================
-- Plugins
-- =========================================
require("lazy").setup({
  -- Theme
  {
    "folke/tokyonight.nvim",
    lazy = false,
    priority = 1000,
    config = function()
      vim.cmd.colorscheme("tokyonight-night")
    end,
  },

  -- Treesitter
  {
    "nvim-treesitter/nvim-treesitter",
    build = ":TSUpdate",
    config = function()
      require("nvim-treesitter.configs").setup({
        highlight = { enable = not vim.g.vscode },
        indent = { enable = true },
        ensure_installed = {
          "lua", "vim", "vimdoc",
          "python", "javascript", "typescript",
          "go", "c", "cpp", "json", "bash",
        },
      })
    end,
  },

  -- LSP configs bag (no require('lspconfig') usage)
  {
    "neovim/nvim-lspconfig",
    config = function()
      -- nvim-cmp capabilities
      local ok_cmp, cmp_lsp = pcall(require, "cmp_nvim_lsp")
      local capabilities = vim.lsp.protocol.make_client_capabilities()
      if ok_cmp then
        capabilities = cmp_lsp.default_capabilities(capabilities)
      end

      -- Set global defaults for all LSPs
      vim.lsp.config("*", {
        capabilities = capabilities,
      })

      -- Enable core servers (requires the actual language servers on PATH)
      -- Install separately:
      --   npm i -g pyright typescript-language-server typescript
      --   brew install gopls llvm (for clangd)
      vim.lsp.enable({
        "pyright",
        "ts_ls",   -- replaces deprecated tsserver
        "gopls",
        "clangd",
      })

      -- Lua LSP only if lua-language-server exists
      if vim.fn.executable("lua-language-server") == 1 then
        vim.lsp.config("lua_ls", {
          settings = {
            Lua = {
              diagnostics = { globals = { "vim" } },
            },
          },
        })
        vim.lsp.enable("lua_ls")
      end

      -- Optional: basic LSP keymaps on attach
      vim.api.nvim_create_autocmd("LspAttach", {
        callback = function(args)
          local bufnr = args.buf
          local bufmap = function(mode, lhs, rhs)
            vim.keymap.set(mode, lhs, rhs, { buffer = bufnr, silent = true })
          end

          bufmap("n", "gd", vim.lsp.buf.definition)
          bufmap("n", "gr", vim.lsp.buf.references)
          bufmap("n", "K", vim.lsp.buf.hover)
          bufmap("n", "<leader>rn", vim.lsp.buf.rename)
          bufmap("n", "<leader>ca", vim.lsp.buf.code_action)
          bufmap("n", "<leader>f", function()
            vim.lsp.buf.format({ async = true })
          end)
        end,
      })
    end,
  },

  -- Autocompletion
  {
    "hrsh7th/nvim-cmp",
    dependencies = {
      "hrsh7th/cmp-nvim-lsp",
      "L3MON4D3/LuaSnip",
    },
    config = function()
      local cmp = require("cmp")
      local luasnip = require("luasnip")

      cmp.setup({
        snippet = {
          expand = function(args)
            luasnip.lsp_expand(args.body)
          end,
        },
        mapping = {
          ["<C-n>"] = cmp.mapping.select_next_item(),
          ["<C-p>"] = cmp.mapping.select_prev_item(),
          ["<CR>"] = cmp.mapping.confirm({ select = true }),
          ["<C-Space>"] = cmp.mapping.complete(),
        },
        sources = {
          { name = "nvim_lsp" },
        },
      })
    end,
  },

  -- Telescope
  {
    "nvim-telescope/telescope.nvim",
    dependencies = { "nvim-lua/plenary.nvim" },
    config = function()
      local telescope = require("telescope")
      telescope.setup({})

      -- Keymaps
      vim.keymap.set("n", "<leader>ff", "<cmd>Telescope find_files<CR>", { silent = true })
      vim.keymap.set("n", "<leader>fg", "<cmd>Telescope live_grep<CR>", { silent = true })
      vim.keymap.set("n", "<leader>fb", "<cmd>Telescope buffers<CR>", { silent = true })
    end,
  },

  -- File explorer
  {
    "nvim-tree/nvim-tree.lua",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    config = function()
      require("nvim-tree").setup({})
      vim.keymap.set("n", "<leader>e", "<cmd>NvimTreeToggle<CR>", { silent = true })
    end,
  },

  -- Statusline
  {
    "nvim-lualine/lualine.nvim",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    config = function()
      require("lualine").setup({
        options = {
          theme = "tokyonight",
          section_separators = "",
          component_separators = "",
        },
      })
    end,
  },
}, {
  ui = {
    border = "rounded",
  },
})

local map = vim.keymap.set

-- Word movement (Option)
map("i", "<M-b>", "<C-o>b", { silent = true })
map("i", "<M-f>", "<C-o>w", { silent = true })
map("i", "<M-BS>", "<C-w>", { silent = true })

-- Line movement (Command)
map("i", "<C-a>", "<Home>", { silent = true })
map("i", "<C-e>", "<End>", { silent = true })
map("i", "<C-u>", "<C-o>0<C-o>d$", { silent = true })

-- Command-line mode too
map("c", "<M-b>", "<S-Left>")
map("c", "<M-f>", "<S-Right>")
map("c", "<M-BS>", "<C-w>")

