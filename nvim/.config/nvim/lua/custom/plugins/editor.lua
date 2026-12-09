-- Small editor plugins from the devaslife Neovim setup.
vim.pack.add {
  'https://github.com/brenoprata10/nvim-highlight-colors',
  'https://github.com/dinhhuy258/git.nvim',
  'https://github.com/kazhala/close-buffers.nvim',
  'https://github.com/folke/zen-mode.nvim',
}

-- Show a color behind color codes such as #ff8800 and rgb(255, 136, 0)
require('nvim-highlight-colors').setup {
  render = 'background',
  enable_hex = true,
  enable_short_hex = true,
  enable_rgb = true,
  enable_hsl = true,
  enable_hsl_without_function = true,
  enable_ansi = true,
  enable_var_usage = true,
  enable_tailwind = true,
}

-- Git blame window and "open in the browser"
-- The default keys are off. They add pull request, diff and revert keys on <leader>g.
require('git').setup {
  default_mappings = false,
  keymaps = {
    blame = '<Leader>gb',
    browse = '<Leader>go',
  },
}
require('which-key').add { { '<leader>g', group = '[G]it' } }

-- Close hidden or empty buffers. The original uses <leader>th and <leader>tu,
-- but <leader>th already toggles inlay hints here.
vim.keymap.set('n', '<leader>bh', function() require('close_buffers').delete { type = 'hidden' } end, { desc = 'Close [H]idden buffers' })
vim.keymap.set('n', '<leader>bu', function() require('close_buffers').delete { type = 'nameless' } end, { desc = 'Close nameless buffers' })
require('which-key').add { { '<leader>b', group = '[B]uffer' } }

-- Focus mode. Hides the tmux status bar and git signs while it is on.
require('zen-mode').setup {
  plugins = {
    gitsigns = true,
    tmux = true,
    kitty = { enabled = false, font = '+2' },
  },
}
vim.keymap.set('n', '<leader>z', '<cmd>ZenMode<CR>', { desc = '[Z]en mode' })

-- Resize and window animations. Scroll animation is off.
-- Cursor animation is off because smear-cursor.nvim (cursor.lua) already animates the cursor.
require('mini.animate').setup { cursor = { enable = false }, scroll = { enable = false } }
