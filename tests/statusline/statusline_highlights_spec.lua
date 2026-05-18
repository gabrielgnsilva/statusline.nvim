describe('statusline statusline highlights', function()
  before_each(function()
    package.loaded['statusline.statusline'] = nil
    vim.api.nvim_set_hl(0, 'Normal', { fg = '#abcdef', bg = '#111111' })
    vim.api.nvim_set_hl(0, 'StatusLine', { fg = '#222222', bg = '#123456' })
  end)

  it('keeps statusline background and uses normal foreground', function()
    local statusline = require('statusline.statusline')

    statusline.setup_highlights()

    local statusline_hl = vim.api.nvim_get_hl(0, { name = 'StatusLine' })
    local bold_hl = vim.api.nvim_get_hl(0, { name = 'StatusLineBold' })

    assert.are.equal(0xabcdef, statusline_hl.fg)
    assert.are.equal(0x123456, statusline_hl.bg)
    assert.is_true(bold_hl.bold)
  end)
end)
