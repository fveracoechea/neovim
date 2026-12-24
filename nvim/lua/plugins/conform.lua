local conform = require "conform"
local web_formatters = { "bun_fmt", "oxfmt", stop_after_first = true }
local bun_path, bun_supported

local function bun_cwd(_, ctx)
  local root = vim.fs.root(ctx.filename, { "bunfig.toml", "bun.lock", "bun.lockb" })
  local path = vim.fn.exepath "bun"
  if not root or path == "" then
    return
  end
  if path ~= bun_path then
    local result = vim.system({ path, "--version" }, { text = true }):wait(1000)
    local version = result.code == 0 and vim.version.parse(vim.trim(result.stdout or ""))
    bun_supported = version and vim.version.ge(version, "1.5.0")
    bun_path = path
  end
  return bun_supported and root or nil
end

conform.setup {
  formatters = {
    bun_fmt = {
      command = "bun",
      args = { "fmt", "--no-script", "--stdin-filepath", "$FILENAME" },
      cwd = bun_cwd,
      require_cwd = true,
    },
  },
  formatters_by_ft = {
    javascript = web_formatters,
    typescript = web_formatters,
    javascriptreact = web_formatters,
    typescriptreact = web_formatters,
    css = web_formatters,
    html = web_formatters,
    json = web_formatters,
    jsonc = web_formatters,
    yaml = web_formatters,
    markdown = web_formatters,
    vue = web_formatters,
    svelte = web_formatters,
    graphql = web_formatters,
    less = web_formatters,
    scss = web_formatters,
    toml = web_formatters,
    handlebars = web_formatters,
    lua = { "stylua" },
    nix = vim.fn.executable "nixfmt" == 1 and { "nixfmt" } or nil,
    ["_"] = { "oxfmt" },
  },
  format_on_save = {
    lsp_format = "fallback",
    timeout_ms = 1200,
  },
}
