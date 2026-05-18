---@type StatuslineBlock
local M = {}

M.display = function()
  local config = require('statusline').config
  local mode = vim.api.nvim_get_mode().mode
  local mode_info = config.mode_icons[mode] or config.mode_icons['*']
  return string.format('%s %s', mode_info.icon, mode_info.label)
end

return M
