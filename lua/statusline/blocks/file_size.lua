---@type StatuslineBlock
local M = {}

M.display = function()
  local config = require('statusline').config
  local icon = config.file.symbols.size
  local size = vim.fn.getfsize(vim.fn.expand('%'))
  local size_str

  if size < 1024 then
    size_str = string.format('%d B', size)
  elseif size < 1024 * 1024 then
    size_str = string.format('%.1f KB', size / 1024)
  elseif size < 1024 * 1024 * 1024 then
    size_str = string.format('%.1f MB', size / (1024 * 1024))
  else
    size_str = string.format('%.1f GB', size / (1024 * 1024 * 1024))
  end

  if icon == nil or icon == '' then
    return size_str
  end

  return string.format('%s %s', icon, size_str)
end

M.cond = function()
  return vim.fn.getfsize(vim.fn.expand('%')) >= 0
end

return M
