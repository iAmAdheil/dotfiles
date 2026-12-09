-- Sticky scroll: pins the current function, method, or block header at the top of the window.
-- It is off at start, so the top of the window stays clean. Press <leader>tc to turn it on.
-- https://github.com/nvim-treesitter/nvim-treesitter-context
vim.pack.add { 'https://github.com/nvim-treesitter/nvim-treesitter-context' }

require('treesitter-context').setup {
  enable = false,
  max_lines = 3, -- Show at most 3 lines of context
  trim_scope = 'outer', -- Drop the outermost lines first when over max_lines
  mode = 'cursor', -- Use the scope around the cursor
  separator = nil,
}

-- Jump to the start of the current context (the function header).
vim.keymap.set('n', '[x', function() require('treesitter-context').go_to_context(vim.v.count1) end, { desc = 'Jump to context start', silent = true })
vim.keymap.set('n', '<leader>tc', '<cmd>TSContext toggle<CR>', { desc = '[T]oggle [C]ontext (sticky function header)' })
