-- Small coding plugins from the devaslife Neovim setup.
vim.pack.add {
  'https://github.com/smjonas/inc-rename.nvim',
  'https://github.com/monaqa/dial.nvim',
  'https://github.com/windwp/nvim-ts-autotag',
}

-- Incremental rename. Shows the new name live in every place it appears.
require('inc_rename').setup {}
vim.keymap.set('n', '<leader>cr', function() return ':IncRename ' .. vim.fn.expand '<cword>' end, { expr = true, desc = '[C]ode [R]ename (incremental)' })
require('which-key').add { { '<leader>c', group = '[C]ode' } }

-- Go forward and backward with square brackets (mini.bracketed).
-- The suffix '' turns a target off. `file`, `window`, `quickfix` and `yank` follow the original setup.
-- `comment` and `conflict` are off here because `]c` and `[x` are already in use.
require('mini.bracketed').setup {
  file = { suffix = '' },
  window = { suffix = '' },
  quickfix = { suffix = '' },
  yank = { suffix = '' },
  comment = { suffix = '' },
  conflict = { suffix = '' },
  treesitter = { suffix = 'n' },
}

-- Better increment and decrement (dial.nvim)
local augend = require 'dial.augend'
require('dial.config').augends:register_group {
  default = {
    augend.integer.alias.decimal,
    augend.integer.alias.hex,
    augend.date.alias['%Y/%m/%d'],
    augend.constant.alias.bool,
    augend.semver.alias.semver,
    augend.constant.new { elements = { 'let', 'const' } },
  },
}
-- `+` and `-` replace the original `<C-a>` and `<C-x>`. The tmux prefix is `C-a`, so tmux takes that key.
vim.keymap.set('n', '+', function() return require('dial.map').inc_normal() end, { expr = true, desc = 'Increment' })
vim.keymap.set('n', '-', function() return require('dial.map').dec_normal() end, { expr = true, desc = 'Decrement' })

-- Close and rename HTML and JSX tags in pairs
require('nvim-ts-autotag').setup()
