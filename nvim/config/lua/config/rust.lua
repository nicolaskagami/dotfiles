local M = {}

function M.setup(capabilities)
  local language = require('config.languages').rust_analyzer
  local project = require('config.project')
  local library = require('config.rust_library')
  library.setup()
  local probes = {}

  local function command_output(result)
    local output = vim.trim((result.stderr or '') .. '\n' .. (result.stdout or ''))
    return output ~= '' and output or ('process exited with code ' .. tostring(result.code))
  end

  local function notify_missing(detail)
    vim.notify(
      'rust-analyzer is unavailable for this project toolchain.\n'
        .. ('Run :%s to install it with rustup.\n\n'):format(language.install_command)
        .. detail,
      vim.log.levels.WARN,
      { title = 'Rust tooling' }
    )
  end

  local function check_analyzer(root, callback)
    local probe = probes[root]
    if probe then
      if probe.status == 'checking' then
        if callback then probe.callbacks[#probe.callbacks + 1] = callback end
      elseif callback then
        vim.schedule(function() callback(probe.status == 'available') end)
      end
      return
    end

    probe = { status = 'checking', callbacks = {} }
    if callback then probe.callbacks[1] = callback end
    probes[root] = probe
    vim.system({ language.executable, '--version' }, { cwd = root, text = true }, function(result)
      vim.schedule(function()
        local available = result.code == 0
        probe.status = available and 'available' or 'missing'
        if not available then notify_missing(command_output(result)) end
        local callbacks = probe.callbacks
        probe.callbacks = {}
        for _, queued in ipairs(callbacks) do queued(available) end
      end)
    end)
  end

  local rust_analyzer = {
    cmd = vim.deepcopy(language.cmd),
    filetypes = vim.deepcopy(language.filetypes),
    capabilities = capabilities,
    settings = vim.deepcopy(language.settings),
  }

  -- Project-local config may replace cmd with a project-specific wrapper. Only
  -- apply the rustup proxy check to our ordinary `rust-analyzer` command.
  local function uses_standard_command()
    local resolved = vim.lsp.config['rust_analyzer']
    local cmd = resolved and resolved.cmd
    return type(cmd) == 'table' and cmd[1] == language.executable
  end

  rust_analyzer.root_dir = function(bufnr, on_dir)
    if library.attach(bufnr) then return end
    local root = project.rust_root(bufnr, language.root_markers)
    if not uses_standard_command() then
      on_dir(root)
      return
    end
    check_analyzer(root, function(available)
      if available then on_dir(root) end
    end)
  end
  vim.lsp.config('rust_analyzer', rust_analyzer)
  vim.lsp.enable('rust_analyzer')

  -- Native LSP validates cmd[1] before resolving root_dir, so report a wholly
  -- absent standard executable from a separate FileType hook.
  local missing_group = vim.api.nvim_create_augroup('config-rust-missing', { clear = true })
  vim.api.nvim_create_autocmd('FileType', {
    group = missing_group,
    pattern = 'rust',
    callback = function(ev)
      if library.contains(vim.api.nvim_buf_get_name(ev.buf)) then return end
      if not uses_standard_command() or vim.fn.executable(language.executable) == 1 then return end
      local root = project.rust_root(ev.buf, language.root_markers)
      if probes[root] then return end
      probes[root] = { status = 'missing', callbacks = {} }
      notify_missing('rust-analyzer is not on PATH')
    end,
  })

  local installing = false
  vim.api.nvim_create_user_command(language.install_command, function()
    if installing then
      vim.notify('rust-analyzer installation is already running')
      return
    end
    if vim.fn.executable('rustup') == 0 then
      vim.notify('rustup is not on PATH; install rust-analyzer with the system package manager',
        vim.log.levels.ERROR, { title = 'Rust tooling' })
      return
    end

    local root = project.rust_root(nil, language.root_markers)
    installing = true
    vim.notify('Installing the rust-analyzer component…', vim.log.levels.INFO,
      { title = 'Rust tooling' })
    vim.system(
      { 'rustup', 'component', 'add', 'rust-analyzer' },
      { cwd = root, text = true },
      function(result)
        vim.schedule(function()
          installing = false
          if result.code ~= 0 then
            probes[root] = nil
            vim.notify('Could not install rust-analyzer:\n' .. command_output(result),
              vim.log.levels.ERROR, { title = 'Rust tooling' })
            return
          end

          probes[root] = nil
          check_analyzer(root, function(available)
            if not available then return end
            vim.notify('rust-analyzer installed; starting it for open Rust buffers',
              vim.log.levels.INFO, { title = 'Rust tooling' })
            vim.lsp.enable('rust_analyzer', false)
            vim.lsp.enable('rust_analyzer')
          end)
        end)
      end
    )
  end, { desc = 'Install rust-analyzer with rustup', force = true })
  vim.keymap.set('n', '<leader>lI', '<cmd>' .. language.install_command .. '<cr>',
    { desc = 'Install rust-analyzer' })

  -- Reattaching an LSP must replace, not accumulate, format-on-save hooks.
  local attach_group = vim.api.nvim_create_augroup('config-rust-format-attach', { clear = true })
  local save_group = vim.api.nvim_create_augroup('config-rust-format-save', { clear = true })
  vim.api.nvim_create_autocmd('LspAttach', {
    group = attach_group,
    callback = function(ev)
      local client = vim.lsp.get_client_by_id(ev.data.client_id)
      if not client or client.name ~= 'rust_analyzer' then return end
      vim.api.nvim_clear_autocmds({ group = save_group, event = 'BufWritePre', buffer = ev.buf })
      vim.api.nvim_create_autocmd('BufWritePre', {
        group = save_group,
        buffer = ev.buf,
        callback = function()
          vim.lsp.buf.format({
            bufnr = ev.buf,
            filter = function(formatter) return formatter.name == 'rust_analyzer' end,
          })
        end,
      })
    end,
  })
end

return M
