assert(vim.fn.has('nvim-0.11') == 1, 'Neovim 0.11+ is required')

local rust_file = vim.env.NVIM_RUST_TEST_FILE
assert(rust_file and vim.fn.filereadable(rust_file) == 1,
  'pass a readable Rust file to test-rust.sh')
vim.cmd.edit(vim.fn.fnameescape(rust_file))

local function rust_clients()
  return vim.lsp.get_clients({ bufnr = 0, name = 'rust_analyzer' })
end

local function format_hooks()
  local count = 0
  for _, autocmd in ipairs(vim.api.nvim_get_autocmds({ event = 'BufWritePre', buffer = 0 })) do
    if autocmd.group_name == 'config-rust-format-save' then count = count + 1 end
  end
  return count
end

assert(vim.wait(30000, function() return #rust_clients() == 1 end, 100),
  'rust-analyzer did not attach')
assert(format_hooks() == 1, 'expected one Rust format-on-save hook before restart')

-- Navigation into rust-src must reuse this project's analyzer. Starting one
-- rooted at std/alloc runs stable Cargo against nightly-only manifests.
local project_client = rust_clients()[1]
local sysroot = vim.system({ 'rustc', '--print', 'sysroot' }, {
  cwd = project_client.config.root_dir,
  text = true,
}):wait()
assert(sysroot.code == 0, 'could not locate rust-src for the navigation test')
for _, crate in ipairs({ 'std', 'alloc' }) do
  local source = vim.fs.joinpath(vim.trim(sysroot.stdout),
    'lib/rustlib/src/rust/library', crate, 'src/lib.rs')
  assert(vim.fn.filereadable(source) == 1, 'rust-src is required for the navigation test')
  vim.cmd.edit(vim.fn.fnameescape(source))
  assert(vim.wait(3000, function()
    local clients = rust_clients()
    return #clients == 1 and clients[1].id == project_client.id
  end, 50), 'library navigation did not reuse the project analyzer: ' .. crate)
  assert(#vim.lsp.get_clients({ name = 'rust_analyzer' }) == 1,
    'library navigation started an extra analyzer')
end
vim.cmd.edit(vim.fn.fnameescape(rust_file))

local old_client = rust_clients()[1].id
vim.cmd.LspRestart()
assert(vim.wait(30000, function()
  local clients = rust_clients()
  return #clients == 1 and clients[1].id ~= old_client
end, 100), 'rust-analyzer did not restart')
assert(format_hooks() == 1, 'Rust format-on-save hook was duplicated after restart')

vim.cmd.LspStop()
local true_command = vim.fn.exepath('true')
assert(true_command ~= '', 'the `true` command is required for the override test')
local original_start = vim.lsp.start
local custom_command
vim.lsp.start = function(config, opts)
  custom_command = config.cmd and config.cmd[1]
  return original_start(config, opts)
end
vim.lsp.config('rust_analyzer', { cmd = { true_command } })
vim.cmd.edit(vim.fn.tempname() .. '.rs')
assert(vim.wait(3000, function() return custom_command ~= nil end, 50),
  'project-style custom Rust command was not attempted')
vim.lsp.start = original_start
assert(custom_command == true_command, 'custom Rust command was replaced by the standard analyzer')

print('Rust integration test passed')
