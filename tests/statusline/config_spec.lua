describe('statusline config', function()
  before_each(function()
    package.loaded['statusline.config'] = nil
  end)

  it('returns a fresh merged config without mutating defaults', function()
    local config = require('statusline.config')

    local merged = config.merge({
      path = {
        max_length = 20,
        symbols = {
          modified = '[changed]',
        },
      },
    })
    local defaults = config.defaults()

    assert.are.equal(20, merged.path.max_length)
    assert.are.equal('[changed]', merged.path.symbols.modified)
    assert.are.equal('[R]', merged.path.symbols.readonly)
    assert.are.equal(45, defaults.path.max_length)
    assert.are.equal('[M]', defaults.path.symbols.modified)
  end)

  it('returns independent default tables', function()
    local config = require('statusline.config')

    local first = config.defaults()
    first.path.symbols.modified = '[dirty]'
    local second = config.defaults()

    assert.are.equal('[M]', second.path.symbols.modified)
  end)

  it('accepts custom filetype icons not present in defaults', function()
    local config = require('statusline.config')

    local merged = config.merge({
      file = {
        symbols = {
          gleam = '',
          customlang = 'C',
        },
      },
    })

    assert.are.equal('', merged.file.symbols.gleam)
    assert.are.equal('C', merged.file.symbols.customlang)
    assert.are.equal('', merged.file.symbols.lua)
  end)

  it('rejects invalid path configuration at runtime', function()
    local config = require('statusline.config')

    assert.has_error(function()
      ---@diagnostic disable-next-line: assign-type-mismatch
      config.merge({ path = false })
    end, 'statusline: path must be a table')

    assert.has_error(function()
      config.merge({ path = { max_length = 0 } })
    end, 'statusline: path.max_length must be a positive integer')

    assert.has_error(function()
      config.merge({ path = { head_segments = -1 } })
    end, 'statusline: path.head_segments must be a non-negative integer')

    assert.has_error(function()
      config.merge({ path = { tail_segments = 1.5 } })
    end, 'statusline: path.tail_segments must be a non-negative integer')

    assert.has_error(function()
      ---@diagnostic disable-next-line: assign-type-mismatch
      config.merge({ path = { strategy = 'middle' } })
    end, 'statusline: path.strategy must be "head_tail"')

    assert.has_error(function()
      ---@diagnostic disable-next-line: assign-type-mismatch
      config.merge({ path = { fallback = 'tail' } })
    end, 'statusline: path.fallback must be "parent_file" or "filename"')
  end)

  it('rejects invalid symbol configuration at runtime', function()
    local config = require('statusline.config')

    assert.has_error(function()
      ---@diagnostic disable-next-line: assign-type-mismatch
      config.merge({ path = { symbols = 'bad' } })
    end, 'statusline: path.symbols must be a table')

    assert.has_error(function()
      ---@diagnostic disable-next-line: assign-type-mismatch
      config.merge({ file = false })
    end, 'statusline: file must be a table')

    assert.has_error(function()
      ---@diagnostic disable-next-line: assign-type-mismatch
      config.merge({ file = { symbols = false } })
    end, 'statusline: file.symbols must be a table')

    assert.has_error(function()
      ---@diagnostic disable-next-line: assign-type-mismatch
      config.merge({ diagnostics = { symbols = { error = false } } })
    end, 'statusline: diagnostics.symbols.error must be a string')

    assert.has_error(function()
      ---@diagnostic disable-next-line: assign-type-mismatch
      config.merge({ diagnostics = { symbols = false } })
    end, 'statusline: diagnostics.symbols must be a table')

    assert.has_error(function()
      ---@diagnostic disable-next-line: assign-type-mismatch
      config.merge({ file = { symbols = { lua = 42 } } })
    end, 'statusline: file.symbols.lua must be a string')

    assert.has_error(function()
      ---@diagnostic disable-next-line: assign-type-mismatch
      config.merge({ git = { symbols = { branch = {} } } })
    end, 'statusline: git.symbols.branch must be a string')
  end)

  it('rejects invalid mode icon configuration at runtime', function()
    local config = require('statusline.config')

    assert.has_error(function()
      ---@diagnostic disable-next-line: assign-type-mismatch
      config.merge({ mode_icons = false })
    end, 'statusline: mode_icons must be a table')

    assert.has_error(function()
      ---@diagnostic disable-next-line: assign-type-mismatch
      config.merge({ mode_icons = { custom = 'bad' } })
    end, 'statusline: mode_icons.custom must be a table')

    assert.has_error(function()
      ---@diagnostic disable-next-line: assign-type-mismatch
      config.merge({ mode_icons = { n = { icon = 1, label = 'NORMAL' } } })
    end, 'statusline: mode_icons.n.icon must be a string')

    assert.has_error(function()
      ---@diagnostic disable-next-line: assign-type-mismatch
      config.merge({ mode_icons = { n = { icon = 'N', label = false } } })
    end, 'statusline: mode_icons.n.label must be a string')

    assert.has_error(function()
      ---@diagnostic disable-next-line: missing-fields
      config.merge({ mode_icons = { custom = { icon = 'C' } } })
    end, 'statusline: mode_icons.custom.label must be a string')
  end)

  it(
    'rejects unknown user configuration keys before merging defaults',
    function()
      local config = require('statusline.config')

      assert.has_error(function()
        config.merge({ typo = true })
      end, 'statusline: unknown option typo')

      assert.has_error(function()
        config.merge({ path = { max_lenght = 20 } })
      end, 'statusline: unknown option path.max_lenght')

      assert.has_error(function()
        config.merge({ diagnostics = { symbols = { fatal = 'F' } } })
      end, 'statusline: unknown option diagnostics.symbols.fatal')
    end
  )
end)
