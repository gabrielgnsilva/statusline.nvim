---@type StatuslineBlock
local M = {}

local severities = { 'error', 'warn', 'info', 'hint' }

---@return table<string, integer>
local function diagnostic_counts()
  local diagnostic = vim.diagnostic
  local counts = {
    total = 0,
    error = 0,
    warn = 0,
    info = 0,
    hint = 0,
  }

  for _, item in ipairs(diagnostic.get(0)) do
    counts.total = counts.total + 1

    if item.severity == diagnostic.severity.ERROR then
      counts.error = counts.error + 1
    elseif item.severity == diagnostic.severity.WARN then
      counts.warn = counts.warn + 1
    elseif item.severity == diagnostic.severity.INFO then
      counts.info = counts.info + 1
    elseif item.severity == diagnostic.severity.HINT then
      counts.hint = counts.hint + 1
    end
  end

  return counts
end

---@return string
function M.display()
  local config = require('statusline').config
  local counts = diagnostic_counts()

  local diagnostics = {}
  for _, severity in ipairs(severities) do
    if counts[severity] > 0 then
      table.insert(
        diagnostics,
        string.format(
          '%s%d',
          config.diagnostics.symbols[severity] or '',
          counts[severity]
        )
      )
    end
  end

  return table.concat(diagnostics, ' ')
end

M.cond = function()
  return diagnostic_counts().total > 0
end

return M
