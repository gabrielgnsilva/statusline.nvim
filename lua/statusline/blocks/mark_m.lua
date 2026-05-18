---@type StatuslineBlock
local M = {}

M.display = function()
  local m = vim.api.nvim_get_mark('M', {})
  local line, file = m[1], vim.fs.basename(m[4])
  if file == '' then
    return ''
  end
  return string.format('[@] %s:%d', file, line)
end

return M
