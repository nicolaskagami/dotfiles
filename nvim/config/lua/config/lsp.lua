local M = {}

function M.setup()
  local capabilities = require('cmp_nvim_lsp').default_capabilities()
  require('config.rust').setup(capabilities)

  -- Track progress per client. Navigation in one buffer should not wait for an
  -- unrelated server, and stale progress from an exited client is ignored.
  local progress = {}
  local progress_group = vim.api.nvim_create_augroup('config-lsp-progress', { clear = true })
  vim.api.nvim_create_autocmd('LspProgress', {
    group = progress_group,
    callback = function(ev)
      local client_progress = progress[ev.data.client_id] or {}
      progress[ev.data.client_id] = client_progress
      local token = tostring(ev.data.params.token)
      if ev.data.params.value.kind == 'end' then
        client_progress[token] = nil
      else
        client_progress[token] = true
      end
    end,
  })

  local function buffer_busy(bufnr)
    for _, client in ipairs(vim.lsp.get_clients({ bufnr = bufnr })) do
      if progress[client.id] and next(progress[client.id]) then return true end
    end
    return false
  end

  local function when_ready(fn, bufnr)
    return function()
      if not buffer_busy(bufnr) then return fn() end
      vim.notify('Language server is indexing — will search when it settles…', vim.log.levels.INFO)
      local timer = assert((vim.uv or vim.loop).new_timer())
      local waited = 0
      timer:start(250, 250, vim.schedule_wrap(function()
        waited = waited + 250
        if not vim.api.nvim_buf_is_valid(bufnr) or not buffer_busy(bufnr) or waited >= 60000 then
          timer:stop()
          timer:close()
          if vim.api.nvim_buf_is_valid(bufnr) then fn() end
        end
      end))
    end
  end

  local function clients_for_buffer()
    return vim.lsp.get_clients({ bufnr = 0 })
  end

  vim.api.nvim_create_user_command('LspInfo', function()
    local clients = clients_for_buffer()
    if #clients == 0 then
      vim.notify('No LSP client attached to this buffer')
      return
    end
    local lines = {}
    for _, client in ipairs(clients) do
      local cmd = client.config.cmd
      if type(cmd) == 'table' then cmd = table.concat(cmd, ' ') end
      lines[#lines + 1] = ('%s [%d]\n  root: %s\n  cmd: %s'):format(
        client.name, client.id, client.config.root_dir or '(none)', cmd or '(none)')
    end
    vim.notify(table.concat(lines, '\n'), vim.log.levels.INFO, { title = 'LSP clients' })
  end, { desc = 'Show attached LSP clients', force = true })

  vim.api.nvim_create_user_command('LspStop', function()
    local clients = clients_for_buffer()
    for _, client in ipairs(clients) do client:stop() end
    vim.notify(('Stopped %d LSP client(s)'):format(#clients))
  end, { desc = 'Stop LSP clients attached to this buffer', force = true })

  vim.api.nvim_create_user_command('LspRestart', function()
    local restarts = {}
    for _, client in ipairs(clients_for_buffer()) do
      local buffers = {}
      for bufnr in pairs(client.attached_buffers or {}) do buffers[#buffers + 1] = bufnr end
      restarts[#restarts + 1] = { config = vim.deepcopy(client.config), buffers = buffers }
      client:stop(true)
    end
    vim.defer_fn(function()
      for _, restart in ipairs(restarts) do
        for _, bufnr in ipairs(restart.buffers) do
          if vim.api.nvim_buf_is_valid(bufnr) then
            vim.lsp.start(restart.config, { bufnr = bufnr })
          end
        end
      end
      vim.notify(('Restarted %d LSP client(s)'):format(#restarts))
    end, 100)
  end, { desc = 'Restart LSP clients attached to this buffer', force = true })

  vim.api.nvim_create_user_command('LspLog', function()
    vim.cmd.edit(vim.fn.fnameescape(vim.lsp.log.get_filename()))
  end, { desc = 'Open the Neovim LSP log', force = true })

  vim.keymap.set('n', '<leader>li', '<cmd>LspInfo<cr>', { desc = 'LSP information' })
  vim.keymap.set('n', '<leader>lr', '<cmd>LspRestart<cr>', { desc = 'Restart LSP' })
  vim.keymap.set('n', '<leader>ls', '<cmd>LspStop<cr>', { desc = 'Stop LSP' })
  vim.keymap.set('n', '<leader>ll', '<cmd>LspLog<cr>', { desc = 'LSP log' })

  local attach_group = vim.api.nvim_create_augroup('config-lsp-attach', { clear = true })
  vim.api.nvim_create_autocmd('LspAttach', {
    group = attach_group,
    callback = function(ev)
      local function map(lhs, rhs, desc)
        vim.keymap.set('n', lhs, rhs, { buffer = ev.buf, desc = desc })
      end
      local tb = require('telescope.builtin')

      map('gD', vim.lsp.buf.declaration, 'Go to declaration')
      map('grr', when_ready(tb.lsp_references, ev.buf), 'References / usages (telescope)')
      map('gri', when_ready(tb.lsp_implementations, ev.buf), 'Implementations (telescope)')
      map('grt', when_ready(tb.lsp_type_definitions, ev.buf), 'Type definitions (telescope)')
      map('gd', when_ready(vim.lsp.buf.definition, ev.buf), 'Go to definition')
      map('grn', vim.lsp.buf.rename, 'Rename symbol')
      map('gra', vim.lsp.buf.code_action, 'Code action')

      -- Zed Vim aliases retained alongside Neovim's gr* vocabulary.
      map('gy', when_ready(tb.lsp_type_definitions, ev.buf), 'Type definitions (Zed key)')
      map('gI', when_ready(tb.lsp_implementations, ev.buf), 'Implementations (Zed key)')
      map('gA', when_ready(tb.lsp_references, ev.buf), 'References / usages (Zed key)')
      map('cd', vim.lsp.buf.rename, 'Rename symbol (Zed key)')
      map('g.', vim.lsp.buf.code_action, 'Code action (Zed key)')
      map('gh', vim.diagnostic.open_float, 'Line diagnostics (Zed key)')
      map('gs', tb.lsp_document_symbols, 'Document symbols (Zed key)')
      map('gS', tb.lsp_dynamic_workspace_symbols, 'Workspace symbols (Zed key)')
      map('gai', vim.lsp.buf.incoming_calls, 'Incoming calls')
      map('gao', vim.lsp.buf.outgoing_calls, 'Outgoing calls')
      map('gK', vim.lsp.buf.signature_help, 'Signature help')
      vim.keymap.set('i', '<C-k>', vim.lsp.buf.signature_help,
        { buffer = ev.buf, desc = 'Signature help' })
      map('<leader>cA', function()
        vim.lsp.buf.code_action({ context = { only = { 'source' } } })
      end, 'Source actions')
      map('<leader>cc', vim.lsp.codelens.run, 'Run code lens')
      map('<leader>cC', vim.lsp.codelens.refresh, 'Refresh code lenses')
      map('<C-w>gd', function()
        vim.cmd.vsplit()
        when_ready(vim.lsp.buf.definition, ev.buf)()
      end, 'Definition in vertical split')
      map('<C-w>gD', function()
        vim.cmd.split()
        when_ready(vim.lsp.buf.definition, ev.buf)()
      end, 'Definition in horizontal split')
      map('<leader>lf', function() vim.lsp.buf.format({ async = true }) end, 'Format')
      map('<leader>lh', function()
        vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = ev.buf }),
          { bufnr = ev.buf })
      end, 'Toggle inlay hints')

      local client = vim.lsp.get_client_by_id(ev.data.client_id)
      if not client or not client:supports_method('textDocument/documentHighlight') then return end

      local highlight_group = vim.api.nvim_create_augroup('config-lsp-highlight-' .. ev.buf,
        { clear = true })
      vim.api.nvim_create_autocmd({ 'CursorHold', 'CursorHoldI' }, {
        group = highlight_group,
        buffer = ev.buf,
        callback = vim.lsp.buf.document_highlight,
      })
      vim.api.nvim_create_autocmd({ 'CursorMoved', 'InsertEnter', 'BufLeave' }, {
        group = highlight_group,
        buffer = ev.buf,
        callback = vim.lsp.buf.clear_references,
      })

      local reference_ns = vim.api.nvim_create_namespace('nvim.lsp.references')
      local function jump_reference(forward, requested)
        local marks = vim.api.nvim_buf_get_extmarks(ev.buf, reference_ns, 0, -1, {})
        if #marks == 0 then
          if requested then
            vim.notify('No highlighted references')
            return
          end
          vim.lsp.buf.document_highlight()
          vim.defer_fn(function() jump_reference(forward, true) end, 200)
          return
        end
        local cursor = vim.api.nvim_win_get_cursor(0)
        local row, col = cursor[1] - 1, cursor[2]
        local target
        if forward then
          for _, mark in ipairs(marks) do
            if mark[2] > row or (mark[2] == row and mark[3] > col) then target = mark break end
          end
          target = target or marks[1]
        else
          for i = #marks, 1, -1 do
            local mark = marks[i]
            if mark[2] < row or (mark[2] == row and mark[3] < col) then target = mark break end
          end
          target = target or marks[#marks]
        end
        vim.api.nvim_win_set_cursor(0, { target[2] + 1, target[3] })
      end
      map(']]', function() jump_reference(true) end, 'Next highlighted reference')
      map('[[', function() jump_reference(false) end, 'Previous highlighted reference')
    end,
  })
end

return M
