-- Neovim version of the inatick colorscheme in ~/.vim/colors/inatick.vim.
--
-- inatick.groups is generated from terminal Vim's highlight groups by
-- scripts/inatick-from-vim.py, with the colours iTerm2 draws for them.
local M = {}

local groups = require "inatick.groups"

-- Groups only Neovim has, set to what Vim shows in the same place.
local extras = {
  -- Vim's syntax files leave variables in the default colour.
  ["@variable"] = {},
  -- Vim draws 'listchars' with SpecialKey.
  Whitespace = { link = "SpecialKey" },
  -- Vim's popup windows use Pmenu (Popup, PopupBorder and PopupTitle link to it).
  NormalFloat = { link = "Pmenu" },
  FloatBorder = { link = "Pmenu" },
  FloatTitle = { link = "Pmenu" },
}

-- inatick.vim clears SpecialKey once a Go file is opened, so tabs in Go are not
-- highlighted. It stays cleared until the colorscheme is loaded again.
local go_opened = false

vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("inatick", { clear = true }),
  pattern = "go",
  callback = function()
    go_opened = true
    vim.api.nvim_set_hl(0, "SpecialKey", {})
  end,
})

-- Set every inatick group, except the names in skip.
function M.apply(skip)
  skip = skip or {}
  for _, set in ipairs { groups, extras } do
    for name, spec in pairs(set) do
      if not skip[name] then
        vim.api.nvim_set_hl(0, name, spec)
      end
    end
  end
  if go_opened then
    vim.api.nvim_set_hl(0, "SpecialKey", {})
  end
end

-- Load the colorscheme, as :colorscheme inatick does in Vim.
function M.load()
  go_opened = false
  M.apply()
end

-- NvChad's base46 sets its own colours for many of Vim's groups and Neovim's
-- defaults. It sets some at startup and others as plugins load: syntax and
-- treesitter with nvim-treesitter, git with gitsigns, lsp with lspconfig. So
-- keep Neovim's default highlights from before base46 runs, and after startup
-- and after every plugin load put them back and set inatick's groups again.
--
-- base46 keeps colouring what only NvChad has, such as telescope and nvim-tree,
-- and the statusline and tabline, which NvChad draws in place of Vim's. It
-- colours them from themes/inatick.lua's palette, which uses inatick's colours.
-- Call this before base46 loads anything, and M.reapply_nvchad() right after
-- init.lua loads base46's defaults, so the first screen is drawn in inatick.
function M.setup_nvchad()
  local nvchad_ui = {
    StatusLine = true,
    StatusLineNC = true,
    StatusLineTerm = true,
    StatusLineTermNC = true,
    TabLine = true,
    TabLineFill = true,
    TabLineSel = true,
  }

  -- base46 colours the windows of most of NvChad's dialogs with NormalFloat,
  -- which extras links to Pmenu. Completion and telescope's selected row get
  -- colours of their own, so link them to the groups Vim draws them with.
  local dialogs = {
    CmpPmenu = { link = "Pmenu" },
    CmpItemAbbr = { link = "Pmenu" },
    CmpDoc = { link = "Pmenu" },
    TelescopeSelection = { link = "PmenuSel" },
  }

  local defaults = {}
  for name, spec in pairs(vim.api.nvim_get_hl(0, {})) do
    -- A default link would not replace what base46 set.
    spec.default = nil
    defaults[name] = spec
  end

  local function reapply()
    for name, spec in pairs(defaults) do
      if not nvchad_ui[name] then
        vim.api.nvim_set_hl(0, name, spec)
      end
    end
    M.apply(nvchad_ui)
    for name, spec in pairs(dialogs) do
      vim.api.nvim_set_hl(0, name, spec)
    end
  end
  M.reapply_nvchad = reapply

  local group = vim.api.nvim_create_augroup("inatick_nvchad", { clear = true })
  vim.api.nvim_create_autocmd("VimEnter", { group = group, callback = reapply })
  vim.api.nvim_create_autocmd("User", { group = group, pattern = "LazyLoad", callback = reapply })
end

return M
