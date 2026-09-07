local M = {}

local fallback = { { '' }, 'v' }

local function executable(command)
  return vim.fn.executable(command) == 1
end

local function present(value)
  return value ~= nil and value ~= ''
end

local function internal_provider()
  local function copy(lines, regtype)
    fallback = { vim.deepcopy(lines), regtype }
  end

  local function paste()
    return vim.deepcopy(fallback)
  end

  return {
    name = 'internal fallback',
    copy = { ['+'] = copy, ['*'] = copy },
    paste = { ['+'] = paste, ['*'] = paste },
    cache_enabled = 0,
  }
end

function M.setup()
  local provider
  local hint
  local wayland = present(vim.env.WAYLAND_DISPLAY)
  local x11 = not wayland and present(vim.env.DISPLAY)

  if wayland and executable('wl-copy') and executable('wl-paste') then
    provider = 'wl-copy'
  elseif wayland and executable('waycopy') and executable('waypaste') then
    provider = 'wayclip'
  elseif x11 and executable('xsel') then
    provider = 'xsel'
  elseif x11 and executable('xclip') then
    provider = 'xclip'
  elseif present(vim.env.TMUX) and executable('tmux') then
    provider = 'tmux'
  elseif vim.g.termfeatures and vim.g.termfeatures.osc52 then
    provider = 'osc52'
  elseif wayland then
    hint = 'install wl-clipboard; using internal registers until then'
  elseif x11 then
    hint = 'install xsel or xclip; using internal registers until then'
  else
    hint = 'no graphical, tmux, or OSC 52 provider; using internal registers'
  end

  M.provider = provider or 'internal fallback'
  M.system = provider ~= nil
  M.hint = hint
  vim.g.clipboard = provider or internal_provider()
  vim.opt.clipboard = 'unnamedplus'
end

return M
