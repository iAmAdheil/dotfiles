-- Diff viewer (CodeDiff). Gitsigns in init.lua still handles the gutter.
-- CodeDiff shows side-by-side diffs, stages hunks and reviews pull requests without a checkout.
vim.pack.add { 'https://github.com/esmuellert/codediff.nvim' }

require('codediff').setup {}

vim.keymap.set('n', '<leader>gd', '<cmd>CodeDiff<CR>', { desc = 'CodeDiff working tree changes' })
vim.keymap.set('n', '<leader>gm', function()
  vim.ui.input({ prompt = 'Compare with merge base of: ', default = 'main' }, function(base)
    if base and base ~= '' then vim.cmd('CodeDiff ' .. base .. '...') end
  end)
end, { desc = 'CodeDiff branch changes since merge base' })
vim.keymap.set('n', '<leader>gp', function()
  vim.ui.input({ prompt = 'Pull request number: ' }, function(number)
    if number and number ~= '' then vim.cmd('CodeDiff pr ' .. number) end
  end)
end, { desc = 'CodeDiff review pull request' })
