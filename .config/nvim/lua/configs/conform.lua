local options = {
  formatters_by_ft = {
    lua = { "stylua" },
    go = { "goimports", "gofmt", stop_after_first = true },
    -- css = { "prettier" },
    -- html = { "prettier" },
  },

  -- Format Go on save, as vim-go does in Vim. vim-terraform formats Terraform.
  format_on_save = function(bufnr)
    if vim.bo[bufnr].filetype == "go" then
      return { timeout_ms = 500, lsp_format = "fallback" }
    end
  end,
}

return options
