local M = {}

function M.setup()
  local map = vim.keymap.set
  local project = require('config.project')

  ---------------------------------------------------------------------------
  -- Diagnostics
  ---------------------------------------------------------------------------
  vim.diagnostic.config({
    severity_sort = true,
    virtual_text = { current_line = false },
    float = { border = 'rounded', source = true },
    signs = {
      text = {
        [vim.diagnostic.severity.ERROR] = '✘',
        [vim.diagnostic.severity.WARN] = '▲',
        [vim.diagnostic.severity.HINT] = '⚑',
        [vim.diagnostic.severity.INFO] = '»',
      },
    },
  })
  map('n', '<leader>e', vim.diagnostic.open_float, { desc = 'Line diagnostics' })
  map('n', '<leader>q', vim.diagnostic.setloclist, { desc = 'Diagnostics -> loclist' })

  local function diagnostic_jump(count, severity)
    return function()
      vim.diagnostic.jump({ count = count, severity = severity, float = true })
    end
  end
  map('n', ']d', diagnostic_jump(1), { desc = 'Next diagnostic' })
  map('n', '[d', diagnostic_jump(-1), { desc = 'Previous diagnostic' })
  map('n', ']e', diagnostic_jump(1, vim.diagnostic.severity.ERROR), { desc = 'Next error' })
  map('n', '[e', diagnostic_jump(-1, vim.diagnostic.severity.ERROR), { desc = 'Previous error' })
  map('n', ']w', diagnostic_jump(1, vim.diagnostic.severity.WARN), { desc = 'Next warning' })
  map('n', '[w', diagnostic_jump(-1, vim.diagnostic.severity.WARN), { desc = 'Previous warning' })
  map('n', '<leader>ud', function()
    vim.diagnostic.enable(not vim.diagnostic.is_enabled({ bufnr = 0 }), { bufnr = 0 })
  end, { desc = 'Toggle buffer diagnostics' })

  ---------------------------------------------------------------------------
  -- Editing and files
  ---------------------------------------------------------------------------
  map('n', '<Esc>', '<cmd>nohlsearch<cr>', { desc = 'Clear search highlight' })
  map({ 'n', 'i', 'x' }, '<C-s>', '<cmd>update<cr>', { desc = 'Save file' })
  map('n', '<leader>fn', '<cmd>enew<cr>', { desc = 'New file' })
  map('n', '<leader>fy', function()
    local path = vim.fn.expand('%:p')
    vim.fn.setreg('+', path)
    vim.fn.setreg('"', path)
    vim.notify(path == '' and 'No file path' or ('Copied: ' .. path))
  end, { desc = 'Copy absolute file path' })
  map('x', '<', '<gv', { desc = 'Indent left and reselect' })
  map('x', '>', '>gv', { desc = 'Indent right and reselect' })
  map('n', '<M-j>', '<cmd>move .+1<cr>==', { desc = 'Move line down' })
  map('n', '<M-k>', '<cmd>move .-2<cr>==', { desc = 'Move line up' })
  map('x', '<M-j>', ":move '>+1<cr>gv=gv", { desc = 'Move selection down' })
  map('x', '<M-k>', ":move '<-2<cr>gv=gv", { desc = 'Move selection up' })

  ---------------------------------------------------------------------------
  -- Buffers, windows, and tab layouts
  ---------------------------------------------------------------------------
  map('n', '<S-h>', '<cmd>bprevious<cr>', { desc = 'Previous buffer' })
  map('n', '<S-l>', '<cmd>bnext<cr>', { desc = 'Next buffer' })
  map('n', '[b', '<cmd>bprevious<cr>', { desc = 'Previous buffer' })
  map('n', ']b', '<cmd>bnext<cr>', { desc = 'Next buffer' })
  map('n', '<leader>bb', '<cmd>buffer #<cr>', { desc = 'Alternate buffer' })
  map('n', '<leader>bd', '<cmd>bdelete<cr>', { desc = 'Delete buffer' })

  local function delete_buffers(predicate)
    local current = vim.api.nvim_get_current_buf()
    local skipped = 0
    for _, buf in ipairs(vim.api.nvim_list_bufs()) do
      if buf ~= current and vim.api.nvim_buf_is_loaded(buf) and vim.bo[buf].buflisted
          and predicate(buf) then
        if vim.bo[buf].modified then
          skipped = skipped + 1
        else
          vim.api.nvim_buf_delete(buf, {})
        end
      end
    end
    if skipped > 0 then vim.notify(('Kept %d modified buffer(s)'):format(skipped)) end
  end
  map('n', '<leader>bo', function() delete_buffers(function() return true end) end,
    { desc = 'Delete other buffers' })
  map('n', '<leader>bi', function()
    delete_buffers(function(buf) return vim.fn.bufwinid(buf) == -1 end)
  end, { desc = 'Delete hidden buffers' })

  map('n', '<C-h>', '<C-w>h', { desc = 'Window left' })
  map('n', '<C-j>', '<C-w>j', { desc = 'Window down' })
  map('n', '<C-k>', '<C-w>k', { desc = 'Window up' })
  map('n', '<C-l>', '<C-w>l', { desc = 'Window right' })
  map('n', '<C-Up>', '<cmd>resize +2<cr>', { desc = 'Increase window height' })
  map('n', '<C-Down>', '<cmd>resize -2<cr>', { desc = 'Decrease window height' })
  map('n', '<C-Left>', '<cmd>vertical resize -2<cr>', { desc = 'Decrease window width' })
  map('n', '<C-Right>', '<cmd>vertical resize +2<cr>', { desc = 'Increase window width' })
  map('n', '<leader>-', '<cmd>split<cr>', { desc = 'Split below' })
  map('n', '<leader>|', '<cmd>vsplit<cr>', { desc = 'Split right' })
  map('n', '<leader>wd', '<cmd>close<cr>', { desc = 'Close window' })
  map('n', '<leader>wm', function()
    vim.t.window_maximized = not vim.t.window_maximized
    if vim.t.window_maximized then
      vim.cmd('wincmd _')
      vim.cmd('wincmd |')
    else
      vim.cmd('wincmd =')
    end
  end, { desc = 'Toggle maximize window' })

  map('n', '<leader><tab><tab>', '<cmd>tabnew<cr>', { desc = 'New tab layout' })
  map('n', '<leader><tab>d', '<cmd>tabclose<cr>', { desc = 'Close tab layout' })
  map('n', '<leader><tab>]', '<cmd>tabnext<cr>', { desc = 'Next tab layout' })
  map('n', '<leader><tab>[', '<cmd>tabprevious<cr>', { desc = 'Previous tab layout' })
  map('n', '<leader><tab>f', '<cmd>tabfirst<cr>', { desc = 'First tab layout' })
  map('n', '<leader><tab>l', '<cmd>tablast<cr>', { desc = 'Last tab layout' })

  ---------------------------------------------------------------------------
  -- Toggles, sessions, and scratch files
  ---------------------------------------------------------------------------
  map('n', '<leader>uw', function() vim.wo.wrap = not vim.wo.wrap end,
    { desc = 'Toggle line wrap' })
  map('n', '<leader>us', function() vim.wo.spell = not vim.wo.spell end,
    { desc = 'Toggle spelling' })
  map('n', '<leader>un', function()
    vim.wo.number = not vim.wo.number
    vim.wo.relativenumber = vim.wo.number and not vim.wo.relativenumber
  end, { desc = 'Toggle line numbers' })

  map('n', '<leader>fp', function()
    require('lazy').load({ plugins = { 'persistence.nvim' } })
    require('persistence').select()
  end, { desc = 'Recent projects/sessions' })

  local scratch_dir = vim.fn.stdpath('data') .. '/scratch'
  local function open_scratch(name)
    vim.fn.mkdir(scratch_dir, 'p')
    vim.cmd.edit(vim.fn.fnameescape(scratch_dir .. '/' .. name .. '.md'))
  end
  local function project_scratch_name()
    local root = project.root()
    local base = vim.fn.fnamemodify(root, ':t'):gsub('[^%w_.-]', '-')
    return base .. '-' .. vim.fn.sha256(root):sub(1, 8)
  end
  map('n', '<leader>.', function() open_scratch(project_scratch_name()) end,
    { desc = 'Project scratch' })
  map('n', '<leader>S', function()
    vim.fn.mkdir(scratch_dir, 'p')
    require('telescope.builtin').find_files({ cwd = scratch_dir, prompt_title = 'Scratch buffers' })
  end, { desc = 'Select scratch' })
  map('n', '<leader>sN', function()
    vim.ui.input({ prompt = 'Scratch name: ' }, function(name)
      if not name or name == '' then return end
      open_scratch(name:gsub('[^%w_.-]', '-'))
    end)
  end, { desc = 'New named scratch' })

  vim.api.nvim_create_user_command('ConfigHealth', function()
    vim.cmd('checkhealth lazy vim.lsp nvim-treesitter')
  end, { desc = 'Check this Neovim configuration', force = true })
  vim.api.nvim_create_user_command('ConfigProfile', function()
    vim.cmd('Lazy profile')
  end, { desc = 'Profile plugin startup', force = true })
  map('n', '<leader>uc', '<cmd>ConfigHealth<cr>', { desc = 'Configuration health' })
  map('n', '<leader>up', '<cmd>ConfigProfile<cr>', { desc = 'Startup profile' })

  local yank_group = vim.api.nvim_create_augroup('config-yank-highlight', { clear = true })
  vim.api.nvim_create_autocmd('TextYankPost', {
    group = yank_group,
    callback = function()
      if vim.hl then vim.hl.on_yank() else vim.highlight.on_yank() end
    end,
  })
end

return M
