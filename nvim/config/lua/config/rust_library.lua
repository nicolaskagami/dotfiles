local M = {}
local recent_client

local function normalized(path)
  return vim.fs.normalize((vim.uv or vim.loop).fs_realpath(path) or path)
end

-- These sources belong to the project that brought us here, not a new
-- workspace. In particular, stable Cargo cannot build rust-src on its own.
function M.contains(path)
  if not path or path == '' then return false end
  local cargo_home = vim.env.CARGO_HOME or vim.fn.expand('~/.cargo')
  local rustup_home = vim.env.RUSTUP_HOME or vim.fn.expand('~/.rustup')
  local roots = {
    vim.fs.joinpath(cargo_home, 'registry', 'src'),
    vim.fs.joinpath(cargo_home, 'git', 'checkouts'),
    vim.fs.joinpath(rustup_home, 'toolchains'),
  }
  local config = vim.lsp.config['rust_analyzer']
  local cargo = config and vim.tbl_get(config, 'settings', 'rust-analyzer', 'cargo') or {}
  if type(cargo.sysrootSrc) == 'string' then
    roots[#roots + 1] = cargo.sysrootSrc
  end
  if type(cargo.sysroot) == 'string' and cargo.sysroot ~= 'discover' then
    roots[#roots + 1] = vim.fs.joinpath(cargo.sysroot, 'lib/rustlib/src/rust/library')
  end
  path = normalized(path)
  for _, root in ipairs(roots) do
    root = normalized(root):gsub('/+$', '')
    if path == root or path:sub(1, #root + 1) == root .. '/' then return true end
  end
  return false
end

local function project_clients(bufnr)
  return vim.tbl_filter(function(client)
    return not M.contains(client.config.root_dir)
  end, vim.lsp.get_clients({ name = 'rust_analyzer', bufnr = bufnr }))
end

function M.setup()
  recent_client = nil
  local group = vim.api.nvim_create_augroup('config-rust-library', { clear = true })
  vim.api.nvim_create_autocmd({ 'BufEnter', 'BufLeave', 'LspAttach' }, {
    group = group,
    callback = function(ev)
      if M.contains(vim.api.nvim_buf_get_name(ev.buf)) then
        -- FileType/root_dir does not run again when revisiting an open buffer.
        if ev.event == 'BufEnter' and vim.bo[ev.buf].filetype == 'rust' then
          M.attach(ev.buf)
        end
        return
      end
      -- A background project's delayed attachment must not change our context.
      if ev.event == 'LspAttach' and ev.buf ~= vim.api.nvim_get_current_buf() then return end
      local clients = project_clients(ev.buf)
      if #clients == 1 then recent_client = clients[1].id end
    end,
  })
end

-- Return true even without a running project: opening a dependency directly
-- must not launch an independent analyzer for that dependency or the sysroot.
function M.attach(bufnr)
  if not M.contains(vim.api.nvim_buf_get_name(bufnr)) then return false end
  local attached = project_clients(bufnr)
  local clients = project_clients()
  local selected = #clients == 1 and clients[1] or nil
  for _, client in ipairs(clients) do
    if client.id == recent_client then selected = client break end
  end
  if selected then
    local already_attached = false
    for _, client in ipairs(attached) do
      if client.id == selected.id then already_attached = true break end
    end
    -- Only remove the previous attachment after the new one succeeds.
    if already_attached or vim.lsp.buf_attach_client(bufnr, selected.id) then
      for _, client in ipairs(attached) do
        if client.id ~= selected.id then vim.lsp.buf_detach_client(bufnr, client.id) end
      end
    end
  end
  return true
end

return M
