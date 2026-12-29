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
        enabled = false,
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
    solid_menu = { bg = palette.base, fg = palette.text, thumb = palette.surface0 },
  }
end

function themes.nord()
  require("nord").setup {
    transparent = true,
    on_highlights = function(highlights, colors)
      highlights.NormalFloat.bg = "NONE"
      highlights.FloatBorder.bg = "NONE"
      -- nord.nvim leaves mini.diff to its fallback, Nord's reversed Diff groups.
      highlights.MiniDiffSignAdd = { fg = colors.aurora.green }
      highlights.MiniDiffSignChange = { fg = colors.aurora.yellow }
      highlights.MiniDiffSignDelete = { fg = colors.aurora.red }
    end,
  }
  vim.cmd.colorscheme "nord"
  local palette = require("nord.colors").palette
  return {
    lualine = "nord",
    bufferline = require("nord.plugins.bufferline").akinsho(),
    solid_menu = { bg = palette.polar_night.origin, fg = palette.snow_storm.origin, thumb = palette.polar_night.bright },
  }
end

local function active_theme()
  local state = vim.env.XDG_STATE_HOME or vim.fs.joinpath(vim.env.HOME, ".local/state")
  local folder = vim.uv.fs_realpath(vim.fs.joinpath(state, "theme"))
  local name = folder and vim.fs.basename(folder)
  return themes[name] and name or "catppuccin"
end

local theme = themes[active_theme()]()

vim.api.nvim_set_hl(0, "Pmenu", { bg = theme.solid_menu.bg, fg = theme.solid_menu.fg })
vim.api.nvim_set_hl(0, "PmenuSbar", { bg = theme.solid_menu.bg })
vim.api.nvim_set_hl(0, "PmenuThumb", { bg = theme.solid_menu.thumb })

return theme
