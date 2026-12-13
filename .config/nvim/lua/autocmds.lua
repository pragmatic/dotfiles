require "nvchad.autocmds"

-- Jump to the last position when reopening a file
vim.api.nvim_create_autocmd("BufReadPost", {
  callback = function()
    local last_pos = vim.api.nvim_buf_get_mark(0, "'")
    if last_pos and last_pos[1] > 0 then
      vim.api.nvim_win_set_cursor(0, last_pos)
    end
  end,
})

-- Started with a directory: cd to it and open it in nvim-tree, as .vimrc does with NERDTree.
vim.api.nvim_create_autocmd("VimEnter", {
  callback = function()
    local dir = vim.fn.argv(0)
    if vim.fn.argc() == 1 and vim.fn.isdirectory(dir) == 1 then
      vim.cmd.cd(dir)
      -- The tree beside an empty buffer, with the cursor in the buffer.
      vim.cmd.enew()
      require("nvim-tree.api").tree.open()
      vim.cmd.wincmd "p"
    end
  end,
})

-- Copy yanked text to the system clipboard with OSC 52, as Osc52Yank does in .vimrc.
-- Neovim's own OSC 52 copy sends it through the terminal UI.
local osc52_copy = require("vim.ui.clipboard.osc52").copy "+"

vim.api.nvim_create_autocmd("TextYankPost", {
  group = vim.api.nvim_create_augroup("osc52_yank", { clear = true }),
  callback = function()
    if vim.v.event.operator == "y" then
      local lines = vim.v.event.regcontents
      -- Whole lines end in a newline, as they do in Vim's @0.
      if vim.v.event.regtype == "V" then
        lines = vim.list_extend(vim.deepcopy(lines), { "" })
      end
      osc52_copy(lines)
    end
  end,
})
