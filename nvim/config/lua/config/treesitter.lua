local M = {}

M.modern = vim.fn.has('nvim-0.12') == 1
M.legacy_commit = 'cf12346a3414fa1b06af75c79faebe7f76df080a'
M.modern_commit = '857651fce37eba032ebe28f3a206283cdc65c45a'
M.languages = {
  'rust', 'toml', 'lua', 'vim', 'vimdoc', 'markdown', 'markdown_inline', 'c',
}

local filetypes = { 'rust', 'toml', 'lua', 'vim', 'help', 'markdown', 'c' }

function M.setup_legacy()
  require('nvim-treesitter.install').compilers = { 'gcc', 'cc' }
  require('nvim-treesitter.install').prefer_git = true
  require('nvim-treesitter.configs').setup({
    ensure_installed = M.languages,
    highlight = { enable = true },
    indent = { enable = true },
    incremental_selection = {
      enable = true,
      keymaps = {
        init_selection = '<C-Space>',
        node_incremental = '<C-Space>',
        node_decremental = '<BS>',
      },
    },
  })
end

function M.setup_modern()
  local treesitter = require('nvim-treesitter')
  -- The rewritten plugin ships its own queries. Keep those and its parsers
  -- away from 0.11's legacy runtime when both versions share stdpath('data').
  treesitter.setup({
    install_dir = vim.fs.joinpath(vim.fn.stdpath('data'), 'treesitter-0.12'),
  })
  treesitter.install(M.languages)

  local group = vim.api.nvim_create_augroup('config-treesitter', { clear = true })
  vim.api.nvim_create_autocmd('FileType', {
    group = group,
    pattern = filetypes,
    callback = function(ev)
      if not pcall(vim.treesitter.start, ev.buf) then return end

      local lang = vim.treesitter.language.get_lang(vim.bo[ev.buf].filetype)
      local query_ok, indent_query = false, nil
      if lang then
        query_ok, indent_query = pcall(vim.treesitter.query.get, lang, 'indents')
      end
      if query_ok and indent_query then
        vim.bo[ev.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
      end

      local function select(target)
        return function() vim.treesitter.select(target, vim.v.count1) end
      end
      vim.keymap.set('n', '<C-Space>', select('parent'), {
        buffer = ev.buf,
        desc = 'Start Tree-sitter selection',
      })
      vim.keymap.set('x', '<C-Space>', select('parent'), {
        buffer = ev.buf,
        desc = 'Grow Tree-sitter selection',
      })
      vim.keymap.set('x', '<BS>', select('child'), {
        buffer = ev.buf,
        desc = 'Shrink Tree-sitter selection',
      })
    end,
  })
end

return M
