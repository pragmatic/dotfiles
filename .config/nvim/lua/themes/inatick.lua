-- base46's palette for inatick. base46 colours NvChad's own windows (telescope,
-- nvim-tree, cmp, Mason, Lazy, the cheatsheet) from base_30, so each colour is
-- taken from the inatick group named beside it (see inatick/groups.lua).
-- base_16 is iTerm2's ANSI palette.

local M = {}

M.base_30 = {
  white = "#C7C7C7", -- colour 7, Vim's default text in iTerm2
  darker_black = "#121212", -- LineNr, SignColumn, airline section c
  black = "#000000", -- nvim bg
  black2 = "#262626", -- VertSplit
  one_bg = "#303030", -- Pmenu
  one_bg2 = "#3A3A3A", -- PmenuSbar
  one_bg3 = "#444444", -- LineNr text
  grey = "#4E4E4E",
  grey_fg = "#585858", -- Comment
  grey_fg2 = "#626262",
  light_grey = "#6C6C6C", -- CursorColumn, TabLine
  red = "#D75F5F", -- Constant
  baby_pink = "#F0776D", -- Removed
  pink = "#D75FAF", -- Special
  line = "#262626", -- for lines like vertsplit
  green = "#5FD75F", -- Type
  vibrant_green = "#8DF77A", -- Added
  blue = "#5F87D7", -- Directory
  nord_blue = "#5FAFD7", -- Visual
  yellow = "#D7D75F", -- Statement
  sun = "#FEFC7F", -- Search
  purple = "#F07FF8", -- Title
  dark_purple = "#BA3EC1", -- PreProc
  teal = "#87FFAF", -- MoreMsg
  orange = "#D75F00", -- Todo
  cyan = "#5FD7D7", -- Identifier
  statusline_bg = "#121212", -- airline section c
  lightbg = "#303030", -- airline section b
  pmenu_bg = "#00AFD7", -- PmenuSel
  folder_bg = "#5F87D7", -- Directory
}

M.base_16 = {
  base00 = "#000000",
  base01 = "#c91b00",
  base02 = "#00c200",
  base03 = "#c7c400",
  base04 = "#0225c7",
  base05 = "#c930c7",
  base06 = "#00c5c7",
  base07 = "#c7c7c7",
  base08 = "#686868",
  base09 = "#ff6e67",
  base0A = "#5f6a68",
  base0B = "#fffc67",
  base0C = "#6861ff",
  base0D = "#ff77ff",
  base0E = "#60fdff",
  base0F = "#ffffff",
}

M.type = "dark"

M = require("base46").override_theme(M, "inatick")

return M
