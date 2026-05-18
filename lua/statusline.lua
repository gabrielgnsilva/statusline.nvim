local config = require('statusline.config')
local statusline = require('statusline.statusline')

---@class Statusline
---@field config StatuslineConfig
---@field setup fun(opts?: StatuslineUserConfig)
local M = {}

---@type StatuslineConfig
local active_config = config.defaults()
M.config = active_config

---@param opts? StatuslineUserConfig
function M.setup(opts)
  M.config = config.merge(opts)
  statusline.setup()
end

return M
