---@type StatuslineBlock
local M = {}

local branch_cache = {}
local root_cache = {}
local cache_ttl_ms = 5000

---@return string
local function current_dir()
  local file_dir = vim.fn.expand('%:p:h')

  if file_dir ~= '' and vim.fn.isdirectory(file_dir) == 1 then
    return file_dir
  end

  return vim.fn.getcwd()
end

---@param dir string
---@return string?
local function git_root(dir)
  local now = vim.uv.now()
  local cached = root_cache[dir]

  if cached ~= nil and now - cached.checked_at <= cache_ttl_ms then
    return cached.root
  end

  local output =
    vim.fn.system({ 'git', '-C', dir, 'rev-parse', '--show-toplevel' })

  if vim.v.shell_error ~= 0 then
    root_cache[dir] = { root = nil, checked_at = now }
    return nil
  end

  local root = vim.trim(output)
  root_cache[dir] = { root = root, checked_at = now }
  return root
end

---@param dir string
---@return string
local function git_branch(dir)
  local output = vim.fn.system({ 'git', '-C', dir, 'branch', '--show-current' })

  if vim.v.shell_error ~= 0 then
    return ''
  end

  return vim.trim(output)
end

M.display = function()
  local config = require('statusline').config
  local dir = current_dir()
  local root = git_root(dir)

  if root == nil or root == '' then
    return ''
  end

  local now = vim.uv.now()
  local cached = branch_cache[root]

  if cached == nil or now - cached.checked_at > cache_ttl_ms then
    cached = {
      branch = git_branch(root),
      checked_at = now,
    }
    branch_cache[root] = cached
  end

  if cached.branch == '' then
    return ''
  end

  return string.format('%s %s', config.git.symbols.branch, cached.branch)
end

return M
