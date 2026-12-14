-- Cursor: one shape per mode, and a red color. The trail behind a moving cursor comes from a
-- Ghostty shader (ghostty/common/.config/ghostty/shaders/cursor_trail.glsl), not from Neovim.

-- Block to move, thin bar to type, underline to replace.
-- Waiting for a motion (after `d`, `y`, `c`) the cursor is a half-height block.
local CURSOR_RED = '#ff3a36'

-- `a:Cursor` makes Neovim send the `Cursor` colour to the terminal, so the resting cursor is red too.
vim.api.nvim_set_hl(0, 'Cursor', { fg = '#000000', bg = CURSOR_RED })

vim.o.guicursor = table.concat({
  'a:Cursor/lCursor',
  'n-v-c-sm:block',
  'i-ci-ve:ver25',
  'r-cr:hor20',
  'o:hor50',
  't:block-blinkon500-blinkoff500-TermCursor',
}, ',')
