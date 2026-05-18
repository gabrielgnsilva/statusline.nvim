describe('statusline built-in blocks', function()
  local ns
  local original_buf
  local original_cwd

  before_each(function()
    original_buf = vim.api.nvim_get_current_buf()
    original_cwd = vim.fn.getcwd()
    ns = vim.api.nvim_create_namespace('statusline_spec')

    package.loaded['statusline'] = nil
    package.loaded['statusline.config'] = nil
    package.loaded['statusline.statusline'] = nil
    package.loaded['statusline.blocks.diagnostics'] = nil
    package.loaded['statusline.blocks.file_path'] = nil
    package.loaded['statusline.blocks.file_size'] = nil
    package.loaded['statusline.blocks.file_type'] = nil
    package.loaded['statusline.blocks.mode'] = nil

    ---@diagnostic disable-next-line: duplicate-set-field
    package.preload['statusline.statusline'] = function()
      return {
        setup = function() end,
      }
    end

    require('statusline').setup({})
  end)

  after_each(function()
    vim.diagnostic.reset(ns)
    vim.bo.modified = false
    vim.bo.readonly = false
    vim.bo.modifiable = true
    vim.bo.filetype = ''
    package.preload['statusline.statusline'] = nil

    if vim.api.nvim_buf_is_valid(original_buf) then
      vim.api.nvim_set_current_buf(original_buf)
    end
    vim.fn.chdir(original_cwd)
  end)

  it('renders diagnostics in severity order', function()
    vim.api.nvim_buf_set_lines(0, 0, -1, false, { 'one', 'two', 'three' })
    vim.diagnostic.set(ns, 0, {
      {
        lnum = 0,
        col = 0,
        message = 'hint',
        severity = vim.diagnostic.severity.HINT,
      },
      {
        lnum = 1,
        col = 0,
        message = 'error',
        severity = vim.diagnostic.severity.ERROR,
      },
      {
        lnum = 2,
        col = 0,
        message = 'warning',
        severity = vim.diagnostic.severity.WARN,
      },
    })

    local diagnostics = require('statusline.blocks.diagnostics')

    assert.is_true(diagnostics.cond())
    assert.are.equal(' 1  1  1', diagnostics.display())
  end)

  it('uses filetype-specific and fallback icons', function()
    local file_type = require('statusline.blocks.file_type')

    vim.bo.filetype = 'lua'
    assert.are.equal('', file_type.display())

    vim.bo.filetype = 'unknown-type'
    assert.are.equal('', file_type.display())
  end)

  it('shows path state flags for modified, readonly, and new files', function()
    local file_path = require('statusline.blocks.file_path')

    vim.cmd('edit ' .. vim.fn.fnameescape(vim.fn.tempname()))
    vim.bo.modified = true

    assert.matches('%[M%]$', file_path.display())

    vim.bo.modified = false
    vim.bo.readonly = true
    assert.matches('%[R%]$', file_path.display())

    vim.bo.readonly = false
    assert.matches('󰝒$', file_path.display())
  end)

  it('shortens long paths using configured head and tail segments', function()
    local statusline = require('statusline')
    local file_path = require('statusline.blocks.file_path')
    statusline.setup({
      path = {
        max_length = 24,
        head_segments = 1,
        tail_segments = 2,
      },
    })
    local root = vim.fn.tempname()
    local dir = root .. '/alpha/beta/gamma'
    vim.fn.mkdir(dir, 'p')
    local path = dir .. '/file.lua'
    vim.fn.writefile({ 'return true' }, path)
    vim.fn.chdir(root)
    vim.cmd('edit ' .. vim.fn.fnameescape(path))

    assert.are.equal('alpha/.../gamma/file.lua', file_path.display())
  end)

  it('formats file sizes and omits missing files', function()
    local file_size = require('statusline.blocks.file_size')
    local path = vim.fn.tempname()
    vim.fn.writefile({ string.rep('a', 1536) }, path, 'b')
    vim.cmd('edit ' .. vim.fn.fnameescape(path))

    assert.is_true(file_size.cond())
    assert.are.equal('󰈔 1.5 KB', file_size.display())

    vim.cmd('edit ' .. vim.fn.fnameescape(path .. '-missing'))
    assert.is_false(file_size.cond())
  end)

  it('formats large file sizes in gigabytes', function()
    local file_size = require('statusline.blocks.file_size')
    local original_getfsize = vim.fn.getfsize

    ---@diagnostic disable-next-line: duplicate-set-field
    vim.fn.getfsize = function()
      return 2 * 1024 * 1024 * 1024
    end

    assert.are.equal('󰈔 2.0 GB', file_size.display())

    vim.fn.getfsize = original_getfsize
  end)

  it('renders mode labels and falls back for unknown modes', function()
    local mode = require('statusline.blocks.mode')
    local statusline = require('statusline')

    assert.are.equal('  NORMAL', mode.display())

    statusline.config.mode_icons.n = nil
    statusline.config.mode_icons['*'] = { icon = '?', label = 'UNKNOWN' }

    assert.are.equal('? UNKNOWN', mode.display())
  end)
end)
