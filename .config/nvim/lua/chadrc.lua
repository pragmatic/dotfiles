-- This file needs to have same structure as nvconfig.lua 
-- https://github.com/NvChad/ui/blob/v3.0/lua/nvconfig.lua
-- Please read that file to know all available options :( 

---@type ChadrcConfig
local M = {}

M.base46 = {
	theme = "inatick",

	-- hl_override = {
	-- 	Comment = { italic = true },
	-- 	["@comment"] = { italic = true },
	-- },
}

-- Arrow separators in the statusline, as vim-airline draws them, and the
-- tabline set up at startup rather than from the second buffer, so that
-- <F4> can show or hide it from the start (see inatick/tabline.lua).
M.ui = {
	statusline = { separator_style = "arrow" },
	tabufline = { lazyload = false },
}

-- M.nvdash = { load_on_startup = true }
-- M.ui = {
--       tabufline = {
--          lazyload = false
--      }
-- }

return M
