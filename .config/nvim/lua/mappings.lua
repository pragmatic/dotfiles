require "nvchad.mappings"

-- add yours here

local map = vim.keymap.set

map("n", ";", ":", { desc = "CMD enter command mode" })
map("i", "jk", "<ESC>")

-- File tree, on the keys NERDTree has in .vimrc
map("n", "<leader>n", "<cmd>NvimTreeFocus<CR>", { desc = "nvimtree focus window" })
map("n", "<leader>t", "<cmd>NvimTreeToggle<CR>", { desc = "nvimtree toggle window" })

-- Tagbar
map("n", "<F8>", "<cmd>TagbarToggle<CR>", { desc = "Toggle Tagbar" })

-- vim-better-whitespace
map("n", "<F6>", "<cmd>StripWhitespace<CR>", { desc = "Strip trailing whitespace" })

-- Move between Neovim windows and tmux panes alike (vim-tmux-navigator), in
-- place of NvChad's window moves on the same keys.
map("n", "<C-h>", "<cmd>TmuxNavigateLeft<CR>", { desc = "switch window or tmux pane left" })
map("n", "<C-j>", "<cmd>TmuxNavigateDown<CR>", { desc = "switch window or tmux pane down" })
map("n", "<C-k>", "<cmd>TmuxNavigateUp<CR>", { desc = "switch window or tmux pane up" })
map("n", "<C-l>", "<cmd>TmuxNavigateRight<CR>", { desc = "switch window or tmux pane right" })
map("n", "<C-\\>", "<cmd>TmuxNavigatePrevious<CR>", { desc = "switch to previous window or tmux pane" })

-- Zoom the current window to fill the tab page, or put the layout back.
vim.api.nvim_create_user_command("ZoomToggle", function()
  if vim.t.zoom_winrestcmd then
    vim.cmd(vim.t.zoom_winrestcmd)
    vim.t.zoom_winrestcmd = nil
  else
    vim.t.zoom_winrestcmd = vim.fn.winrestcmd()
    vim.cmd "resize | vertical resize"
  end
end, { desc = "Zoom the current window, or restore the layout" })
map("n", "<C-a>z", "<cmd>ZoomToggle<CR>", { desc = "Zoom window toggle" })

-- Hide or show line numbers and signs.
map("n", "<F3>", function()
  local show = not vim.o.number
  vim.o.number = show
  vim.o.signcolumn = show and "number" or "no"
end, { desc = "Toggle gutter" })

-- Show or hide the tabline, which starts hidden.
map("n", "<F4>", function()
  require("inatick.tabline").toggle()
end, { desc = "Toggle tabline" })
