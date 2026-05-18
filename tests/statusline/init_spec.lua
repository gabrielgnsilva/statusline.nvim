describe('statusline', function()
  before_each(function()
    package.loaded['statusline'] = nil
    package.loaded['statusline.config'] = nil
    package.loaded['statusline.statusline'] = nil

    ---@diagnostic disable-next-line: duplicate-set-field
    package.preload['statusline.statusline'] = function()
      return {
        setup = function() end,
      }
    end
  end)

  after_each(function()
    package.preload['statusline.statusline'] = nil
  end)

  it('uses default configuration before setup', function()
    local statusline = require('statusline')

    assert.are.equal(45, statusline.config.path.max_length)
    assert.are.equal('[M]', statusline.config.path.symbols.modified)
    assert.are.equal('', statusline.config.git.symbols.branch)
  end)

  it('applies setup options and initializes the statusline', function()
    local statusline_setup_called = false

    ---@diagnostic disable-next-line: duplicate-set-field
    package.preload['statusline.statusline'] = function()
      return {
        setup = function()
          statusline_setup_called = true
        end,
      }
    end

    local statusline = require('statusline')

    statusline.setup({
      path = {
        max_length = 30,
        symbols = {
          modified = '[changed]',
        },
      },
    })

    assert.is_true(statusline_setup_called)
    assert.are.equal(30, statusline.config.path.max_length)
    assert.are.equal('[changed]', statusline.config.path.symbols.modified)
    assert.are.equal('[R]', statusline.config.path.symbols.readonly)
  end)
end)
