describe('statusline statusline', function()
  before_each(function()
    package.loaded['statusline.statusline'] = nil
    vim.opt_local.statusline = ''
  end)

  it('installs active and inactive window statuslines', function()
    local statusline = require('statusline.statusline')

    statusline.setup()

    local active_statusline =
      vim.api.nvim_get_option_value('statusline', { scope = 'local' })

    assert.matches('statusline.blocks', active_statusline)
    assert.matches('mode', active_statusline)

    vim.api.nvim_exec_autocmds('WinLeave', {})

    local inactive_statusline =
      vim.api.nvim_get_option_value('statusline', { scope = 'local' })

    assert.matches('%%f %%h%%m%%r', inactive_statusline)
    assert.matches('file_type', inactive_statusline)
  end)

  it('initializes statuslines for windows that already exist', function()
    vim.cmd('new')
    local active_win = vim.api.nvim_get_current_win()
    vim.cmd('wincmd p')
    local inactive_win = vim.api.nvim_get_current_win()
    vim.api.nvim_set_current_win(active_win)

    require('statusline.statusline').setup()

    local active_statusline = vim.api.nvim_get_option_value('statusline', {
      scope = 'local',
      win = active_win,
    })
    local inactive_statusline = vim.api.nvim_get_option_value('statusline', {
      scope = 'local',
      win = inactive_win,
    })

    assert.matches('statusline.blocks', active_statusline)
    assert.matches('mode', active_statusline)
    assert.matches('%%f %%h%%m%%r', inactive_statusline)
    assert.matches('file_type', inactive_statusline)

    vim.api.nvim_set_current_win(active_win)
    vim.cmd('close')
  end)

  it('does not install statuslines in floating windows', function()
    local buf = vim.api.nvim_create_buf(false, true)
    local floating_win = vim.api.nvim_open_win(buf, true, {
      relative = 'editor',
      row = 1,
      col = 1,
      width = 20,
      height = 1,
      style = 'minimal',
    })

    require('statusline.statusline').setup()

    local floating_statusline = vim.api.nvim_get_option_value('statusline', {
      scope = 'local',
      win = floating_win,
    })

    assert.are.equal('', floating_statusline)

    vim.api.nvim_win_close(floating_win, true)
    vim.api.nvim_buf_delete(buf, { force = true })
  end)

  it('does not delete the global M mark during setup', function()
    local path = vim.fn.tempname()
    vim.fn.writefile({ 'first', 'second' }, path)
    vim.cmd('edit ' .. vim.fn.fnameescape(path))
    vim.api.nvim_win_set_cursor(0, { 2, 0 })
    vim.cmd('mark M')

    require('statusline.statusline').setup()

    local mark = vim.api.nvim_get_mark('M', {})
    assert.are.equal(2, mark[1])
    assert.are.equal(path, mark[4])

    vim.cmd('silent! delmark M')
  end)
end)
