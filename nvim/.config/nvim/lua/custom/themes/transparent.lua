-- For themes with no transparency or italics option: remove the editor background from all
-- highlight groups, so the terminal background shows through, and remove italics.
return function()
  local editor_bg = vim.api.nvim_get_hl(0, { name = 'Normal' }).bg
  for name, hl in pairs(vim.api.nvim_get_hl(0, {})) do
    if not hl.link and (hl.italic or (editor_bg and hl.bg == editor_bg)) then
      if hl.bg == editor_bg then hl.bg = nil end
      hl.italic, hl.cterm = nil, nil
      vim.api.nvim_set_hl(0, name, hl)
    end
  end
end
