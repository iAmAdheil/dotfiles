-- Tab line with no plugin, like the devaslife setup. Each tab is a trapezoid, wider at the bottom.
-- Neovim shows the tab line only when there are 2 or more tab pages (`showtabline = 1`).
-- Each tab shows the file name of its active window, with an icon from mini.icons.
-- Active tab: bold dark text on yellow. Inactive tab: grey text on a dark block. Colors come from the theme.

local LEFT_SEPARATOR = '\u{e0ba}'
local RIGHT_SEPARATOR = '\u{e0b8}'
local PADDING = '   '
local MAX_NAME_LENGTH = 20
local TRUNCATED_NAME_LENGTH = 17

local function define_highlights()
  local theme = require 'custom.themes'
  local set = function(name, val) vim.api.nvim_set_hl(0, name, val) end
  set('CustomTabActive', { fg = theme.tab_active.fg, bg = theme.tab_active.bg, bold = true })
  set('CustomTabInactive', theme.tab_inactive)
  -- The separators take the colour of their tab on a transparent background.
  set('CustomTabSepActive', { fg = theme.tab_active.bg, bg = 'NONE' })
  set('CustomTabSepInactive', { fg = theme.tab_inactive.bg, bg = 'NONE' })
  set('CustomTabFill', { bg = 'NONE' })
end

define_highlights()
vim.api.nvim_create_autocmd('ColorScheme', {
  desc = 'Define the tab line colours again after a colour scheme change',
  group = vim.api.nvim_create_augroup('custom-tabline-highlights', { clear = true }),
  callback = define_highlights,
})

---@param name string
---@return string
local function truncate(name)
  if vim.fn.strchars(name) <= MAX_NAME_LENGTH then return name end
  return vim.fn.strcharpart(name, 0, TRUNCATED_NAME_LENGTH) .. '…'
end

-- The label of one tab: `[+]` if unsaved, an icon, and the file name.
---@param tab integer
---@return string
local function tab_label(tab)
  local buf = vim.fn.tabpagebuflist(tab)[vim.fn.tabpagewinnr(tab)]
  local name = vim.api.nvim_buf_get_name(buf)
  local icon = ''
  if vim.bo[buf].buftype == 'terminal' then
    name = '[Terminal]'
  elseif name == '' then
    name = '[No Name]'
  else
    name = vim.fn.fnamemodify(name, ':t')
    if _G.MiniIcons then icon = (MiniIcons.get('file', name)) .. ' ' end
  end
  local modified = vim.bo[buf].modified and '[+] ' or ''
  -- A `%` in a file name would start a statusline item, so double it.
  return (modified .. icon .. truncate(name)):gsub('%%', '%%%%')
end

-- Called by Neovim each time it draws the tab line.
function _G.CustomTabline()
  local current = vim.fn.tabpagenr()
  local parts = {}
  for tab = 1, vim.fn.tabpagenr '$' do
    local state = tab == current and 'Active' or 'Inactive'
    parts[#parts + 1] = table.concat {
      '%', tab, 'T', -- Click target for this tab
      '%#CustomTabSep', state, '#', LEFT_SEPARATOR,
      '%#CustomTab', state, '#', PADDING, tab_label(tab), PADDING,
      '%#CustomTabSep', state, '#', RIGHT_SEPARATOR,
    }
  end
  return table.concat(parts) .. '%T%#CustomTabFill#'
end

vim.o.tabline = '%!v:lua.CustomTabline()'
