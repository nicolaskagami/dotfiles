local M = {}

function M.find(bufnr, markers)
  bufnr = bufnr or 0
  for _, marker in ipairs(markers) do
    local root = vim.fs.root(bufnr, { marker })
    if root then return root end
  end
  return vim.fn.getcwd()
end

-- Editor workflows should cover the whole repository. A standalone Cargo
-- project without Git still gets a useful root.
function M.root(bufnr)
  return M.find(bufnr, { '.git', 'Cargo.toml' })
end

-- Rust tooling should prefer the nearest Cargo workspace/crate before Git.
function M.rust_root(bufnr, markers)
  return M.find(bufnr, markers or { 'Cargo.toml', '.git' })
end

return M
