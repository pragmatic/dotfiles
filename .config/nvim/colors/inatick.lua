-- inatick, as terminal Vim shows it in iTerm2. See lua/inatick/init.lua.
vim.cmd.highlight "clear"
vim.o.background = "dark"
vim.g.colors_name = "inatick"
require("inatick").load()
