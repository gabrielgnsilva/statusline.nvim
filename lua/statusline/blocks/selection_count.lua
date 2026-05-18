---@type StatuslineBlock
local M = {}

M.display = function()
  local starts = vim.fn.line('v')
  local ends = vim.fn.line('.')
  local lines = starts <= ends and ends - starts + 1 or starts - ends + 1
  return string.format('%dL %dC', lines, vim.fn.wordcount().visual_chars)
end

M.cond = function()
  local mode = vim.api.nvim_get_mode().mode
  return mode == 'v' or mode == 'V' or mode == '\22'
end

return M
