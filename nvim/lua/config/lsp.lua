-- enable mdx
vim.filetype.add {
  extension = {
    mdx = "markdown",
  },
}

vim.diagnostic.config {
  underline = true,
  severity_sort = true,
  virtual_text = false,
  virtual_lines = { current_line = true },
  update_in_insert = false,
  signs = {
    text = {
      [vim.diagnostic.severity.ERROR] = "󰅙 ",
      [vim.diagnostic.severity.WARN] = " ",
      [vim.diagnostic.severity.INFO] = " ",
      [vim.diagnostic.severity.HINT] = "󰠠 ",
    },
    numhl = {
      [vim.diagnostic.severity.ERROR] = "ErrorMsg",
      [vim.diagnostic.severity.WARN] = "WarningMsg",
    },
  },
  float = {
    border = "rounded",
    source = true,
  },
}

-- Disable document_color globally: nvim 0.12.3 has a bug in document_color.lua:225
-- where assert(get_client_by_id(id)) fires on LSP reload before on_detach cleans up stale client_state
vim.lsp.document_color.enable(false)

-- Defer to Effect TSGo when the project has it installed.
local tsc_root_dir = vim.lsp.config.tsc.root_dir
vim.lsp.config("tsc", {
  root_dir = function(bufnr, on_dir)
    local effect_root
    vim.lsp.config.effect_tsgo.root_dir(bufnr, function(root)
      effect_root = root
    end)
    if not effect_root then
      tsc_root_dir(bufnr, on_dir)
    end
  end,
})

-- Enable the servers configured in `lsp/` or provided by nvim-lspconfig.
vim.lsp.enable {
  "cssls",
  "effect_tsgo",
  "eslint",
  "graphql",
  "html",
  "jsonls",
  "lua_ls",
  "oxfmt",
  "oxlint",
  "relay_lsp",
  "stylelint_lsp",
  "tailwindcss",
  "tsc",
}

if vim.fn.executable "nixd" == 1 then
  vim.lsp.enable "nixd"
end
