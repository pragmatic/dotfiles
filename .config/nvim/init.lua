vim.g.base46_cache = vim.fn.stdpath "data" .. "/base46/"
vim.g.mapleader = " "

-- bootstrap lazy and all plugins
local lazypath = vim.fn.stdpath "data" .. "/lazy/lazy.nvim"

if not vim.uv.fs_stat(lazypath) then
  local repo = "https://github.com/folke/lazy.nvim.git"
  vim.fn.system { "git", "clone", "--filter=blob:none", repo, "--branch=stable", lazypath }
end

vim.opt.rtp:prepend(lazypath)

-- Show Vim's inatick colours over base46's.
require("inatick").setup_nvchad()

local lazy_config = require "configs.lazy"

-- load plugins
require("lazy").setup({
  {
    "NvChad/NvChad",
    lazy = false,
    branch = "v2.5",
    import = "nvchad.plugins",
  },

  { import = "plugins" },
}, lazy_config)

-- load theme
dofile(vim.g.base46_cache .. "defaults")
dofile(vim.g.base46_cache .. "statusline")
-- Neovim draws the first screen before VimEnter, so put inatick back now.
require("inatick").reapply_nvchad()
-- The statusline in vim-airline's colours.
require("inatick.statusline").setup()
-- The tabline in vim-airline's colours.
require("inatick.tabline").setup()

require "options"
require "autocmds"

vim.schedule(function()
  require "mappings"
end)
