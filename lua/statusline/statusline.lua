local hl = require('statusline.highlights')

local M = {}

local function active_statusline()
  return table.concat({
    '%#StatusLine#',
    '%#StatusLineBold#',
    '%{v:lua.require("statusline.blocks").render("",   "mode",            " ")}',
    '%#Normal#',
    '%{v:lua.require("statusline.blocks").render("| ", "file_type",       " ")}',
    '%{v:lua.require("statusline.blocks").render(" ",  "file_path",       " ")}',
    '%{v:lua.require("statusline.blocks").render("| ", "diagnostics",     " ")}',
    '%{v:lua.require("statusline.blocks").render("| ", "file_size")}',
    '%=',
    '%{v:lua.require("statusline.blocks").render("",   "git_branch",      " | ")}',
    '%{v:lua.require("statusline.blocks").render("",   "mark_m",          " | ")}',
    '%{v:lua.require("statusline.blocks").render("",   "search_count",    " | ")}',
    '%{v:lua.require("statusline.blocks").render("",   "selection_count", " | ")}',
    '%{v:lua.require("statusline.blocks").render(" ",  "word_count",      " | ")}',
    '%l:%c %P',
  })
end

local function inactive_statusline()
  return table.concat({
    '%f %h%m%r',
    '%{v:lua.require("statusline.blocks").render(" | ", "file_type")}',
    '%=',
    '%l:%c %P',
  })
end

local function set_window_statusline(win, value)
  vim.api.nvim_set_option_value('statusline', value, {
    scope = 'local',
    win = win,
  })
end

local function is_normal_window(win)
  return vim.api.nvim_win_get_config(win).relative == ''
end

local function setup_existing_windows()
  local current_win = vim.api.nvim_get_current_win()

  for _, win in ipairs(vim.api.nvim_list_wins()) do
    if is_normal_window(win) then
      local value = win == current_win and active_statusline()
        or inactive_statusline()
      set_window_statusline(win, value)
    end
  end
end

function M.setup_highlights()
  local statusline = hl.get('StatusLine')
  local normal = hl.get('Normal')

  hl.set('StatusLine', { bg = statusline.bg, fg = normal.fg })
  hl.set('StatusLineBold', { bold = true })
end

function M.setup()
  M.setup_highlights()

  setup_existing_windows()

  local group = vim.api.nvim_create_augroup('Statusline', { clear = true })

  vim.api.nvim_create_autocmd('ColorScheme', {
    group = group,
    callback = M.setup_highlights,
  })

  vim.api.nvim_create_autocmd({ 'WinEnter', 'BufEnter' }, {
    group = group,
    callback = function()
      local win = vim.api.nvim_get_current_win()
      if is_normal_window(win) then
        set_window_statusline(win, active_statusline())
      end
    end,
  })

  vim.api.nvim_create_autocmd({ 'WinLeave', 'BufLeave' }, {
    group = group,
    callback = function()
      local win = vim.api.nvim_get_current_win()
      if is_normal_window(win) then
        set_window_statusline(win, inactive_statusline())
      end
    end,
  })
end

return M
