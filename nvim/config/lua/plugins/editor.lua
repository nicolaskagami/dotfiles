local project = require('config.project')
local treesitter = require('config.treesitter')

return {
  {
    'nvim-treesitter/nvim-treesitter',
    -- Lazy merges identical repository URLs. The equivalent URL without the
    -- .git suffix deliberately keeps this checkout separate from main below.
    url = 'https://github.com/nvim-treesitter/nvim-treesitter',
    name = 'nvim-treesitter-legacy',
    branch = 'master',
    commit = treesitter.legacy_commit,
    lazy = treesitter.modern,
    build = not treesitter.modern and ':TSUpdate' or nil,
    config = treesitter.setup_legacy,
  },

  {
    'nvim-treesitter/nvim-treesitter',
    name = 'nvim-treesitter-modern',
    branch = 'main',
    commit = treesitter.modern_commit,
    lazy = not treesitter.modern,
    build = treesitter.modern and ':TSUpdate' or nil,
    config = treesitter.setup_modern,
  },

  {
    'nvim-telescope/telescope.nvim',
    version = '^0.2.0',
    dependencies = {
      'nvim-lua/plenary.nvim',
      'nvim-telescope/telescope-ui-select.nvim',
      {
        'nvim-telescope/telescope-fzf-native.nvim',
        build = (vim.uv or vim.loop).os_uname().sysname == 'SunOS' and 'gmake' or 'make',
      },
    },
    config = function()
      local telescope = require('telescope')
      telescope.setup({
        defaults = {
          layout_strategy = 'flex',
          sorting_strategy = 'ascending',
          layout_config = { prompt_position = 'top' },
          preview = {
            check_mime_type = false,
            filesize_limit = 5,
          },
        },
        pickers = {
          lsp_references = { show_line = false },
          lsp_implementations = { show_line = false },
          lsp_type_definitions = { show_line = false },
          lsp_definitions = { show_line = false },
        },
        extensions = {
          ['ui-select'] = { require('telescope.themes').get_dropdown({}) },
        },
      })
      pcall(telescope.load_extension, 'fzf')
      telescope.load_extension('ui-select')

      local b = require('telescope.builtin')
      local map = vim.keymap.set
      local function at_root(picker)
        return function() picker({ cwd = project.root() }) end
      end
      local function visual_text()
        local start = vim.fn.getpos('v')
        local finish = vim.fn.getpos('.')
        return table.concat(vim.fn.getregion(start, finish, { type = vim.fn.mode() }), '\n')
      end

      map('n', '<leader><space>', at_root(b.find_files), { desc = 'Find files (project)' })
      map('n', '<leader>ff', at_root(b.find_files), { desc = 'Find files (project)' })
      map('n', '<leader>fF', b.find_files, { desc = 'Find files (cwd)' })
      map('n', '<leader>fi', at_root(b.git_files), { desc = 'Find Git files' })
      map('n', '<leader>fg', at_root(b.live_grep), { desc = 'Live grep (project)' })
      map('n', '<leader>fG', b.live_grep, { desc = 'Live grep (cwd)' })
      map('n', '<leader>/', at_root(b.live_grep), { desc = 'Live grep (project)' })
      map('n', '<leader>fw', function()
        b.grep_string({ cwd = project.root() })
      end, { desc = 'Grep word under cursor (project)' })
      map('x', '<leader>fw', function()
        b.grep_string({ cwd = project.root(), search = visual_text() })
      end, { desc = 'Grep selection' })
      map('n', '<leader>fb', b.buffers, { desc = 'Buffers' })
      map('n', '<leader>fh', b.help_tags, { desc = 'Help' })
      map('n', '<leader>fr', b.oldfiles, { desc = 'Recent files' })
      map('n', '<leader>fd', b.diagnostics, { desc = 'Diagnostics' })
      map('n', '<leader>fD', function() b.diagnostics({ bufnr = 0 }) end,
        { desc = 'Buffer diagnostics' })
      map('n', '<leader>fs', b.lsp_document_symbols, { desc = 'Document symbols' })
      map('n', '<leader>fS', b.lsp_dynamic_workspace_symbols, { desc = 'Workspace symbols' })
      map('n', '<leader>gs', b.git_status, { desc = 'Git status (picker)' })
      map('n', '<leader>gc', b.git_commits, { desc = 'Git commits' })
      map('n', '<leader>sb', b.current_buffer_fuzzy_find, { desc = 'Search current buffer' })
      map('n', '<leader>sB', function() b.live_grep({ grep_open_files = true }) end,
        { desc = 'Search open buffers' })
      map('n', '<leader>sR', b.resume, { desc = 'Resume last picker' })
      map('n', '<leader>sC', b.commands, { desc = 'Commands' })
      map('n', '<leader>sk', b.keymaps, { desc = 'Keymaps' })
      map('n', '<leader>sm', b.marks, { desc = 'Marks' })
      map('n', '<leader>sj', b.jumplist, { desc = 'Jump list' })
      map('n', '<leader>s"', b.registers, { desc = 'Registers' })
      map('n', '<leader>s/', b.search_history, { desc = 'Search history' })
      map('n', '<leader>sc', b.command_history, { desc = 'Command history' })
      map('n', '<leader>sM', b.man_pages, { desc = 'Man pages' })
    end,
  },

  {
    'MagicDuck/grug-far.nvim',
    cmd = 'GrugFar',
    opts = { headerMaxWidth = 80 },
    keys = {
      { '<leader>sr', '<cmd>GrugFar<cr>', desc = 'Search and replace (project)' },
      {
        '<leader>sr',
        function() require('grug-far').open({ visualSelectionUsage = 'operate-within-range' }) end,
        mode = 'x',
        desc = 'Replace in selection',
      },
    },
  },

  {
    'folke/persistence.nvim',
    event = 'BufReadPre',
    opts = {},
    keys = {
      { '<leader>qs', function() require('persistence').load() end, desc = 'Restore project session' },
      { '<leader>qS', function() require('persistence').select() end, desc = 'Select session' },
      {
        '<leader>ql',
        function() require('persistence').load({ last = true }) end,
        desc = 'Restore last session',
      },
      { '<leader>qd', function() require('persistence').stop() end, desc = 'Do not save this session' },
    },
  },

  { 'kylechui/nvim-surround', version = '^4.0.0', event = 'VeryLazy', opts = {} },
  {
    'windwp/nvim-autopairs',
    event = 'InsertEnter',
    config = function()
      local autopairs = require('nvim-autopairs')
      autopairs.setup({})
      local ok, cmp = pcall(require, 'cmp')
      if ok then
        cmp.event:on('confirm_done', require('nvim-autopairs.completion.cmp').on_confirm_done())
      end
    end,
  },

  {
    'folke/todo-comments.nvim',
    dependencies = { 'nvim-lua/plenary.nvim' },
    opts = {},
    keys = {
      { ']t', function() require('todo-comments').jump_next() end, desc = 'Next TODO comment' },
      { '[t', function() require('todo-comments').jump_prev() end, desc = 'Previous TODO comment' },
      { '<leader>st', '<cmd>TodoTelescope<cr>', desc = 'TODO comments' },
      { '<leader>xt', '<cmd>Trouble todo toggle<cr>', desc = 'TODO panel' },
    },
  },

  {
    'hrsh7th/nvim-cmp',
    dependencies = {
      'hrsh7th/cmp-nvim-lsp',
      'hrsh7th/cmp-buffer',
      'hrsh7th/cmp-path',
      'L3MON4D3/LuaSnip',
      'saadparwaiz1/cmp_luasnip',
      'rafamadriz/friendly-snippets',
    },
    config = function()
      local cmp = require('cmp')
      local luasnip = require('luasnip')
      require('luasnip.loaders.from_vscode').lazy_load()
      cmp.setup({
        snippet = { expand = function(args) luasnip.lsp_expand(args.body) end },
        mapping = cmp.mapping.preset.insert({
          ['<C-Space>'] = cmp.mapping.complete(),
          ['<CR>'] = cmp.mapping.confirm({ select = false }),
          ['<C-b>'] = cmp.mapping.scroll_docs(-4),
          ['<C-f>'] = cmp.mapping.scroll_docs(4),
          ['<Tab>'] = cmp.mapping(function(fallback)
            if cmp.visible() then cmp.select_next_item()
            elseif luasnip.expand_or_jumpable() then luasnip.expand_or_jump()
            else fallback() end
          end, { 'i', 's' }),
          ['<S-Tab>'] = cmp.mapping(function(fallback)
            if cmp.visible() then cmp.select_prev_item()
            elseif luasnip.jumpable(-1) then luasnip.jump(-1)
            else fallback() end
          end, { 'i', 's' }),
        }),
        sources = cmp.config.sources({
          { name = 'nvim_lsp' },
          { name = 'luasnip' },
        }, {
          { name = 'buffer' },
          { name = 'path' },
        }),
      })
    end,
  },

  { 'j-hui/fidget.nvim', opts = {} },

  {
    'folke/flash.nvim',
    event = 'VeryLazy',
    opts = {},
    keys = {
      {
        's',
        mode = { 'n', 'x', 'o' },
        function() require('flash').jump() end,
        desc = 'Flash jump',
      },
      {
        'S',
        mode = { 'n', 'x', 'o' },
        function() require('flash').treesitter() end,
        desc = 'Flash Tree-sitter',
      },
      { 'r', mode = 'o', function() require('flash').remote() end, desc = 'Remote Flash' },
      {
        'R',
        mode = { 'o', 'x' },
        function() require('flash').treesitter_search() end,
        desc = 'Flash Tree-sitter search',
      },
    },
  },

  {
    'gbprod/yanky.nvim',
    event = 'VeryLazy',
    dependencies = { 'nvim-telescope/telescope.nvim' },
    opts = {
      ring = { storage = 'shada' },
      highlight = { timer = 300 },
    },
    config = function(_, opts)
      require('yanky').setup(opts)
      pcall(require('telescope').load_extension, 'yank_history')
    end,
    keys = {
      { '<leader>p', '<cmd>Telescope yank_history<cr>', mode = { 'n', 'x' }, desc = 'Yank history' },
      { 'y', '<Plug>(YankyYank)', mode = { 'n', 'x' }, desc = 'Yank' },
      { 'p', '<Plug>(YankyPutAfter)', mode = { 'n', 'x' }, desc = 'Put after' },
      { 'P', '<Plug>(YankyPutBefore)', mode = { 'n', 'x' }, desc = 'Put before' },
      { 'gp', '<Plug>(YankyGPutAfter)', mode = { 'n', 'x' }, desc = 'Put after; cursor follows' },
      { 'gP', '<Plug>(YankyGPutBefore)', mode = { 'n', 'x' }, desc = 'Put before; cursor follows' },
      { '[y', '<Plug>(YankyPreviousEntry)', desc = 'Previous yank after put' },
      { ']y', '<Plug>(YankyNextEntry)', desc = 'Next yank after put' },
    },
  },
}
