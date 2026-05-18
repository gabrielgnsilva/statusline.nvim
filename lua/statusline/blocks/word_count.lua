---@type StatuslineBlock
local M = {}

M.display = function()
  local count = vim.fn.wordcount().words
  if count == 0 then
    return ''
  end
  return string.format('%d words', count)
end

M.cond = function()
  return vim.bo.filetype == 'markdown' or vim.bo.filetype == 'asciidoc'
end

return M
