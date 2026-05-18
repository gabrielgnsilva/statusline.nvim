local M = {}

local missing = {}
local block_cache = {}

---@param block_name string
---@return StatuslineBlock?
function M.get(block_name)
  if missing[block_name] then
    return nil
  end

  if block_cache[block_name] ~= nil then
    return block_cache[block_name]
  end

  local ok, block = pcall(require, 'statusline.blocks.' .. block_name)
  if not ok then
    missing[block_name] = true
    return nil
  end

  block_cache[block_name] = block
  return block
end

---@param prefix string
---@param block_name string
---@param suffix? string
---@return string
function M.render(prefix, block_name, suffix)
  local block = M.get(block_name)

  if not block then
    return ''
  end

  if type(block.cond) == 'function' then
    local ok, visible = pcall(block.cond)
    if not ok or not visible then
      return ''
    end
  end

  if type(block.display) ~= 'function' then
    return ''
  end

  local ok, value = pcall(block.display)
  if not ok then
    return ''
  end

  value = value or ''

  if value == '' then
    return ''
  end

  return string.format('%s%s%s', prefix, value, suffix or '')
end

return M
