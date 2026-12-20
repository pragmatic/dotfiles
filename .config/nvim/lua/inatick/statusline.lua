-- NvChad's statusline in the colours of vim-airline's powerlineish theme, which
-- .vimrc uses. NvChad still decides what the statusline shows; this changes
-- only its highlight groups.
--
-- Airline colours its sections a, b and c from the left and y and z from the
-- right, with y in b's colours and z in a's. NvChad's sections line up with
-- them: mode is a, file is b, the middle (git, lsp, diagnostics) is c, cwd is y
-- and cursor is z.
local M = {}

-- powerlineish's colours, as { fg, bg }.
local N1 = { "#005f00", "#afd700" }
local N2 = { "#9e9e9e", "#303030" }
local N3 = { "#ffffff", "#121212" }
local I1 = { "#005f5f", "#ffffff" }
local I2 = { "#5fafd7", "#0087af" }
local I3 = { "#87d7ff", "#005f87" }
local V1 = { "#080808", "#ffaf00" }
local RE = { "#ffffff", "#d70000" }
local IA = { "#9e9e9e", "#121212" }
M.colors = { N1 = N1, N2 = N2, N3 = N3, I1 = I1, I2 = I2, I3 = I3, V1 = V1, RE = RE, IA = IA }

-- powerlineish changes all sections in insert mode, but only a and z in visual
-- and replace mode. Other windows are drawn in one colour.
local palettes = {
  normal = { a = N1, b = N2, c = N3 },
  insert = { a = I1, b = I2, c = I3 },
  visual = { a = V1, b = N2, c = N3 },
  replace = { a = RE, b = N2, c = N3 },
  inactive = { a = IA, b = IA, c = IA },
}

-- The palette airline picks for each mode, by the mode's first letter.
-- Select mode is visual, as in airline; other modes are normal.
local mode_palettes = {
  i = "insert",
  R = "replace",
  v = "visual",
  V = "visual",
  ["\22"] = "visual",
  s = "visual",
  S = "visual",
  ["\19"] = "visual",
}

-- NvChad's highlight groups, as the section they belong in. A separator is
-- drawn in the colour of one section on the background of another.
local sections = {
  St_file = "b",
  St_gitIcons = "c",
  St_LspMsg = "c",
  St_Lsp = "c",
  St_cwd_icon = "b",
  St_cwd_text = "b",
  St_pos_icon = "a",
  St_pos_text = "a",
}
local separators = {
  St_file_sep = { "b", "c" },
  St_cwd_sep = { "b", "c" },
  St_pos_sep = { "a", "b" },
}
-- Diagnostics keep NvChad's colours, on section c.
local diagnostics = {
  St_lspError = "red",
  St_lspWarning = "yellow",
  St_lspHints = "purple",
  St_lspInfo = "green",
}

local function group(palette, name)
  return "St_airline_" .. palette .. "_" .. name
end

-- Define a group for each palette and each of NvChad's groups.
function M.highlight()
  local colors = require("base46").get_theme_tb "base_30"
  for palette, s in pairs(palettes) do
    local function set(name, spec)
      vim.api.nvim_set_hl(0, group(palette, name), spec)
    end
    -- Airline shows the mode in bold.
    set("mode", { fg = s.a[1], bg = s.a[2], bold = true })
    set("mode_sep", { fg = s.a[2], bg = s.b[2] })
    for name, section in pairs(sections) do
      set(name, { fg = s[section][1], bg = s[section][2] })
    end
    for name, sep in pairs(separators) do
      set(name, { fg = s[sep[1]][2], bg = s[sep[2]][2] })
    end
    for name, color in pairs(diagnostics) do
      set(name, { fg = colors[color], bg = s.c[2] })
    end
  end
end

local function palette_for_window()
  if vim.api.nvim_get_current_win() ~= vim.g.statusline_winid then
    return "inactive"
  end
  local mode = vim.api.nvim_get_mode().mode
  return mode_palettes[mode:sub(1, 1)] or "normal"
end

-- NvChad's statusline, with its groups swapped for the palette's.
function M.render()
  local palette = palette_for_window()
  local line = require "nvchad.stl.default"()
  -- Airline puts a space either side of a section's text, and nothing between
  -- sections but a separator. NvChad leaves out the space after mode and file,
  -- and draws a short grey band (ST_EmptySpace) between them.
  line = line:gsub("%%#ST_EmptySpace#[^%%]*", "")
  line = line:gsub("([^ ])(%%#St_%a+ModeSep#)", "%1 %2")
  line = line:gsub("([^ ])(%%#St_file_sep#)", "%1 %2")
  return (line:gsub("%%#([%w_]+)#", function(name)
    if name:match "^St_%a+ModeSep$" then
      name = "mode_sep"
    elseif name:match "^St_%a+Mode$" then
      name = "mode"
    end
    if name == "mode" or name == "mode_sep" or sections[name] or separators[name] or diagnostics[name] then
      return "%#" .. group(palette, name) .. "#"
    end
  end))
end

-- Call this after NvChad's ui plugin has set 'statusline'.
function M.setup()
  M.highlight()
  vim.api.nvim_create_autocmd("ColorScheme", {
    group = vim.api.nvim_create_augroup("inatick_statusline", { clear = true }),
    callback = M.highlight,
  })
  vim.o.statusline = "%!v:lua.require('inatick.statusline').render()"
end

return M
