describe('statusline blocks', function()
  before_each(function()
    package.loaded['statusline.blocks'] = nil
    package.loaded['statusline.blocks.__spec_visible'] = nil
    package.loaded['statusline.blocks.__spec_hidden'] = nil
    package.loaded['statusline.blocks.__spec_error'] = nil
    package.preload['statusline.blocks.__spec_visible'] = function()
      return {
        display = function()
          return 'VALUE'
        end,
      }
    end
    package.preload['statusline.blocks.__spec_hidden'] = function()
      return {
        cond = function()
          return false
        end,
        display = function()
          return 'HIDDEN'
        end,
      }
    end
    package.preload['statusline.blocks.__spec_error'] = function()
      return {
        cond = function()
          error('cond failed')
        end,
        display = function()
          error('display failed')
        end,
      }
    end
  end)

  after_each(function()
    package.preload['statusline.blocks.__spec_visible'] = nil
    package.preload['statusline.blocks.__spec_hidden'] = nil
    package.preload['statusline.blocks.__spec_error'] = nil
  end)

  it('renders a block with optional prefix and suffix', function()
    local blocks = require('statusline.blocks')

    assert.are.equal('| VALUE ', blocks.render('| ', '__spec_visible', ' '))
  end)

  it('omits missing or disabled blocks', function()
    local blocks = require('statusline.blocks')

    assert.are.equal('', blocks.render('| ', '__spec_missing', ' '))
    assert.are.equal('', blocks.render('| ', '__spec_hidden', ' '))
  end)

  it('omits blocks that fail while rendering', function()
    local blocks = require('statusline.blocks')

    assert.are.equal('', blocks.render('| ', '__spec_error', ' '))
  end)
end)
