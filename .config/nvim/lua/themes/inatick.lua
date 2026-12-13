-- credits to original theme https://github.com/FrenzyExists/aquarium-vim
-- This is just a modified version of it

local M = {}

M.base_30 = {
  white = "#ced4df",
  darker_black = "#1c1c26",
  black = "#000000", --  nvim bg
  black2 = "#25252f",
  one_bg = "#2a2a34",
  one_bg2 = "#34343e",
  one_bg3 = "#3e3e48",
  grey = "#484852",
  grey_fg = "#4e4e58",
  grey_fg2 = "#54545e",
  light_grey = "#5a5a64",
  red = "#ebb9b9",
  baby_pink = "#EAC1C1",
  pink = "#E9D1D1",
  line = "#2d2d37", -- for lines like vertsplit
  green = "#b1dba4",
  vibrant_green = "#BEE0A8",
  blue = "#CDDBF9",
  nord_blue = "#BCCAEB",
  yellow = "#E6DFB8",
  sun = "#EEE8BA",
  purple = "#f6bbe7",
  dark_purple = "#E8B6E9",
  teal = "#AEDCB7",
  orange = "#E8CCA7",
  cyan = "#b8dceb",
  statusline_bg = "#262630",
  lightbg = "#2e2e38",
  pmenu_bg = "#ebb9b9",
  folder_bg = "#b8dceb",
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

M.inatick = {
   hl_override = {
      Pmenu = { bg = "white" },
      -- Pmenu = { bg = "#ffffff" }, this works too

      -- if you want to lighten or darken color
      -- this will use the black color from nvchad theme & lighten it by 2x
      -- use a negative number to darken it
      Normal = {
        bg = {"black", 2}
      },

      Keyword = {
        fg = "green",
        bg = {"green", 2}
      },

      Structure = {
        fg = "green",
        bg = {"green", 2}
      },

      Define = {
        fg = "green",
        bg = {"green", 2}
      },

      MyHighlightGroup = { -- custom highlights are also allowed
         fg = "red",
         bg = "darker_black"
      }
   },
}

return M
