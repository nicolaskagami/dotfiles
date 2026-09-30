# Neovim configuration

This is a source-installed configuration for Neovim 0.11 and 0.12 on Linux
and illumos. Plugin revisions managed by Lazy are pinned in `lazy-lock.json`;
Lazy itself is the small bootstrap exception and follows its stable branch.
The configuration deliberately avoids Mason and downloaded prebuilt binaries.

Treesitter selects its frozen legacy branch on Neovim 0.11 and its rewritten
branch on 0.12. Their revisions are pinned explicitly in
`config/lua/config/treesitter.lua`; the rest of the configuration is shared.
Only the compatible branch is registered with Lazy. The 0.12 parser and query
directory is also isolated, so alternating between the two Neovim versions
does not cause plugin or parser churn.

## Layout

- `config/init.lua` only resolves the repository, bootstraps Lazy, imports
  plugin groups, and starts the configuration modules.
- `config/lua/config/` owns editor options, project roots, keymaps, terminals,
  language definitions, generic LSP behavior, and Rust-specific tooling.
- `config/lua/plugins/` groups plugin declarations by editor, Git, and UI
  responsibilities. Plugins do not get one file each.
- `config/lazy-lock.json` pins plugin revisions managed by Lazy.
- `KEYMAPS.md` is the compact user-facing key reference.

Project-wide editor workflows prefer the Git root and fall back to
`Cargo.toml`. Rust tooling separately prefers the nearest `Cargo.toml`.
Navigation into Rust's standard library or downloaded Cargo dependencies
reuses the active project's analyzer instead of launching another server for
the library. Open a project first to get LSP navigation in those sources.

## Setup and checks

Run `./setup.sh` to install Neovim, Git, ripgrep, and native plugin build tools,
then link the configuration. Neovim 0.12 additionally needs tree-sitter-cli
0.26.1 or newer; the setup uses Cargo when it is available because older Linux
releases may package an incompatible version. A C compiler must already be
exposed on illumos as `gcc` or `cc`. Rustup and rust-analyzer remain
toolchain-managed; `fd` is optional. To verify an existing installation without
opening the UI:

Clipboard selection is runtime-based rather than desktop-based. Wayland uses
`wl-clipboard` (installed by `setup.sh` on Linux), a true X11 session uses
`xsel` or `xclip`, and terminal-only sessions can use tmux or OSC 52. If none is
available, Neovim falls back to error-free internal registers and
`:ConfigDoctor` reports the missing optional integration.

```sh
./test.sh
```

Set `NVIM=/path/to/nvim` to check a specific Neovim build. Run it once with a
0.11 binary and once with a 0.12 binary when changing compatibility code. On
illumos, also run the optional Rust integration test against any crate. It
requires the toolchain's `rust-src` component and checks navigation into
`std` and `alloc`, analyzer restart, and project-specific commands:

```sh
./test-rust.sh path/to/crate/src/lib.rs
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

## Updating

Use `:Lazy update`, review the resulting `config/lazy-lock.json` changes, then
run `./test.sh`. Treesitter's two fixed revisions are updated in
`config/lua/config/treesitter.lua`. When Rust tooling changed, also run
`./test-rust.sh` against a real crate before committing.
