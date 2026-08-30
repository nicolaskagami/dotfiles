return {
  rust_analyzer = {
    cmd = { 'rust-analyzer' },
    executable = 'rust-analyzer',
    filetypes = { 'rust' },
    -- Marker order is intentional: a Cargo workspace is more useful to
    -- rust-analyzer than an enclosing Git repository.
    root_markers = { 'Cargo.toml', '.git' },
    install_command = 'RustAnalyzerInstall',
    install_hint = 'run :RustAnalyzerInstall (requires rustup)',
    format_on_save = true,
    settings = {
      ['rust-analyzer'] = {
        check = { command = 'clippy' },
        inlayHints = {
          bindingModeHints = { enable = true },
          closureReturnTypeHints = { enable = 'with_block' },
          lifetimeElisionHints = { enable = 'skip_trivial' },
        },
      },
    },
  },
}
