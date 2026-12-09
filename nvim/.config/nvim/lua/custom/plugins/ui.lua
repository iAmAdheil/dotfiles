-- Messages, command line and notifications.
-- Neovim 0.12 ui2 draws messages. tiny-cmdline.nvim moves the `:` command line to a floating box.
-- The snacks.nvim notifier (enabled in dashboard.lua) shows `vim.notify` messages.
-- `cmdheight` and `showcmdloc` are set in init.lua.

vim.pack.add { 'https://github.com/rachartier/tiny-cmdline.nvim' }

-- ui2 is experimental. It starts only when a UI is attached.
require('vim._core.ui2').enable {
  msg = {
    target = 'msg', -- Short messages go to a corner popup
    targets = {
      typed_cmd = 'cmd', -- Output of a command you type stays in the command line
      search_cmd = 'cmd',
      search_count = 'cmd',
      confirm = 'cmd',
      -- Long output goes to a scrollable pager
      list_cmd = 'pager',
      verbose = 'pager',
      shell_cmd = 'pager',
      shell_out = 'pager',
      shell_err = 'pager',
      shell_ret = 'pager',
      lua_error = 'pager',
      rpc_error = 'pager',
      emsg = 'pager',
    },
    msg = { height = 0.3, timeout = 5000 }, -- Popup: at most 30% of the screen, gone after 5 seconds
    pager = { height = 0.5 }, -- Pager: at most half of the screen
  },
}

-- Floating command line, centered left to right and 20% from the top.
require('tiny-cmdline').setup {
  position = { x = '50%', y = '20%' },
  on_reposition = require('tiny-cmdline').adapters.blink, -- Keep the blink.cmp menu under the box
}

require('which-key').add { { '<leader>n', group = '[N]otifications' } }

vim.keymap.set('n', '<leader>nh', function() Snacks.notifier.show_history() end, { desc = 'Notification [H]istory' })
vim.keymap.set('n', '<leader>nd', function() Snacks.notifier.hide() end, { desc = '[D]ismiss notifications' })
vim.keymap.set('n', '<leader>nm', '<cmd>messages<CR>', { desc = 'Show [M]essages (pager)' })
