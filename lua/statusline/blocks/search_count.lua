---@type StatuslineBlock
local M = {}

local last_search_term = vim.fn.getreg('/')
local last_search_time = nil
local search_count_timeout = 5
local search_count_maxcount = 1000
local search_count_cache_ttl_ms = 100
local search_count_cache = nil

local function current_search_count(search_term)
  local cursor = vim.api.nvim_win_get_cursor(0)
  local now = vim.uv.now()

  if
    search_count_cache ~= nil
    and search_count_cache.term == search_term
    and search_count_cache.buf == vim.api.nvim_get_current_buf()
    and search_count_cache.changedtick == vim.b.changedtick
    and search_count_cache.cursor_line == cursor[1]
    and search_count_cache.cursor_col == cursor[2]
    and now - search_count_cache.checked_at <= search_count_cache_ttl_ms
  then
    return search_count_cache.info
  end

  local info = vim.fn.searchcount({ maxcount = search_count_maxcount })

  search_count_cache = {
    term = search_term,
    buf = vim.api.nvim_get_current_buf(),
    changedtick = vim.b.changedtick,
    cursor_line = cursor[1],
    cursor_col = cursor[2],
    checked_at = now,
    info = info,
  }

  return info
end

M.display = function()
  local search_term = vim.fn.getreg('/')
  local search_info = current_search_count(search_term)
  if search_info.incomplete > 0 then
    return string.format(
      '/%s [%d/%d+]',
      search_term,
      search_info.current,
      search_count_maxcount
    )
  end
  if search_info.total > 0 then
    return string.format(
      '/%s [%d/%d]',
      search_term,
      search_info.current,
      search_info.total
    )
  end
  return string.format('/%s [NO MATCHES]', search_term)
end

M.cond = function()
  local search_term = vim.fn.getreg('/')
  if search_term == '' then
    return false
  end

  if last_search_term ~= search_term then
    last_search_term = search_term
    last_search_time = os.time()
    return true
  end

  local search_info = current_search_count(search_term)
  if search_info.total > 0 or search_info.incomplete > 0 then
    last_search_time = os.time()
    return true
  end

  if last_search_time == nil then
    return false
  end

  if os.time() > (last_search_time + search_count_timeout) then
    return false
  end

  return true
end

return M
