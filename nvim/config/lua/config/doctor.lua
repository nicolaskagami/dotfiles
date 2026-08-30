local M = {}

local function any_executable(commands)
  for _, command in ipairs(commands) do
    if vim.fn.executable(command) == 1 then return true, command end
  end
  return false
end

function M.report()
  local languages = require('config.languages')
  local sysname = (vim.uv or vim.loop).os_uname().sysname
  local make = sysname == 'SunOS' and 'gmake' or 'make'
  local checks = {
    {
      label = 'Neovim 0.11+',
      ok = vim.fn.has('nvim-0.11') == 1,
      required = true,
      hint = 'upgrade Neovim',
    },
    { label = 'Git', commands = { 'git' }, required = true, hint = 'run nvim/setup.sh' },
    {
      label = 'ripgrep',
      commands = { 'rg' },
      required = true,
      hint = sysname == 'SunOS' and 'pkgin install ripgrep' or 'install the ripgrep package',
    },
    {
      label = 'C compiler',
      commands = { 'gcc', 'cc', 'clang' },
      required = true,
      hint = 'install GCC or Clang for Treesitter parsers',
    },
    {
      label = make,
      commands = { make },
      required = true,
      hint = sysname == 'SunOS' and 'pkgin install gmake' or 'install GNU make',
    },
    {
      label = 'fd',
      commands = { 'fd', 'fdfind' },
      hint = sysname == 'SunOS' and 'pkgin install fd-find' or 'optional: install fd',
    },
    {
      label = 'rustup',
      commands = { 'rustup' },
      hint = 'optional, but required by :RustAnalyzerInstall',
    },
    {
      label = 'Cargo',
      commands = { 'cargo' },
      hint = 'required for Rust builds and tests',
    },
    {
      label = 'rust-analyzer',
      commands = { languages.rust_analyzer.executable },
      hint = languages.rust_analyzer.install_hint,
    },
    {
      label = 'system clipboard',
      ok = vim.fn.has('clipboard') == 1,
      hint = 'optional over SSH; install a clipboard provider locally',
    },
  }

  local lines = { 'Neovim configuration doctor' }
  local missing_required = 0
  for _, check in ipairs(checks) do
    local ok, found = check.ok, nil
    if ok == nil then ok, found = any_executable(check.commands) end
    local kind = check.required and 'required' or 'optional'
    if ok then
      local detail = found and found ~= check.label:lower() and (' (' .. found .. ')') or ''
      lines[#lines + 1] = ('[ok]      %-9s %s%s'):format(kind, check.label, detail)
    else
      if check.required then missing_required = missing_required + 1 end
      lines[#lines + 1] = ('[missing] %-9s %s -- %s'):format(kind, check.label, check.hint)
    end
  end
  lines[#lines + 1] = missing_required == 0
      and 'All required dependencies are available.'
    or ('Missing %d required tool(s).'):format(missing_required)
  return lines, missing_required
end

function M.setup()
  vim.api.nvim_create_user_command('ConfigDoctor', function()
    local lines, missing = M.report()
    vim.notify(table.concat(lines, '\n'),
      missing == 0 and vim.log.levels.INFO or vim.log.levels.WARN,
      { title = 'ConfigDoctor' })
  end, { desc = 'Check Neovim and external tool dependencies', force = true })
  vim.keymap.set('n', '<leader>uD', '<cmd>ConfigDoctor<cr>', { desc = 'Dependency doctor' })
end

return M
