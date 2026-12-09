-- Status line (lualine.nvim), like the devaslife setup: one global bar with slanted separators.
-- Left: mode name, git branch, project root name, file type icon, and the path of the file.
-- Right: pending keys, macro recording, diagnostics, git diff counts, progress, and line:column.
-- The file name also shows per pane in incline.lua.
vim.pack.add { 'https://github.com/nvim-lualine/lualine.nvim' }

local c = require('solarized-osaka.colors').setup { transform = true }

-- Line counts like `git diff --stat` (a changed line counts as one added and one removed).
-- nil outside a git repo.
local function diff_stat()
  local d = vim.b.gitsigns_status_dict
  if not d then return nil end
  local changed = d.changed or 0
  return { added = (d.added or 0) + changed, removed = (d.removed or 0) + changed }
end

-- The project root is the nearest folder above the file that holds one of these.
local root_markers = { '.git', 'lua', 'package.json', 'Makefile', 'Cargo.toml', 'go.mod', 'pyproject.toml' }

---@return string root The project root of the current file, or the cwd when no marker is found
local function project_root()
  local name = vim.api.nvim_buf_get_name(0)
  return (name ~= '' and vim.fs.root(0, root_markers)) or vim.uv.cwd()
end

-- The path of the current file below the project root, without the file name.
-- A long path keeps the first folder and the last one: `lua/…/utils/`.
---@return string
local function path_dir()
  local name = vim.api.nvim_buf_get_name(0)
  if name == '' or vim.bo.buftype ~= '' then return '' end
  local rel = vim.fs.relpath(project_root(), name) or vim.fn.fnamemodify(name, ':~')
  local parts = vim.split(rel, '/', { plain = true })
  table.remove(parts) -- The file name has its own part
  if #parts == 0 then return '' end
  if #parts > 2 then parts = { parts[1], '…', parts[#parts] } end
  return table.concat(parts, '/') .. '/'
end

require('lualine').setup {
  options = {
    theme = 'auto',
    component_separators = '',
    section_separators = { left = '\u{e0b8}', right = '\u{e0ba}' },
    globalstatus = vim.o.laststatus == 3,
    disabled_filetypes = { statusline = { 'dashboard', 'snacks_dashboard' } },
  },
  sections = {
    lualine_a = { 'mode' },
    lualine_b = {
      { 'branch', icon = '\u{e0a0}' },
    },
    lualine_c = {
      -- Project root name, only when it differs from the cwd
      {
        function() return vim.fs.basename(project_root()) end,
        cond = function() return project_root() ~= vim.uv.cwd() end,
        color = { fg = c.magenta, gui = 'bold' },
      },
      { 'filetype', icon_only = true, colored = false, padding = { left = 1, right = 0 } },
      { path_dir, color = { fg = c.base00 }, padding = { left = 1, right = 0 } },
      { 'filename', path = 0, color = { gui = 'bold' }, padding = { left = 0, right = 1 }, symbols = { modified = '[+]', readonly = '[RO]', unnamed = '[No Name]' } },
    },
    lualine_x = {
      -- Pending keys such as `d3`. `cmdheight` is 0, so Neovim draws them here (`showcmdloc = 'statusline'`).
      {
        function() return '%S' end,
        color = { fg = c.green },
      },
      -- Macro recording. The command line is hidden, so this is the only sign that a macro records.
      {
        function() return 'recording @' .. vim.fn.reg_recording() end,
        cond = function() return vim.fn.reg_recording() ~= '' end,
        color = { fg = c.red, gui = 'bold' },
      },
      { 'diagnostics', symbols = { error = '\u{f057} ', warn = '\u{f071} ', info = '\u{f05a} ', hint = '\u{f0eb} ' } },
      {
        function() return '+' .. diff_stat().added end,
        cond = function() return (diff_stat() or { added = 0 }).added > 0 end,
        color = { fg = c.green },
        padding = { left = 1, right = 0 },
      },
      {
        function() return '-' .. diff_stat().removed end,
        cond = function() return (diff_stat() or { removed = 0 }).removed > 0 end,
        color = { fg = c.red },
      },
    },
    lualine_y = { 'progress' },
    lualine_z = { { 'location', fmt = vim.trim } }, -- `fmt` drops its built-in padding
  },
  extensions = { 'neo-tree' },
}

-- Redraw the bar when a macro starts or stops, so the indicator shows at once.
vim.api.nvim_create_autocmd({ 'RecordingEnter', 'RecordingLeave' }, {
  desc = 'Refresh lualine for the macro indicator',
  group = vim.api.nvim_create_augroup('lualine-macro-refresh', { clear = true }),
  callback = function() vim.schedule(function() require('lualine').refresh() end) end,
})
