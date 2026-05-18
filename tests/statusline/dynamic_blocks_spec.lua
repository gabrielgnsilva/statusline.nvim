describe('statusline dynamic blocks', function()
  local original_buf
  local original_cwd
  local original_system

  before_each(function()
    original_buf = vim.api.nvim_get_current_buf()
    original_cwd = vim.fn.getcwd()
    original_system = vim.fn.system

    package.loaded['statusline'] = nil
    package.loaded['statusline.config'] = nil
    package.loaded['statusline.statusline'] = nil
    package.loaded['statusline.blocks.git_branch'] = nil
    package.loaded['statusline.blocks.mark_m'] = nil
    package.loaded['statusline.blocks.word_count'] = nil

    ---@diagnostic disable-next-line: duplicate-set-field
    package.preload['statusline.statusline'] = function()
      return {
        setup = function() end,
      }
    end

    require('statusline').setup({})
  end)

  after_each(function()
    vim.cmd('silent! delmark M')
    vim.bo.filetype = ''
    vim.fn.system = original_system
    package.preload['statusline.statusline'] = nil

    if vim.api.nvim_buf_is_valid(original_buf) then
      vim.api.nvim_set_current_buf(original_buf)
    end

    vim.fn.chdir(original_cwd)
  end)

  it('shows the current git branch when inside a repository', function()
    local git_branch = require('statusline.blocks.git_branch')
    local temp_dir = vim.fn.tempname()
    vim.fn.mkdir(temp_dir, 'p')
    vim.fn.system({ 'git', 'init', '-b', 'spec-branch', temp_dir })
    vim.fn.chdir(temp_dir)

    assert.are.equal(' spec-branch', git_branch.display())
  end)

  it('caches git branches per directory', function()
    local first_dir = vim.fn.tempname()
    local second_dir = vim.fn.tempname()
    vim.fn.mkdir(first_dir, 'p')
    vim.fn.mkdir(second_dir, 'p')
    vim.fn.system({ 'git', 'init', '-b', 'first-branch', first_dir })
    vim.fn.system({ 'git', 'init', '-b', 'second-branch', second_dir })

    local git_branch = require('statusline.blocks.git_branch')

    vim.fn.chdir(first_dir)
    assert.are.equal(' first-branch', git_branch.display())

    vim.fn.chdir(second_dir)
    assert.are.equal(' second-branch', git_branch.display())
  end)

  it('caches git repository root lookups', function()
    local git_branch = require('statusline.blocks.git_branch')
    local temp_dir = vim.fn.tempname()
    vim.fn.mkdir(temp_dir, 'p')
    vim.fn.system({ 'git', 'init', '-b', 'cached-root', temp_dir })
    vim.fn.chdir(temp_dir)

    local calls = 0

    ---@diagnostic disable-next-line: duplicate-set-field
    vim.fn.system = function(command)
      if type(command) == 'table' and command[4] == 'rev-parse' then
        calls = calls + 1
      end
      return original_system(command)
    end

    assert.are.equal(' cached-root', git_branch.display())
    assert.are.equal(' cached-root', git_branch.display())
    assert.are.equal(1, calls)
  end)

  it('omits the git branch outside a repository', function()
    local git_branch = require('statusline.blocks.git_branch')
    local temp_dir = vim.fn.tempname()
    vim.fn.mkdir(temp_dir, 'p')
    vim.fn.chdir(temp_dir)

    assert.are.equal('', git_branch.display())
  end)

  it('shows the global M mark location', function()
    local path = vim.fn.tempname()
    vim.fn.writefile({ 'first', 'second' }, path)
    vim.cmd('edit ' .. vim.fn.fnameescape(path))
    vim.api.nvim_win_set_cursor(0, { 2, 0 })
    vim.cmd('mark M')

    local mark_m = require('statusline.blocks.mark_m')

    assert.are.equal('[@] ' .. vim.fs.basename(path) .. ':2', mark_m.display())
  end)

  it('omits the global M mark when it is not set', function()
    local mark_m = require('statusline.blocks.mark_m')

    assert.are.equal('', mark_m.display())
  end)

  it('counts words only for prose filetypes', function()
    local word_count = require('statusline.blocks.word_count')

    vim.api.nvim_buf_set_lines(0, 0, -1, false, { 'one two', 'three' })

    vim.bo.filetype = 'lua'
    assert.is_false(word_count.cond())

    vim.bo.filetype = 'markdown'
    assert.is_true(word_count.cond())
    assert.are.equal('3 words', word_count.display())
  end)
end)
