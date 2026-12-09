-- Jump from function to function using treesitter.
-- https://github.com/nvim-treesitter/nvim-treesitter-textobjects (main branch)
vim.pack.add { { src = 'https://github.com/nvim-treesitter/nvim-treesitter-textobjects', version = 'main' } }

require('nvim-treesitter-textobjects').setup {
  move = { set_jumps = true }, -- Each jump goes in the jumplist, so <C-o> returns
}

local move = require 'nvim-treesitter-textobjects.move'
local modes = { 'n', 'x', 'o' }

vim.keymap.set(modes, ']f', function() move.goto_next_start('@function.outer', 'textobjects') end, { desc = 'Next function start' })
vim.keymap.set(modes, '[f', function() move.goto_previous_start('@function.outer', 'textobjects') end, { desc = 'Previous function start' })
vim.keymap.set(modes, ']F', function() move.goto_next_end('@function.outer', 'textobjects') end, { desc = 'Next function end' })
vim.keymap.set(modes, '[F', function() move.goto_previous_end('@function.outer', 'textobjects') end, { desc = 'Previous function end' })
