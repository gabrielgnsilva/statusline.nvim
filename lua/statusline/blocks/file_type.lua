---@type StatuslineBlock
local M = {}

M.display = function()
  local config = require('statusline').config
  local ft = vim.bo.filetype
  local icons = config.file.symbols
  return icons[ft] or icons['*'] or ''
end

return M
