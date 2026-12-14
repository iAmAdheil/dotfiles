-- Floating file name at the top right of every pane (incline.nvim).
-- The active pane uses a bright color. Colors come from the theme.
vim.pack.add { 'https://github.com/b0o/incline.nvim' }

local theme = require 'custom.themes'

require('incline').setup {
  highlight = {
    groups = {
      InclineNormal = { guibg = theme.pane_active.bg, guifg = theme.pane_active.fg },
      InclineNormalNC = { guifg = theme.pane_inactive.fg, guibg = theme.pane_inactive.bg },
    },
  },
  window = { margin = { vertical = 0, horizontal = 1 } },
  hide = { cursorline = true },
  render = function(props)
    local filename = vim.fn.fnamemodify(vim.api.nvim_buf_get_name(props.buf), ':t')
    if vim.bo[props.buf].modified then filename = '[+] ' .. filename end

    local icon, color = require('nvim-web-devicons').get_icon_color(filename)
    return { { icon, guifg = color }, { ' ' }, { filename } }
  end,
}
