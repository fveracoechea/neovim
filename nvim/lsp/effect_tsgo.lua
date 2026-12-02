local root_markers = { "tsconfig.json", "jsconfig.json", "package.json", ".git" }

return {
  cmd = function(dispatchers, config)
    return vim.lsp.rpc.start(
      { "bunx", "--bun", "--no-install", "effect-tsgo", "tsc", "--lsp", "--stdio" },
      dispatchers,
      { cwd = config.root_dir }
    )
  end,
  filetypes = {
    "javascript",
    "javascriptreact",
    "typescript",
    "typescriptreact",
  },
  root_markers = root_markers,
  root_dir = function(bufnr, on_dir)
    local root = vim.fs.root(bufnr, root_markers)
    if not root or vim.fn.executable "bunx" ~= 1 then
      return
    end

    local executable = vim.fs.find("node_modules/.bin/effect-tsgo", { path = root, upward = true })[1]
    if executable and vim.fn.executable(executable) == 1 then
      -- Use the installation directory so bunx also works with hoisted dependencies.
      on_dir(vim.fs.dirname(vim.fs.dirname(vim.fs.dirname(executable))))
    end
  end,
}
