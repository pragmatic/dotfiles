-- NvChad's tabline in the colours vim-airline's tabline has with the
-- powerlineish theme. .vimrc doesn't turn airline's tabline on, so these are
-- the colours airline gives it from the theme: the current buffer in normal
-- mode's section a, the other buffers in an inactive window's section c, and a
-- modified buffer in insert mode's section a. NvChad still decides what the
-- tabline shows; this changes only its colours.
local M = {}

local c = require("inatick.statusline").colors

local function spec(colors, extra)
  return vim.tbl_extend("force", { fg = colors[1], bg = colors[2] }, extra or {})
end

-- NvChad's groups, and two more for modified buffers, in airline's colours.
-- Airline colours a modified buffer's whole label, where NvChad colours only
-- the dot that replaces its close button.
local groups = {
  TabLine = c.N3, -- tabfill
  TbFill = c.N3, -- tabfill
  TbBufOn = c.N1, -- tabsel
  TbBufOnClose = c.N1,
  TbBufOnModified = c.I1, -- tabmod
  TbBufOff = c.IA, -- tab
  TbBufOffClose = c.IA,
  TbBufOffModified = c.N3, -- tabmod_unsel
  TbAirlineMod = c.I1,
  TbAirlineModOff = c.N3,
  TbTabOn = c.N1, -- tabsel
  TbTabOff = c.IA, -- tab
  TbTabNewBtn = c.V1, -- tabtype
  TBTabTitle = c.V1,
  TbTabCloseBtn = c.V1,
  TbThemeToggleBtn = c.N2, -- tablabel
  TbCloseAllBufsBtn = c.N2,
}

function M.highlight()
  for name, colors in pairs(groups) do
    vim.api.nvim_set_hl(0, name, spec(colors))
  end
end

-- Recolour a buffer's label. Its groups end in BufOn for the current buffer
-- and BufOff for the others. Airline's tabline has no file icons, so an icon
-- takes the colour of the label's text, which also keeps it readable on the
-- bright background of the current buffer.
local function recolour(label, modified)
  return (label:gsub("%%#([%w_]-)BufO([nf]+)(%w*)#", function(prefix, on_off, suffix)
    if modified then
      return "%#" .. (on_off == "n" and "TbAirlineMod" or "TbAirlineModOff") .. "#"
    end
    if prefix ~= "Tb" then
      return "%#TbBufO" .. on_off .. "#"
    end
    return "%#TbBufO" .. on_off .. suffix .. "#"
  end))
end

-- Each buffer's label starts with its group and a click on its number.
local label_start = "%%#TbBufO[nf]+#%%(%d+)@TbGoToBuf@"

-- NvChad's tabline, with each buffer's label recoloured.
function M.render()
  local line = require "nvchad.tabufline.modules"()
  local parts = {}
  local pos = 1
  local start, _, nr = line:find(label_start, pos)
  parts[#parts + 1] = line:sub(pos, (start or #line + 1) - 1)
  while start do
    local next_start, _, next_nr = line:find(label_start, start + 1)
    local label = line:sub(start, (next_start or #line + 1) - 1)
    local buf = tonumber(nr)
    parts[#parts + 1] = recolour(label, vim.api.nvim_buf_is_valid(buf) and vim.bo[buf].modified)
    start, nr = next_start, next_nr
  end
  return M.add_separators(table.concat(parts))
end

-- Airline's powerline separators: a full arrow where the background changes,
-- and a thin one between two buffers, or two buttons, on the same background.
-- They point right left of the fill and left after it.
local sep = { right = "\u{e0b0}", right_thin = "\u{e0b1}", left = "\u{e0b2}", left_thin = "\u{e0b3}" }

local function colours(name)
  local hl = vim.api.nvim_get_hl(0, { name = name, link = false })
  return hl.fg, hl.bg
end

-- A group drawing a separator in one colour on the background of another.
local function sep_group(fg, bg)
  local function hex(colour)
    return colour and string.format("%06x", colour) or "none"
  end
  local name = "TbAirlineSep_" .. hex(fg) .. "_" .. hex(bg)
  vim.api.nvim_set_hl(0, name, { fg = fg, bg = bg })
  return "%#" .. name .. "#"
end

-- Put a separator before each group in the tabline that follows another.
function M.add_separators(line)
  local out = {}
  local pos = 1
  local prev -- the group before, with its colours
  local right = false -- past the fill
  for start, name, finish in line:gmatch "()%%#([%w_]+)#()" do
    local fg, bg = colours(name)
    -- A separator goes before a click on what follows it, not inside it.
    local before = line:sub(pos, start - 1)
    local click = before:match "%%%d*@[%w_]+@$" or ""
    out[#out + 1] = before:sub(1, #before - #click)
    -- A buffer's label starts with a click to go to it.
    local new_label = line:sub(finish):match "^%%%d+@TbGoToBuf@" ~= nil
    if prev and name ~= "TbFill" then
      if prev.bg ~= bg then
        out[#out + 1] = right and sep_group(bg, prev.bg) .. sep.left or sep_group(prev.bg, bg) .. sep.right
      elseif new_label or (right and prev.name ~= name) then
        out[#out + 1] = "%#" .. prev.name .. "#" .. (right and sep.left_thin or sep.right_thin)
      end
    elseif prev and prev.bg ~= bg then
      out[#out + 1] = sep_group(prev.bg, bg) .. sep.right
    end
    out[#out + 1] = click .. "%#" .. name .. "#"
    prev = { name = name, bg = bg }
    right = right or name == "TbFill"
    pos = finish
  end
  out[#out + 1] = line:sub(pos)
  return table.concat(out)
end

-- Whether the tabline is shown. It starts hidden; M.toggle() shows it.
M.shown = false

local function show()
  vim.o.showtabline = M.shown and 2 or 0
end

-- Show the tabline, or hide it again.
function M.toggle()
  M.shown = not M.shown
  show()
end

-- NvChad sets 'tabline' and 'showtabline' and loads its colours, at startup
-- or, when lazy loaded, once there are two buffers or two tabs. Its autocmd
-- runs before this one, so take over just after it.
function M.setup()
  local nvchad = "%!v:lua.require('nvchad.tabufline.modules')()"
  local group = vim.api.nvim_create_augroup("inatick_tabline", { clear = true })

  local function take_over()
    if vim.o.tabline ~= nvchad then
      return false
    end
    M.highlight()
    vim.o.tabline = "%!v:lua.require('inatick.tabline').render()"
    show()
    return true
  end

  if not take_over() then
    vim.api.nvim_create_autocmd({ "BufNew", "BufNewFile", "BufRead", "TabEnter", "TermOpen" }, {
      group = group,
      callback = take_over,
    })
  end
  vim.api.nvim_create_autocmd("ColorScheme", { group = group, callback = M.highlight })
  vim.api.nvim_create_autocmd("User", { group = group, pattern = "NvThemeReload", callback = M.highlight })
end

return M
