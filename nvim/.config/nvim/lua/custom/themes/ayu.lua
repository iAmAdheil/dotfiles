-- Ayu Dark, the dark theme set in Zed.
-- Keep the editor transparent so the terminal's background image and opacity show through.
vim.pack.add { 'https://github.com/Shatur/neovim-ayu' }

require('ayu').setup { mirage = false }
vim.cmd.colorscheme 'ayu-dark'
require 'custom.themes.transparent'()

local c = require 'ayu.colors'
c.generate(false)

-- Floating windows remain solid so their text stays easy to read.
vim.api.nvim_set_hl(0, 'NormalFloat', { fg = c.fg, bg = c.panel_bg })
vim.api.nvim_set_hl(0, 'FloatBorder', { fg = c.comment, bg = c.panel_bg })
-- The theme comments and line numbers are too dark on the black terminal background.
vim.api.nvim_set_hl(0, 'Comment', { fg = '#7a828e' })
vim.api.nvim_set_hl(0, 'LineNr', { fg = '#6c7380' })
-- Dim the tab arrows, trailing dots and nbsp marks from 'listchars'. They are hints, not text.
vim.api.nvim_set_hl(0, 'Whitespace', { fg = '#3d424d' })

return {
  tab_active = { fg = c.bg, bg = c.accent },
  tab_inactive = { fg = c.fg, bg = c.selection_inactive },
  pane_active = { fg = c.bg, bg = c.entity },
  pane_inactive = { fg = c.entity, bg = c.panel_bg },
  project = c.keyword,
  path = c.comment,
  green = c.vcs_added,
  red = c.vcs_removed,
}
