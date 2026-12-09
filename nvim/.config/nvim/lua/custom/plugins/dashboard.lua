-- Start screen with a custom logo, the notifier and indent guides (snacks.nvim).
-- Make your own logo at https://patorjk.com/software/taag (font: ANSI Shadow).
vim.pack.add { 'https://github.com/folke/snacks.nvim' }

local header = [[
███╗   ██╗███████╗ ██████╗ ██╗   ██╗██╗███╗   ███╗
████╗  ██║██╔════╝██╔═══██╗██║   ██║██║████╗ ████║
██╔██╗ ██║█████╗  ██║   ██║██║   ██║██║██╔████╔██║
██║╚██╗██║██╔══╝  ██║   ██║╚██╗ ██╔╝██║██║╚██╔╝██║
██║ ╚████║███████╗╚██████╔╝ ╚████╔╝ ██║██║ ╚═╝ ██║
╚═╝  ╚═══╝╚══════╝ ╚═════╝   ╚═══╝  ╚═╝╚═╝     ╚═╝
]]

require('snacks').setup {
  -- Notifier: shows `vim.notify` messages in the corner for 5 seconds.
  notifier = { enabled = true, timeout = 5000 },
  -- Indent guides: a faint line at each indent level. No scope line and no animation.
  indent = { enabled = true, animate = { enabled = false }, scope = { enabled = false }, chunk = { enabled = false } },
  dashboard = {
    enabled = true,
    preset = {
      header = string.rep('\n', 4) .. header,
      keys = {
        { key = 'f', desc = 'Find File', action = ':Telescope find_files' },
        { key = 'n', desc = 'New File', action = ':ene | startinsert' },
        { key = 'g', desc = 'Find Text', action = ':Telescope live_grep' },
        { key = 'r', desc = 'Recent Files', action = ':Telescope oldfiles' },
        { key = 'c', desc = 'Config', action = function() require('telescope.builtin').find_files { cwd = vim.fn.stdpath 'config' } end },
        { key = 'q', desc = 'Quit', action = ':qa' },
      },
    },
    sections = {
      { section = 'header' },
      { section = 'keys', gap = 1, padding = 1 },
    },
  },
}
