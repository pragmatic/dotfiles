require "nvchad.options"

-- Searching
vim.opt.hlsearch = true
vim.opt.incsearch = true
vim.opt.ignorecase = true
vim.opt.smartcase = true

-- Numbers
vim.opt.number = true
vim.opt.signcolumn = "number"
vim.opt.scrolloff = 5

-- Wildmenu
vim.opt.wildmenu = true
vim.opt.wildoptions = "pum"

-- Spacing
vim.opt.tabstop = 4
vim.opt.shiftwidth = 4
vim.opt.smarttab = true
vim.opt.expandtab = true
vim.opt.backspace = { "indent", "eol", "start" }
vim.opt.wrap = true
vim.opt.list = true
vim.opt.listchars = { tab = "  ", precedes = "<", extends = ">", trail = " " }

-- UI
vim.opt.fillchars = { vert = "│" }
vim.opt.laststatus = 2
vim.opt.diffopt:append("vertical")

-- Ansible
vim.api.nvim_create_autocmd({ "BufRead", "BufNewFile" }, {
  pattern = { "*/plays_*/*.yml", "*/ansible/roles*/*.yml" },
  command = "set filetype=yaml.ansible",
})
vim.api.nvim_create_autocmd({ "BufRead", "BufNewFile" }, {
  pattern = "*/plays_*/hosts",
  command = "set filetype=ansible_hosts",
})

-- GUI Settings
if vim.fn.has("gui_running") == 1 then
  if vim.fn.has("macunix") == 1 then
    vim.opt.guifont = "IosevkaTerm Nerd Font:h14"
  else
    vim.opt.guifont = "JetBrains Mono:h12"
  end
  vim.opt.columns = 160
  vim.opt.lines = 64
  vim.opt.guicursor = "a:block-Cursor-blinkwait500-blinkoff500-blinkon500"
  vim.opt.guioptions:remove({ "T", "r" })
end
