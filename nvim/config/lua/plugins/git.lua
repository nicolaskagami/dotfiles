return {
  {
    'lewis6991/gitsigns.nvim',
    config = function()
      require('gitsigns').setup({
        signs = {
          add = { text = '┃' },
          change = { text = '┃' },
          delete = { text = '▁' },
          topdelete = { text = '▔' },
          changedelete = { text = '~' },
        },
        signs_staged_enable = true,
        current_line_blame = true,
        current_line_blame_opts = {
          virt_text_pos = 'eol_right_align',
          delay = 500,
          ignore_whitespace = true,
        },
        current_line_blame_formatter = '<author>, <author_time:%R> • <summary>',
        on_attach = function(bufnr)
          local gs = require('gitsigns')
          local function map(mode, lhs, rhs, desc)
            vim.keymap.set(mode, lhs, rhs, { buffer = bufnr, desc = desc })
          end

          map('n', ']c', function()
            if vim.wo.diff then vim.cmd.normal({ ']c', bang = true })
            else gs.nav_hunk('next') end
          end, 'Next hunk')
          map('n', '[c', function()
            if vim.wo.diff then vim.cmd.normal({ '[c', bang = true })
            else gs.nav_hunk('prev') end
          end, 'Prev hunk')
          map('n', '<leader>hs', gs.stage_hunk, 'Stage hunk (again = unstage)')
          map('n', '<leader>hr', gs.reset_hunk, 'Reset hunk')
          map('v', '<leader>hs', function()
            gs.stage_hunk({ vim.fn.line('.'), vim.fn.line('v') })
          end, 'Stage selected lines')
          map('v', '<leader>hr', function()
            gs.reset_hunk({ vim.fn.line('.'), vim.fn.line('v') })
          end, 'Reset selected lines')
          map('n', '<leader>hS', gs.stage_buffer, 'Stage buffer')
          map('n', '<leader>hR', gs.reset_buffer, 'Reset buffer')
          map('n', '<leader>hp', gs.preview_hunk, 'Preview hunk')
          map('n', '<leader>hi', gs.preview_hunk_inline, 'Preview hunk inline')
          map('n', '<leader>hd', gs.diffthis, 'Diff against index')
          map('n', '<leader>hD', function() gs.diffthis('~') end, 'Diff against HEAD~')
          map('n', '<leader>hb', gs.toggle_current_line_blame, 'Toggle line blame')
          map('n', '<leader>hq', gs.setqflist, 'Hunks -> quickfix')
          map({ 'o', 'x' }, 'ih', gs.select_hunk, 'Select hunk')
        end,
      })
    end,
  },

  {
    'tpope/vim-fugitive',
    config = function()
      vim.keymap.set('n', '<leader>gg', '<cmd>Git<cr>', { desc = 'Git status (fugitive)' })
      vim.keymap.set('n', '<leader>gd', '<cmd>Gdiffsplit<cr>', { desc = 'Diff split vs index' })
      vim.keymap.set('n', '<leader>gb', '<cmd>Git blame<cr>', { desc = 'Git blame' })
    end,
  },

  {
    'sindrets/diffview.nvim',
    cmd = { 'DiffviewOpen', 'DiffviewFileHistory' },
    keys = {
      { '<leader>gv', '<cmd>DiffviewOpen<cr>', desc = 'Diffview' },
      { '<leader>gh', '<cmd>DiffviewFileHistory %<cr>', desc = 'File history' },
    },
  },

  {
    'akinsho/git-conflict.nvim',
    version = '*',
    event = 'BufReadPost',
    opts = {
      default_mappings = {
        ours = 'co',
        theirs = 'ct',
        both = 'cb',
        none = 'c0',
        next = ']x',
        prev = '[x',
      },
      disable_diagnostics = true,
      list_opener = 'copen',
    },
  },
}
