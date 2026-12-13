return {
  {
    "stevearc/conform.nvim",
    event = "BufWritePre", -- format on save
    opts = require "configs.conform",
  },

  {
    "neovim/nvim-lspconfig",
    config = function()
      require "configs.lspconfig"
    end,
  },

  -- Plugins from .vimrc. NvChad loads plugins lazily, so each one says when to
  -- load, and its g: settings go in init, which runs before it loads.
  -- NvChad replaces some: its statusline (airline), nvim-tree (NERDTree) and
  -- indent-blankline (vim-indent-guides). Neovim has gc commenting built in
  -- (vim-commentary), its own syntax files and treesitter (vim-polyglot), and
  -- gopls through nvim-lspconfig with gofmt on save through conform (vim-go).

  { "godlygeek/tabular", cmd = "Tabularize" },

  {
    "dense-analysis/ale",
    event = { "BufReadPost", "BufNewFile" },
    init = function()
      vim.g.ale_virtualtext_cursor = "disabled"
      -- Leave language servers such as gopls to Neovim's LSP client.
      vim.g.ale_disable_lsp = 1
    end,
  },

  {
    "tpope/vim-fugitive",
    dependencies = { "tpope/vim-rhubarb" },
    cmd = { "G", "Git", "GBrowse", "Gdiffsplit", "Gvdiffsplit", "Gedit", "Gread", "Gwrite", "Ggrep", "GMove", "GRename", "GDelete" },
  },

  {
    "hashivim/vim-terraform",
    ft = { "terraform", "hcl" },
    init = function()
      vim.g.terraform_fmt_on_save = 1
      vim.g.terraform_binary_path = "terraform"
    end,
  },

  {
    "charlespascoe/vim-go-syntax",
    ft = "go",
    init = function()
      vim.g.go_highlight_parens = 0
      vim.g.go_highlight_braces = 0
      vim.g.go_highlight_brackets = 0
      vim.g.go_highlight_dot = 0
    end,
  },

  {
    "preservim/tagbar",
    cmd = "TagbarToggle",
    init = function()
      vim.g.tagbar_autoshowtag = 1
      vim.g.tagbar_sort = 0
      vim.g.tagbar_singleclick = 1
      vim.g.tagbar_type_ansible = {
        ctagstype = "ansible",
        kinds = { "t:tasks", "h:hosts" },
        sort = 0,
      }
      vim.g.tagbar_type_terraform = {
        ctagstype = "terraform",
        kinds = { "r:resources", "m:modules", "o:outputs", "v:variables", "f:tfvars", "d:data" },
        sort = 0,
      }
    end,
  },

  -- Highlights trailing whitespace in every buffer, and gives :StripWhitespace.
  { "ntpeters/vim-better-whitespace", lazy = false },

  {
    "christoomey/vim-system-copy",
    keys = { { "cp", mode = { "n", "x" } }, "cP", "cv", "cV" },
  },

  { "bullets-vim/bullets.vim", ft = { "markdown", "text", "gitcommit" } },

  -- Its <C-h/j/k/l> mappings are in mappings.lua, after NvChad's own.
  {
    "christoomey/vim-tmux-navigator",
    cmd = { "TmuxNavigateLeft", "TmuxNavigateDown", "TmuxNavigateUp", "TmuxNavigateRight", "TmuxNavigatePrevious" },
  },
}
