local M = {}

---@param hl string
---@return table
function M.get(hl)
  return vim.api.nvim_get_hl(0, { name = hl, link = true })
end

---@param hl string
---@param opts table
function M.set(hl, opts)
  vim.api.nvim_set_hl(0, hl, opts)
end

return M
