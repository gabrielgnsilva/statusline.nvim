describe('statusline editor-state blocks', function()
  local original_buf
  local original_get_mode
  local original_time

  before_each(function()
    original_buf = vim.api.nvim_get_current_buf()
    original_get_mode = vim.api.nvim_get_mode
    original_time = os.time

    package.loaded['statusline.blocks.search_count'] = nil
    package.loaded['statusline.blocks.selection_count'] = nil
    vim.fn.setreg('/', '')
  end)

  after_each(function()
    vim.api.nvim_get_mode = original_get_mode
    os.time = original_time
    vim.fn.setreg('/', '')

    if vim.api.nvim_buf_is_valid(original_buf) then
      vim.api.nvim_set_current_buf(original_buf)
    end
  end)

  it('shows current search progress for a non-empty search register', function()
    local search_count = require('statusline.blocks.search_count')

    vim.api.nvim_buf_set_lines(0, 0, -1, false, {
      'needle',
      'haystack',
      'needle',
    })
    vim.fn.setreg('/', 'needle')
    vim.api.nvim_win_set_cursor(0, { 1, 0 })

    assert.is_true(search_count.cond())
    assert.are.equal('/needle [1/2]', search_count.display())
  end)

  it('keeps showing repeated searches for the same term', function()
    local now = 100
    ---@diagnostic disable-next-line: duplicate-set-field
    os.time = function()
      return now
    end

    local search_count = require('statusline.blocks.search_count')

    vim.api.nvim_buf_set_lines(0, 0, -1, false, { 'needle', 'needle' })
    vim.fn.setreg('/', 'needle')
    assert.is_true(search_count.cond())

    now = 200
    assert.is_true(search_count.cond())
  end)

  it('hides search count when there is no search term', function()
    local search_count = require('statusline.blocks.search_count')

    assert.is_false(search_count.cond())
  end)

  it('shows selected line and character counts in visual modes', function()
    vim.api.nvim_buf_set_lines(0, 0, -1, false, { 'alpha', 'beta', 'gamma' })
    vim.api.nvim_win_set_cursor(0, { 3, 0 })
    vim.cmd('normal! Vkk')

    ---@diagnostic disable-next-line: duplicate-set-field
    vim.api.nvim_get_mode = function()
      return { mode = 'V' }
    end

    local selection_count = require('statusline.blocks.selection_count')

    assert.is_true(selection_count.cond())
    assert.are.equal('3L 17C', selection_count.display())
  end)

  it('hides selection count outside visual modes', function()
    ---@diagnostic disable-next-line: duplicate-set-field
    vim.api.nvim_get_mode = function()
      return { mode = 'n' }
    end

    local selection_count = require('statusline.blocks.selection_count')

    assert.is_false(selection_count.cond())
  end)
end)
