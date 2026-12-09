-- Cursor: one shape per mode (built in), and a smear trail when it moves (smear-cursor.nvim).
-- The terminal sets the cursor colour, so this file only sets shapes and the smear.

-- Block to move, thin bar to type, underline to replace.
-- Waiting for a motion (after `d`, `y`, `c`) the cursor is a half-height block.
vim.o.guicursor = table.concat({
  'n-v-c-sm:block',
  'i-ci-ve:ver25',
  'r-cr:hor20',
  'o:hor50',
  't:block-blinkon500-blinkoff500-TermCursor',
}, ',')

vim.pack.add { 'https://github.com/sphamba/smear-cursor.nvim' }

require('smear_cursor').setup {
  -- The smear hides the real cursor and draws its own, so this is the cursor colour inside nvim.
  -- Ghostty ignores its own `cursor-color` here, so the colour is set in nvim, not in the terminal.
  cursor_color = '#ffbf00',
  -- ui2/tiny-cmdline owns a floating command-line cursor.  Leave that cursor native so
  -- the smear cannot draw a second cursor outside the command-line box.
  smear_to_cmd = false,
}
