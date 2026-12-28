local themes = {}

function themes.catppuccin()
  require("catppuccin").setup {
    flavour = "mocha",
    transparent_background = true,
    float = {
      transparent = true,
      solid = false,
    },
    integrations = {
      telescope = { enabled = false },
      which_key = false,
      lsp_trouble = false,
      nvim_surround = false,
      notify = false,
      noice = false,
      indent_blankline = {
        enabled = false, -- Disabled since we use snacks.indent
      },
      mini = {
        enabled = true,
        indentscope_color = "lavender",
      },
      snacks = {
        enabled = true,
        indentscope_color = "lavender",
      },
    },
  }
  vim.cmd.colorscheme "catppuccin-nvim"
  local palette = require("catppuccin.palettes").get_palette()
  return {
    lualine = "catppuccin-nvim",
    bufferline = require("catppuccin.special.bufferline").get_theme(),
    menu = { bg = palette.base, fg = palette.text, thumb = palette.surface0 },
  }
end

function themes.nord()
  require("nord").setup {
    transparent = true,
    on_highlights = function(highlights)
      highlights.NormalFloat.bg = "NONE"
      highlights.FloatBorder.bg = "NONE"
    end,
  }
  vim.cmd.colorscheme "nord"
  local palette = require("nord.colors").palette
  return {
    lualine = "nord",
    bufferline = require("nord.plugins.bufferline").akinsho(),
    menu = { bg = palette.polar_night.origin, fg = palette.snow_storm.origin, thumb = palette.polar_night.bright },
  }
end

--- The dotfiles link $XDG_STATE_HOME/theme to a folder named after the theme.
local function active_theme()
  local state = vim.env.XDG_STATE_HOME or vim.fs.joinpath(vim.env.HOME, ".local/state")
  local folder = vim.uv.fs_realpath(vim.fs.joinpath(state, "theme"))
  local name = folder and vim.fs.basename(folder)
  return themes[name] and name or "catppuccin"
end

local name = active_theme()
local theme = themes[name]()
theme.name = name

--- Completion popup menu: a solid background, so it does not inherit the transparent one.
vim.api.nvim_set_hl(0, "Pmenu", { bg = theme.menu.bg, fg = theme.menu.fg })
vim.api.nvim_set_hl(0, "PmenuSbar", { bg = theme.menu.bg })
vim.api.nvim_set_hl(0, "PmenuThumb", { bg = theme.menu.thumb })

return theme
