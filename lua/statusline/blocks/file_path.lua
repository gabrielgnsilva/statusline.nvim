---@param value string
---@return number
local function display_width(value)
  return vim.fn.strdisplaywidth(value)
end

---@param value any
---@param fallback number
---@return number
local function normalize_count(value, fallback)
  if type(value) ~= 'number' then
    return fallback
  end

  return math.max(0, math.floor(value))
end

---@param path string
---@return string[], string, number
local function split_path(path)
  local parts = vim.split(path, '/', { plain = true })
  local is_absolute = parts[1] == ''
  local start_index = is_absolute and 2 or 1
  local prefix = is_absolute and '/' or ''

  return parts, prefix, start_index
end

---@param parts string[]
---@param prefix string
---@param start_index number
---@param head_count number
---@param tail_count number
---@return string
local function build_head_tail_path(
  parts,
  prefix,
  start_index,
  head_count,
  tail_count
)
  local head = {}
  local tail = {}

  for index = start_index, math.min(start_index + head_count - 1, #parts) do
    table.insert(head, parts[index])
  end

  for index = math.max(#parts - tail_count + 1, start_index), #parts do
    table.insert(tail, parts[index])
  end

  local head_path = table.concat(head, '/')
  local tail_path = table.concat(tail, '/')

  if head_path == '' then
    return prefix .. '.../' .. tail_path
  end

  return prefix .. head_path .. '/.../' .. tail_path
end

---@param parts string[]
---@param prefix string
---@param start_index number
---@param fallback string
---@return string
local function build_fallback_path(parts, prefix, start_index, fallback)
  if fallback == 'filename' or #parts <= start_index then
    return prefix .. '.../' .. parts[#parts]
  end

  return prefix .. '.../' .. parts[#parts - 1] .. '/' .. parts[#parts]
end

---@param config StatuslineConfig
---@param path string
---@return string
local function shorten_path(config, path)
  local max_length = config.path.max_length
  if display_width(path) <= max_length then
    return path
  end

  local parts = vim.split(path, '/', { plain = true })
  if #parts <= 2 then
    return path
  end

  local path_config = config.path
  local prefix, start_index
  parts, prefix, start_index = split_path(path)

  if path_config.strategy == 'head_tail' then
    local shortened = build_head_tail_path(
      parts,
      prefix,
      start_index,
      normalize_count(path_config.head_segments, 1),
      normalize_count(path_config.tail_segments, 1)
    )

    if display_width(shortened) <= max_length then
      return shortened
    end
  end

  local shortened =
    build_fallback_path(parts, prefix, start_index, path_config.fallback)

  if display_width(shortened) <= max_length then
    return shortened
  end

  return build_fallback_path(parts, prefix, start_index, 'filename')
end

---@param config StatuslineConfig
---@return string
local function get_file_flags(config)
  if vim.bo.buftype == 'help' then
    return ''
  end

  local get_flag = function(symbol)
    if config.path.symbols[symbol] then
      return string.format('%s', config.path.symbols[symbol])
    end
    return ''
  end

  if vim.bo.modified then
    return get_flag('modified')
  end

  if vim.bo.readonly or not vim.bo.modifiable then
    return get_flag('readonly')
  end

  if vim.fn.filereadable(vim.fn.expand('%:p')) == 0 then
    return get_flag('newfile')
  end

  return ''
end

---@type StatuslineBlock
local M = {}

M.display = function()
  local config = require('statusline').config
  local path = vim.fn.expand('%:.')

  if path == '' then
    return config.path.symbols.unnamed or ''
  end

  return vim.trim(
    string.format('%s %s', shorten_path(config, path), get_file_flags(config))
  )
end

return M
