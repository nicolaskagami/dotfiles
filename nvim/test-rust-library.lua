local source = debug.getinfo(1, 'S').source:gsub('^@', '')
vim.opt.rtp:prepend(vim.fs.joinpath(vim.fs.dirname(source), 'config'))

local temp = vim.fn.tempname()
vim.env.CARGO_HOME = temp .. '/cargo'
vim.env.RUSTUP_HOME = temp .. '/rustup'
local library = require('config.rust_library')
local clients, attachments = {}, {}
local get_clients, attach_client, system = vim.lsp.get_clients, vim.lsp.buf_attach_client, vim.system
local detach_client = vim.lsp.buf_detach_client
local fail_attachment = false
vim.lsp.get_clients = function(opts)
  return vim.tbl_filter(function(client)
    return opts.bufnr == nil or client.attached_buffers[opts.bufnr]
  end, clients)
end
vim.lsp.buf_attach_client = function(bufnr, id)
  if fail_attachment then return false end
  attachments[bufnr] = id
  for _, client in ipairs(clients) do
    if client.id == id then client.attached_buffers[bufnr] = true end
  end
  return true
end
vim.lsp.buf_detach_client = function(bufnr, id)
  for _, client in ipairs(clients) do
    if client.id == id then client.attached_buffers[bufnr] = nil end
  end
  return true
end
-- A library must never reach the executable probe or start a new workspace.
vim.system = function() error('attempted to launch a command for library source') end
require('config.rust').setup({})
local root_dir = vim.lsp.config['rust_analyzer'].root_dir

local function buffer(path, filetype)
  local buf = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_buf_set_name(buf, path)
  vim.api.nvim_buf_call(buf, function() vim.cmd('noautocmd setlocal filetype=' .. (filetype or 'rust')) end)
  return buf
end
local std = buffer(vim.env.RUSTUP_HOME .. '/toolchains/stable/lib/rustlib/src/rust/library/std/src/lib.rs')
local registry = buffer(vim.env.CARGO_HOME .. '/registry/src/index/dependency/src/lib.rs')
local git_dependency = buffer(vim.env.CARGO_HOME .. '/git/checkouts/dependency/rev/src/lib.rs')
local function resolve(buf)
  root_dir(buf, function() error('attempted to start an analyzer for library source') end)
end

resolve(std)
assert(not attachments[std], 'library opened alone acquired a client')
assert(not library.contains(vim.env.CARGO_HOME .. '/registry/src-other/lib.rs'),
  'library detection ignored the directory boundary')

local project_a, project_b = buffer(temp .. '/a/src/lib.rs'), buffer(temp .. '/b/src/lib.rs')
clients = {
  { id = 10, config = { root_dir = temp .. '/a' }, attached_buffers = { [project_a] = true } },
  { id = 20, config = { root_dir = temp .. '/b' }, attached_buffers = { [project_b] = true } },
}
vim.api.nvim_exec_autocmds('BufLeave', { buffer = project_b })
resolve(std)
assert(attachments[std] == 20, 'library did not reuse the project we navigated from')
vim.api.nvim_exec_autocmds('BufLeave', { buffer = project_a })
resolve(registry)
resolve(git_dependency)
assert(attachments[registry] == 10 and attachments[git_dependency] == 10,
  'downloaded dependencies did not reuse the active project')

-- Re-entering the same library buffer must follow A -> B -> A without
-- requiring another FileType/root_dir event or retaining two analyzers.
local function event(name, buf)
  vim.api.nvim_exec_autocmds(name, { group = 'config-rust-library', buffer = buf })
end
local function expect_client(buf, id)
  local attached = vim.lsp.get_clients({ name = 'rust_analyzer', bufnr = buf })
  assert(#attached == 1 and attached[1].id == id, 'library kept the wrong project analyzer')
end
for _, target in ipairs({ std, registry, git_dependency }) do
  for _, project in ipairs({ { project_a, 10 }, { project_b, 20 }, { project_a, 10 } }) do
    event('BufLeave', project[1])
    event('BufEnter', target)
    expect_client(target, project[2])
    resolve(target)
    expect_client(target, project[2])
  end
end
assert(clients[1].attached_buffers[project_a] and clients[2].attached_buffers[project_b],
  'library switching detached an analyzer from its project')

-- An unsuccessful new attachment must preserve the existing working one.
event('BufLeave', project_b)
fail_attachment = true
event('BufEnter', std)
expect_client(std, 10)
fail_attachment = false
event('BufEnter', std)
expect_client(std, 20)

-- Library events must not replace the project context with the old attachment.
event('BufLeave', project_a)
event('BufLeave', std)
event('LspAttach', std)
event('BufEnter', registry)
expect_client(registry, 10)

-- Passing through an unrelated buffer must preserve the last project context.
local unrelated = buffer(temp .. '/notes.txt', 'text')
event('BufLeave', project_b)
event('BufEnter', unrelated)
event('BufLeave', unrelated)
event('BufEnter', registry)
expect_client(registry, 20)

-- Cargo metadata and other non-Rust files must not acquire a Rust analyzer.
local metadata = buffer(vim.env.CARGO_HOME .. '/registry/src/index/dependency/Cargo.toml', 'toml')
event('BufEnter', metadata)
assert(#vim.lsp.get_clients({ name = 'rust_analyzer', bufnr = metadata }) == 0,
  'non-Rust library file acquired an analyzer')

-- A previous client may have exited; never attach using its stale ID.
event('BufLeave', project_a)
clients = { clients[2] }
resolve(std)
assert(attachments[std] == 20, 'library reused a stopped client')
clients = { { id = 30, config = { root_dir = vim.env.RUSTUP_HOME .. '/toolchains/stable' },
  attached_buffers = {} } }
attachments = {}
resolve(std)
assert(not attachments[std], 'an incorrectly rooted sysroot analyzer was reused')

vim.lsp.config('rust_analyzer', { settings = {
  ['rust-analyzer'] = { cargo = { sysrootSrc = temp .. '/custom-source' } },
} })
assert(library.contains(temp .. '/custom-source/core/src/lib.rs'),
  'custom sysroot sources were not recognized')
assert(not library.contains(temp .. '/my-project/src/lib.rs'),
  'ordinary project source was treated as a dependency')
vim.lsp.get_clients, vim.lsp.buf_attach_client, vim.system = get_clients, attach_client, system
vim.lsp.buf_detach_client = detach_client
print('Rust library routing test passed')
