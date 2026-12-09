-- Floating file name at the top right of every pane (incline.nvim).
-- The active pane uses a bright color. Colors come from the Solarized Osaka theme.
vim.pack.add { 'https://github.com/b0o/incline.nvim' }

local colors = require('solarized-osaka.colors').setup()

require('incline').setup {
  highlight = {
    groups = {
      InclineNormal = { guibg = colors.magenta500, guifg = colors.base04 },
      InclineNormalNC = { guifg = colors.violet500, guibg = colors.base03 },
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
