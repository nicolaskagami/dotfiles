-- Neovim 0.11+ configuration for illumos and Linux.
--
-- Plugins are installed from source and pinned in lazy-lock.json, except for
-- the lazy.nvim bootstrap itself, which follows its stable branch. External
-- tools remain explicit system/toolchain dependencies:
--   rust-analyzer   -> rustup component add rust-analyzer
--   ripgrep (rg)    -> pkgin in ripgrep   (or: cargo install ripgrep)
--   fd (optional)   -> pkgin in fd-find   (or: cargo install fd-find)
--   tree-sitter CLI -> Neovim 0.12 Treesitter parser builds
--   gcc + make      -> Treesitter parsers and telescope-fzf-native

-- Resolve this file's real directory so modules and the lockfile live beside
-- the source even when init.lua is reached through ~/.config/nvim or `-u`.
local source_file = debug.getinfo(1, 'S').source:gsub('^@', '')
local config_file = (vim.uv or vim.loop).fs_realpath(source_file) or source_file
local config_dir = vim.fs.dirname(config_file)
vim.opt.rtp:prepend(config_dir)

require('config.options').setup()

local lazypath = vim.fn.stdpath('data') .. '/lazy/lazy.nvim'
if not (vim.uv or vim.loop).fs_stat(lazypath) then
  vim.fn.system({
    'git', 'clone', '--filter=blob:none', '--branch=stable',
    'https://github.com/folke/lazy.nvim.git', lazypath,
  })
  if vim.v.shell_error ~= 0 then
    error('Could not install lazy.nvim; check Git and network access')
  end
end
vim.opt.rtp:prepend(lazypath)

-- Load the specs before Lazy normalizes runtimepath. This matters when this
-- file is symlinked into ~/.config/nvim and during Lazy's install-time reload.
local plugins = {}
for _, module in ipairs({ 'plugins.editor', 'plugins.git', 'plugins.ui' }) do
  vim.list_extend(plugins, require(module))
end

require('lazy').setup(plugins, {
  lockfile = config_dir .. '/lazy-lock.json',
  rocks = { enabled = false },
})

-- lazy.nvim normalizes runtimepath during setup; restore the real source path
-- because ~/.config/nvim contains only the symlinked init.lua.
vim.opt.rtp:prepend(config_dir)

require('config.keymaps').setup()
require('config.terminal').setup()
require('config.lsp').setup()
require('config.doctor').setup()
