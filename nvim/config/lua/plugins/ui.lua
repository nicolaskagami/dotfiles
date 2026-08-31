local project = require('config.project')

return {
  {
    'rebelot/kanagawa.nvim',
    priority = 1000,
    config = function() vim.cmd.colorscheme('kanagawa') end,
  },

  {
    'folke/which-key.nvim',
    event = 'VeryLazy',
    opts = {
      preset = 'modern',
      icons = { mappings = false },
      spec = {
        { '<leader>b', group = 'buffer' },
        { '<leader><tab>', group = 'tabs' },
        { '<leader>c', group = 'code' },
        { '<leader>f', group = 'find/files' },
        { '<leader>g', group = 'git' },
        { '<leader>h', group = 'hunks' },
        { '<leader>l', group = 'lsp' },
        { '<leader>m', group = 'markdown' },
        { '<leader>q', group = 'session/quit' },
        { '<leader>s', group = 'search' },
        { '<leader>t', group = 'terminal' },
        { '<leader>u', group = 'toggle' },
        { '<leader>w', group = 'window' },
        { '<leader>x', group = 'diagnostics' },
      },
    },
    keys = {
      {
        '<leader>?',
        function() require('which-key').show({ global = false }) end,
        desc = 'Buffer-local keymaps',
      },
    },
  },

  {
    'nvim-neo-tree/neo-tree.nvim',
    branch = 'v3.x',
    cmd = 'Neotree',
    dependencies = {
      'nvim-lua/plenary.nvim',
      'MunifTanjim/nui.nvim',
      'nvim-tree/nvim-web-devicons',
    },
    opts = {
      close_if_last_window = true,
      filesystem = {
        bind_to_cwd = false,
        follow_current_file = { enabled = true },
        use_libuv_file_watcher = true,
      },
      window = { width = 36 },
    },
    keys = {
      {
        '<leader>fe',
        function()
          require('neo-tree.command').execute({ toggle = true, reveal = true, dir = project.root() })
        end,
        desc = 'Explorer (project)',
      },
      {
        '<leader>fE',
        function()
          require('neo-tree.command').execute({ toggle = true, reveal = true, dir = vim.fn.getcwd() })
        end,
        desc = 'Explorer (cwd)',
      },
    },
  },

  {
    'folke/trouble.nvim',
    cmd = 'Trouble',
    opts = {},
    keys = {
      { '<leader>xx', '<cmd>Trouble diagnostics toggle<cr>', desc = 'Diagnostics (project)' },
      {
        '<leader>xX',
        '<cmd>Trouble diagnostics toggle filter.buf=0<cr>',
        desc = 'Diagnostics (buffer)',
      },
      { '<leader>cs', '<cmd>Trouble symbols toggle focus=false<cr>', desc = 'Symbols panel' },
      {
        '<leader>cS',
        '<cmd>Trouble lsp toggle focus=false win.position=right<cr>',
        desc = 'LSP definitions/references',
      },
      { '<leader>xq', '<cmd>Trouble qflist toggle<cr>', desc = 'Quickfix panel' },
      { '<leader>xl', '<cmd>Trouble loclist toggle<cr>', desc = 'Location-list panel' },
    },
  },

  {
    'MeanderingProgrammer/render-markdown.nvim',
    ft = { 'markdown' },
    cmd = 'RenderMarkdown',
    dependencies = { 'nvim-tree/nvim-web-devicons' },
    opts = {
      -- Keep the rendered document visually stable as the cursor moves. Insert
      -- mode still reveals the source, which is much less confusing to edit.
      anti_conceal = { enabled = false },
      pipe_table = {
        preset = 'round',
        cell = 'trimmed',
        padding = 0,
      },
    },
    keys = {
      { '<leader>mt', '<cmd>RenderMarkdown toggle<cr>', desc = 'Toggle Markdown rendering' },
      { '<leader>mp', '<cmd>RenderMarkdown preview<cr>', desc = 'Markdown preview mode' },
    },
  },

  {
    'nvim-lualine/lualine.nvim',
    config = function()
      local os_glyph = ({
        SunOS = '\u{f326}',
        Linux = '\u{f31a}',
        Darwin = '\u{f179}',
        FreeBSD = '\u{f30c}',
      })[(vim.uv or vim.loop).os_uname().sysname] or '\u{f31a}'
      require('lualine').setup({
        options = { section_separators = '', component_separators = '|' },
        sections = {
          lualine_b = { 'branch', 'diff', 'diagnostics' },
          lualine_c = { { 'filename', path = 1 } },
          lualine_x = {
            'encoding',
            { 'fileformat', symbols = { unix = os_glyph, dos = '\u{f17a}', mac = '\u{f179}' } },
            'filetype',
          },
        },
      })
    end,
  },

  {
    'akinsho/bufferline.nvim',
    version = '*',
    event = 'VeryLazy',
    dependencies = { 'nvim-tree/nvim-web-devicons' },
    opts = {
      options = {
        diagnostics = 'nvim_lsp',
        always_show_bufferline = false,
        offsets = { { filetype = 'neo-tree', text = 'Explorer', separator = true } },
      },
    },
    keys = {
      { '<leader>bp', '<cmd>BufferLineTogglePin<cr>', desc = 'Pin/unpin buffer' },
      { '[B', '<cmd>BufferLineMovePrev<cr>', desc = 'Move buffer left' },
      { ']B', '<cmd>BufferLineMoveNext<cr>', desc = 'Move buffer right' },
    },
  },

  {
    'folke/zen-mode.nvim',
    cmd = 'ZenMode',
    opts = {
      window = {
        width = 100,
        options = { number = true, relativenumber = true },
      },
    },
    keys = { { '<leader>uz', '<cmd>ZenMode<cr>', desc = 'Toggle Zen mode' } },
  },
}
