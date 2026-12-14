-- Monokai Pro Spectrum, close to the theme of Gabe Sampson (YouTube). Gabe uses a darker background.
-- Keep the editor transparent so the terminal's background image and opacity show through.
vim.pack.add { 'https://github.com/loctvl842/monokai-pro.nvim' }

require('monokai-pro').setup {
  filter = 'spectrum',
  transparent_background = true,
  styles = {
    comment = { italic = true },
    keyword = { italic = false },
    type = { italic = false },
    storageclass = { italic = false },
    structure = { italic = false },
    parameter = { italic = false },
    annotation = { italic = false },
    tag_attribute = { italic = false },
  },
}
vim.cmd.colorscheme 'monokai-pro-spectrum'

local c = require('monokai-pro').get_palette 'spectrum'

-- The theme comments and line numbers are too dark on the black terminal background.
vim.api.nvim_set_hl(0, 'Comment', { fg = '#807d84', italic = true })
vim.api.nvim_set_hl(0, 'LineNr', { fg = '#767379' })

-- Floating windows remain solid so their text stays easy to read.
vim.api.nvim_set_hl(0, 'NormalFloat', { fg = c.text, bg = c.dark1 })
vim.api.nvim_set_hl(0, 'FloatBorder', { fg = c.dimmed3, bg = c.dark1 })

return {
  tab_active = { fg = c.dark2, bg = c.accent3 },
  tab_inactive = { fg = c.dimmed1, bg = c.dimmed5 },
  pane_active = { fg = c.dark2, bg = c.accent6 },
  pane_inactive = { fg = c.accent6, bg = c.dark1 },
  project = c.accent1,
  path = c.dimmed2,
  green = c.accent4,
  red = c.accent1,
}
