require("nvchad.configs.lspconfig").defaults()

-- Start each server only when it is installed, so a missing one gives no error.
local servers = { "html", "cssls", "gopls", "terraformls" }
vim.lsp.enable(vim.tbl_filter(function(name)
  local cmd = vim.lsp.config[name] and vim.lsp.config[name].cmd
  return type(cmd) ~= "table" or vim.fn.executable(cmd[1]) == 1
end, servers))

-- read :h vim.lsp.config for changing options of lsp servers
