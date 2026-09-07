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
  'config.clipboard',
  'config.languages',
  'config.project',
  'config.treesitter',
  'config.keymaps',
  'config.terminal',
  'config.lsp',
  'config.rust',
  'config.doctor',
}) do
  assert(require(module), 'could not load ' .. module)
end

local plugins = require('lazy.core.config').plugins
local active_treesitter = vim.fn.has('nvim-0.12') == 1
    and 'nvim-treesitter-modern' or 'nvim-treesitter-legacy'
local inactive_treesitter = vim.fn.has('nvim-0.12') == 1
    and 'nvim-treesitter-legacy' or 'nvim-treesitter-modern'
for _, plugin in ipairs({
  active_treesitter,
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
assert(plugins[active_treesitter]._.loaded, 'compatible Treesitter branch was not loaded')
assert(not plugins[inactive_treesitter], 'incompatible Treesitter branch was registered')

local treesitter = require('config.treesitter')
assert(treesitter.modern == (vim.fn.has('nvim-0.12') == 1),
  'selected the wrong Treesitter API')

local clipboard = require('config.clipboard')
assert(clipboard.provider, 'clipboard provider selection did not run')
assert(vim.tbl_contains(vim.opt.clipboard:get(), 'unnamedplus'),
  'ordinary operations should use the selected clipboard provider')

local markdown = plugins['render-markdown.nvim'].opts
assert(markdown.anti_conceal.enabled == false,
  'Markdown cursor movement should keep the rendered view stable')
assert(markdown.pipe_table.cell == 'trimmed' and markdown.pipe_table.padding == 0,
  'Markdown tables should use compact cells')

local test_source = debug.getinfo(1, 'S').source:gsub('^@', '')
local test_file = vim.fs.joinpath(vim.fs.dirname(test_source), 'README.md')
vim.opt.undofile = false
vim.cmd.edit(vim.fn.fnameescape(test_file))
vim.wait(1000, function() return vim.bo.filetype == 'markdown' end)
local parser_ok, parser = pcall(vim.treesitter.get_parser, 0, 'markdown')
assert(parser_ok, 'could not create the Markdown parser: ' .. tostring(parser))
parser:parse()
vim.cmd.redraw()
vim.wait(100)
assert(not vim.v.errmsg:find('treesitter', 1, true),
  'Markdown rendering raised a Treesitter error: ' .. vim.v.errmsg)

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
