assert(vim.fn.has('nvim-0.11') == 1, 'Neovim 0.11+ is required')

local function command_exists(name)
  assert(vim.fn.exists(':' .. name) == 2, 'missing command: ' .. name)
end

local function mapping_exists(lhs, mode)
  local mapping = vim.fn.maparg(lhs, mode or 'n', false, true)
  assert(next(mapping), 'missing ' .. (mode or 'n') .. ' mapping: ' .. lhs)
end

for _, module in ipairs({
  'config.options',
  'config.languages',
  'config.project',
  'config.keymaps',
  'config.terminal',
  'config.lsp',
  'config.rust',
  'config.doctor',
}) do
  assert(require(module), 'could not load ' .. module)
end

local plugins = require('lazy.core.config').plugins
for _, plugin in ipairs({
  'nvim-treesitter',
  'telescope.nvim',
  'gitsigns.nvim',
  'nvim-cmp',
  'flash.nvim',
  'yanky.nvim',
  'bufferline.nvim',
  'git-conflict.nvim',
}) do
  assert(plugins[plugin], 'missing plugin spec: ' .. plugin)
end

for _, command in ipairs({
  'ConfigDoctor',
  'ConfigHealth',
  'ConfigProfile',
  'LspInfo',
  'LspLog',
  'LspRestart',
  'LspStop',
  'RustAnalyzerInstall',
}) do
  command_exists(command)
end

for _, lhs in ipairs({
  '<leader><space>',
  '<leader>ff',
  '<leader>fp',
  '<leader>gg',
  '<leader>li',
  '<leader>lI',
  '<leader>tt',
  '<leader>tn',
  '<leader>uD',
  '<leader>uc',
  '<leader>uz',
}) do
  mapping_exists(lhs)
end

local doctor_lines = require('config.doctor').report()
assert(#doctor_lines >= 5, 'dependency doctor returned an incomplete report')

print('Neovim configuration smoke test passed')
