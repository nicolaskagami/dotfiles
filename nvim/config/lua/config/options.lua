local M = {}

function M.setup()
  vim.g.mapleader = ' '
  vim.g.maplocalleader = ','

  local o = vim.opt
  o.number = true
  o.relativenumber = true
  o.signcolumn = 'yes'
  o.cursorline = true
  o.expandtab = true
  o.shiftwidth = 4
  o.tabstop = 4
  o.smartindent = true
  o.ignorecase = true
  o.smartcase = true
  o.splitright = true
  o.splitbelow = true
  o.breakindent = true
  o.undofile = true
  o.confirm = true
  o.updatetime = 250
  o.timeoutlen = 1000
  o.completeopt = { 'menu', 'menuone', 'noselect' }
  o.termguicolors = true
  o.scrolloff = 4
  o.foldmethod = 'expr'
  o.foldexpr = 'v:lua.vim.treesitter.foldexpr()'
  o.foldlevel = 99
  o.foldlevelstart = 99
  o.exrc = true
  o.sessionoptions = { 'buffers', 'curdir', 'folds', 'help', 'tabpages', 'winsize' }

  require('config.clipboard').setup()
end

return M
