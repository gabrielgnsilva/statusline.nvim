local plenary_dir = os.getenv('PLENARY_DIR') or '/tmp/plenary.nvim'
if vim.fn.isdirectory(plenary_dir) == 0 then
  error(
    string.format(
      'Plenary not found at %s. Clone nvim-lua/plenary.nvim and set PLENARY_DIR.',
      plenary_dir
    )
  )
end

vim.opt.rtp:append('.')
vim.opt.rtp:append(plenary_dir)

vim.cmd('runtime plugin/plenary.vim')
require('plenary.busted')
