# Neovim configuration

This is a source-installed, lockfile-pinned configuration for Neovim 0.11+
on Linux and illumos. It deliberately avoids Mason and downloaded prebuilt
binaries; external tools come from Rustup, IPS/pkgsrc, Cargo, or the system.

## Layout

- `config/init.lua` only resolves the repository, bootstraps Lazy, imports
  plugin groups, and starts the configuration modules.
- `config/lua/config/` owns editor options, project roots, keymaps, terminals,
  language definitions, generic LSP behavior, and Rust-specific tooling.
- `config/lua/plugins/` groups plugin declarations by editor, Git, and UI
  responsibilities. Plugins do not get one file each.
- `config/lazy-lock.json` pins every plugin revision.
- `WORKFLOWS.md` is the user-facing comparison and key reference.

Project-wide editor workflows prefer the Git root and fall back to
`Cargo.toml`. Rust tooling separately prefers the nearest `Cargo.toml`.

## Setup and checks

Run `./setup.sh` to link the configuration, then open Neovim. To verify an
existing installation without opening the UI:

```sh
./test.sh
```

Set `NVIM=/path/to/nvim` to check a specific Neovim build. On Helios, also run
the optional Rust integration test against any crate:

```sh
./test-rust.sh ~/poptrie/tests/tests.rs
```

Inside Neovim, `:ConfigDoctor` checks external dependencies and gives install
hints. `:ConfigHealth` checks Lazy, LSP, and Treesitter, while `:ConfigProfile`
opens Lazy's startup profile. Space opens which-key; use `<leader>sk` to search
all mappings and `<leader>sC` to search commands.

## Project-specific rust-analyzer commands

With trusted project configuration enabled, `.nvim.lua` can replace the
ordinary analyzer command without triggering the Rustup component probe:

```lua
vim.lsp.config('rust_analyzer', {
  cmd = { 'cargo', 'xtask', 'rust-analyzer' },
})
```
