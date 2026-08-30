local M = {}

function M.setup()
  local map = vim.keymap.set
  local project = require('config.project')
  local terminal_bufs = {}

  local function toggle_terminal(scope)
    local terminal_buf = terminal_bufs[scope]
    if terminal_buf and vim.api.nvim_buf_is_valid(terminal_buf) then
      local win = vim.fn.bufwinid(terminal_buf)
      if win ~= -1 then
        vim.api.nvim_win_close(win, true)
        return
      end
    end

    local root = scope == 'cwd' and vim.fn.getcwd() or project.root()
    vim.cmd('botright 12split')
    if terminal_buf and vim.api.nvim_buf_is_valid(terminal_buf) then
      vim.api.nvim_win_set_buf(0, terminal_buf)
    else
      vim.cmd.enew()
      terminal_buf = vim.api.nvim_get_current_buf()
      terminal_bufs[scope] = terminal_buf
      vim.bo[terminal_buf].bufhidden = 'hide'
      vim.b[terminal_buf].terminal_name = scope:gsub('^named:', '')
      vim.fn.jobstart(vim.o.shell, { cwd = root, term = true })
    end
    vim.cmd.startinsert()
  end

  local function toggle_root_terminal() toggle_terminal('root') end
  local function toggle_cwd_terminal() toggle_terminal('cwd') end
  map({ 'n', 't' }, '<C-/>', toggle_root_terminal, { desc = 'Toggle project terminal' })
  map({ 'n', 't' }, '<C-_>', toggle_root_terminal, { desc = 'Toggle project terminal' })
  map('n', '<leader>tt', toggle_root_terminal, { desc = 'Toggle project terminal' })
  map('n', '<leader>tT', toggle_cwd_terminal, { desc = 'Toggle cwd terminal' })
  map('n', '<leader>tn', function()
    vim.ui.input({ prompt = 'Terminal name: ' }, function(name)
      if not name or name == '' then return end
      toggle_terminal('named:' .. name)
    end)
  end, { desc = 'New/toggle named terminal' })
  map('n', '<leader>ts', function()
    local terminals = {}
    for scope, buf in pairs(terminal_bufs) do
      if vim.api.nvim_buf_is_valid(buf) then
        terminals[#terminals + 1] = {
          scope = scope,
          label = scope == 'root' and 'project' or scope:gsub('^named:', ''),
        }
      end
    end
    table.sort(terminals, function(a, b) return a.label < b.label end)
    if #terminals == 0 then
      vim.notify('No terminal buffers yet')
      return
    end
    vim.ui.select(terminals, {
      prompt = 'Terminals',
      format_item = function(item) return item.label end,
    }, function(item)
      if not item then return end
      local win = vim.fn.bufwinid(terminal_bufs[item.scope])
      if win ~= -1 then vim.api.nvim_set_current_win(win) else toggle_terminal(item.scope) end
    end)
  end, { desc = 'Select terminal' })

  map('t', '<C-h>', '<C-\\><C-n><C-w>h', { desc = 'Window left' })
  map('t', '<C-j>', '<C-\\><C-n><C-w>j', { desc = 'Window down' })
  map('t', '<C-k>', '<C-\\><C-n><C-w>k', { desc = 'Window up' })
  map('t', '<C-l>', '<C-\\><C-n><C-w>l', { desc = 'Window right' })
end

return M
