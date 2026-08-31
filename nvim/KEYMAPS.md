# Neovim reference

`<leader>` = `Space` · `<localleader>` = `,` · discovery: `Space`,
`<leader>?` (buffer-local), `<leader>sk` (all active mappings)

Scope: configured mappings, essential plugin-buffer mappings, and automatic
behavior. Plugin-buffer `?` help remains authoritative where available.

## How conventional are these mappings?

| Family | Convention |
| --- | --- |
| Vim editing and window keys | Native Vim/Neovim: `/`, `n`/`N`, operators, macros, folds, `Ctrl-W`, and quickfix/location-list navigation |
| `gr…` language keys | Canonical Neovim 0.11 LSP mappings; prefer these when learning portable muscle memory |
| `ys`/`cs`/`ds`, `s`/`S`, `[c`/`]c` | Standard defaults or established conventions of the corresponding surround, Flash, and Git plugins |
| `<leader>f/s/b/g/h/l/x/q/u…` | Familiar modern-Neovim grouping, but not a Vim standard; exact suffixes vary between configurations |
| `gA`, `gI`, `gy`, `cd`, `g.`, `gh`, `gs`, `gS` | Short compatibility aliases kept alongside the canonical LSP mappings |
| `H`/`L`, `[[`/`]]` | Popular convenience mappings that replace native screen/section motions; reference jumps apply only in attached LSP buffers |
| Terminal, scratch, and maintenance keys | Configuration-local choices, discoverable through which-key |

The convention labels are informational; the bindings remain unchanged.

## Files and projects

| Keys | Modes | Action |
| --- | --- | --- |
| `<leader><space>`, `<leader>ff` | Normal | Find a project file |
| `<leader>fF` | Normal | Find a file from the current directory |
| `<leader>fi` | Normal | Find a Git-tracked file |
| `<leader>fr` | Normal | Open a recent file |
| `<leader>fe`, `<leader>fE` | Normal | Toggle the project or current-directory explorer |
| `<leader>fn` | Normal | Create an unnamed file |
| `<leader>fy` | Normal | Copy the current file's absolute path |
| `<leader>fp` | Normal | Select a recent project session |
| `<leader>.` | Normal | Open the persistent project scratch file |
| `<leader>S`, `<leader>sN` | Normal | Select a scratch file or create a named one |

### Neo-tree

These mappings apply while the explorer is focused. Press `?` there for the
complete plugin-local list.

| Keys | Action |
| --- | --- |
| `<CR>` | Open a file or expand a directory |
| `<Space>` | Expand or collapse a node |
| `P`, `<Esc>` | Toggle or close preview |
| `S`, `s`, `t`, `w` | Open in a horizontal split, vertical split, tab, or selected window |
| `a`, `A` | Add a file or directory |
| `r`, `b` | Rename the full name or basename |
| `c`, `m`, `d` | Copy, move, or delete |
| `y`, `x`, `p`, `<C-r>` | Copy, cut, paste, or clear the file clipboard |
| `H` | Toggle hidden files |
| `/`, `D`, `f`, `<C-x>` | Fuzzy find directories/files, filter, or clear the filter |
| `<BS>`, `.` | Navigate up or set the current directory as root |
| `[g`, `]g` | Previous or next Git-modified file |
| `R`, `q` | Refresh or close the explorer |

## Search and lists

| Keys | Modes | Action |
| --- | --- | --- |
| `/`, `?`, `n`, `N` | Normal | Native buffer search and result navigation |
| `<Esc>` | Normal | Clear search highlighting |
| `<leader>/`, `<leader>fg` | Normal | Search text in the project |
| `<leader>fG` | Normal | Search text from the current directory |
| `<leader>fw` | Normal, Visual | Search for the word or selection in the project |
| `<leader>sr` | Normal, Visual | Search and replace across files or within the selection |
| `<leader>sb`, `<leader>sB` | Normal | Search the current buffer or all open buffers |
| `<leader>sR` | Normal | Resume the last picker |
| `<leader>fs`, `<leader>fS` | Normal | Search document or workspace symbols |
| `<leader>fd`, `<leader>fD` | Normal | Search project or buffer diagnostics |
| `<leader>fh`, `<leader>sM` | Normal | Search help or manual pages |
| `<leader>sk`, `<leader>sC` | Normal | Search keymaps or commands |
| `<leader>sm`, `<leader>sj` | Normal | Search marks or the jump list |
| `<leader>s"`, `<leader>s/`, `<leader>sc` | Normal | Search registers, search history, or command history |
| `<leader>st`, `<leader>xt`, `[t`, `]t` | Normal | List in a picker/panel, previous, or next TODO comment |
| `[q`, `]q`, `[l`, `]l` | Normal | Previous or next quickfix/location-list item |

## Buffers, windows, and tab layouts

| Keys | Modes | Action |
| --- | --- | --- |
| `H`, `L`, `[b`, `]b` | Normal | Select the previous or next buffer |
| `<leader>bb` | Normal | Select the alternate buffer |
| `<leader>fb` | Normal | Pick an open buffer |
| `<leader>bd`, `<leader>bo`, `<leader>bi` | Normal | Delete current, other, or hidden buffers |
| `<leader>bp`, `[B`, `]B` | Normal | Pin or reorder buffers |
| `<C-h/j/k/l>` | Normal, Terminal | Focus an adjacent window |
| `<C-Up/Down/Left/Right>` | Normal | Resize the current window |
| `<leader>-`, `<leader>\|` | Normal | Split horizontally or vertically |
| `<C-w>s`, `<C-w>v` | Normal | Native horizontal or vertical split |
| `<leader>wd`, `<leader>wm` | Normal | Close or maximize the current window |
| `<leader><tab><tab>` | Normal | Create a tab layout |
| `<leader><tab>d` | Normal | Close the current tab layout |
| `<leader><tab>[`, `<leader><tab>]` | Normal | Previous or next tab layout |
| `<leader><tab>f`, `<leader><tab>l` | Normal | First or last tab layout |

## Editing

| Keys | Modes | Action |
| --- | --- | --- |
| `<C-s>` | Normal, Insert, Visual | Save the current file |
| `gcc`, `gc` | Normal, Visual | Toggle a line or selection comment |
| `ys`, `cs`, `ds` | Normal | Add around a motion, change, or delete surrounding pairs |
| `<C-g>s`, `<C-g>S` | Insert | Add a surrounding pair inline or on new lines |
| `S`, `gS` | Visual | Surround a selection inline or on new lines |
| `<`, `>` | Visual | Indent and keep the selection |
| `<M-j>`, `<M-k>` | Normal, Visual | Move a line or selection down or up |
| `<C-Space>`, `<BS>` | Normal, Visual | Grow or shrink Tree-sitter selection |
| `s` | Normal, Visual, Operator | Flash to visible text |
| `S` | Normal, Operator | Flash to syntax nodes |
| `r`, `R` | Operator/Visual | Remote Flash or Tree-sitter search |
| `q{register}`, `@{register}`, `.` | Normal | Record, replay, or repeat edits |
| `z…` | Normal | Native fold commands using Tree-sitter folds |

Automatic pairs are inserted by `nvim-autopairs`; there is no separate key
namespace for them. In Visual mode, surround's standard `S` mapping shadows
Flash's syntax-node `S` mapping. No binding has been changed to resolve that
plugin-default collision.

## Completion and snippets

These mappings apply while inserting text or moving through snippet fields.

| Keys | Action |
| --- | --- |
| `<C-Space>` | Open completion explicitly |
| `<CR>` | Accept the explicitly selected completion item |
| `<Tab>`, `<S-Tab>` | Select completion items or move through snippet fields |
| `<C-b>`, `<C-f>` | Scroll completion documentation |
| `<C-k>` | Show LSP signature help in an attached buffer |

## Language tools

The `gr…` mappings are the canonical Neovim vocabulary. Short aliases are kept
for convenience and can be reconsidered independently later.

| Keys | Modes | Action |
| --- | --- | --- |
| `K` | Normal | Show hover documentation |
| `gd`, `gD` | Normal | Go to definition or declaration |
| `grr`, `gA` | Normal | Find references |
| `gri`, `gI` | Normal | Find implementations |
| `grt`, `gy` | Normal | Find type definitions |
| `grn`, `cd` | Normal | Rename a symbol |
| `gra`, `g.` | Normal | Run a code action |
| `gh`, `<leader>e` | Normal | Show line diagnostics |
| `gs`, `gS` | Normal | Search document or workspace symbols |
| `gai`, `gao` | Normal | Show incoming or outgoing calls |
| `gK`, insert `<C-k>` | Normal, Insert | Show signature help |
| `[[`, `]]` | Normal | Jump between highlighted references |
| `<C-w>gd`, `<C-w>gD` | Normal | Open the definition in a vertical or horizontal split |
| `<leader>cA` | Normal | Run source-level code actions |
| `<leader>cc`, `<leader>cC` | Normal | Run or refresh code lenses |
| `<leader>lf`, `<leader>lh` | Normal | Format or toggle inlay hints |
| `<leader>li`, `<leader>ll` | Normal | Show LSP information or open its log |
| `<leader>lr`, `<leader>ls` | Normal | Restart or stop attached language servers |
| `<leader>lI` | Normal | Install rust-analyzer with Rustup |

### Diagnostics and panels

| Keys | Action |
| --- | --- |
| `[d`, `]d` | Previous or next diagnostic |
| `[e`, `]e` | Previous or next error |
| `[w`, `]w` | Previous or next warning |
| `<leader>q` | Put buffer diagnostics in the location list |
| `<leader>xx`, `<leader>xX` | Project or buffer diagnostics panel |
| `<leader>cs`, `<leader>cS` | Symbols or LSP definitions/references panel |
| `<leader>xq`, `<leader>xl` | Quickfix or location-list panel |

## Git

| Keys | Modes | Action |
| --- | --- | --- |
| `<leader>gg` | Normal | Open Fugitive status |
| `<leader>gs`, `<leader>gc` | Normal | Search changed files or commits |
| `<leader>gb`, `<leader>gd` | Normal | Open blame or diff against the index |
| `<leader>gv`, `<leader>gh` | Normal | Open Diffview or current-file history |
| `[c`, `]c` | Normal | Previous or next changed hunk |
| `<leader>hs`, `<leader>hr` | Normal, Visual | Stage or reset a hunk/selection |
| `<leader>hS`, `<leader>hR` | Normal | Stage or reset the entire buffer |
| `<leader>hp`, `<leader>hi` | Normal | Preview a hunk normally or inline |
| `<leader>hd`, `<leader>hD` | Normal | Diff against the index or previous commit |
| `<leader>hb` | Normal | Toggle current-line blame |
| `<leader>hq` | Normal | Put changed hunks in the quickfix list |
| `ih` | Operator, Visual | Select a Git hunk |

### Conflict buffers

| Keys | Action |
| --- | --- |
| `co`, `ct`, `cb`, `c0` | Choose ours, theirs, both, or neither |
| `[x`, `]x` | Previous or next conflict |

## Yank and paste history

| Keys | Modes | Action |
| --- | --- | --- |
| `y` | Normal, Visual | Yank through Yanky |
| `p`, `P` | Normal, Visual | Put after or before through Yanky |
| `gp`, `gP` | Normal, Visual | Put after or before and follow the inserted text |
| `<leader>p` | Normal, Visual | Search persistent yank history |
| `[y`, `]y` | Normal | Select the previous or next yank after putting |

## Terminals, scratch files, and sessions

| Keys | Modes | Action |
| --- | --- | --- |
| `<C-/>`, `<C-_>`, `<leader>tt` | Normal, Terminal | Toggle the project terminal |
| `<leader>tT` | Normal | Toggle the current-directory terminal |
| `<leader>tn`, `<leader>ts` | Normal | Create/toggle or select a named terminal |
| `<C-h/j/k/l>` | Terminal | Leave terminal input and focus an adjacent window |
| `<leader>.`, `<leader>S`, `<leader>sN` | Normal | Open project, selected, or named scratch files |
| `<leader>qs`, `<leader>ql` | Normal | Restore the project or most recent session |
| `<leader>qS`, `<leader>qd` | Normal | Select a session or disable saving this one |

## Markdown

| Keys/command | Action |
| --- | --- |
| `<leader>mt` | Toggle Markdown rendering |
| `<leader>mp` | Open a stable rendered preview to the side |
| `:RenderMarkdown …` | Enable, disable, toggle, preview, or inspect rendering |

Rendered Markdown remains stable while navigating. Insert mode reveals the
source. Wide tables do not wrap; use `zH` and `zL` to scroll horizontally.

## Toggles and maintenance

| Keys/command | Action |
| --- | --- |
| `<leader>uw`, `<leader>us` | Toggle line wrapping or spelling |
| `<leader>un`, `<leader>ud` | Toggle line numbers or buffer diagnostics |
| `<leader>uz` | Toggle Zen mode |
| `<leader>uD`, `:ConfigDoctor` | Check required and optional external tools |
| `<leader>uc`, `:ConfigHealth` | Run relevant Neovim/plugin health checks |
| `<leader>up`, `:ConfigProfile` | Open Lazy's startup profile |
| `:Lazy` | Inspect, install, update, or restore plugins |
| `:LspInfo`, `:LspLog` | Inspect attached servers or open the LSP log |
| `:LspRestart`, `:LspStop` | Restart or stop servers attached to the buffer |
| `:RustAnalyzerInstall` | Install rust-analyzer for the active Rust toolchain |

## Automatic behavior

These workflows were part of the former inventory but do not have a dedicated
key, so they would be easy to lose from a key-only reference.

| Area | Configured behavior |
| --- | --- |
| Project roots | File, grep, tree, terminal, and scratch workflows prefer the Git root, then `Cargo.toml`; Rust uses the nearest `Cargo.toml` first |
| Local overrides | Trusted `.nvim.lua` files can override editor or LSP settings, including the rust-analyzer command |
| Recovery | Persistent undo is enabled; sessions preserve buffers, layouts, folds, help windows, and working directory |
| Search | Searches ignore case unless the query contains uppercase letters |
| Layout | New splits open below and to the right; unsaved changes prompt instead of being discarded |
| Rust startup | A Rust buffer verifies rust-analyzer, explains when it is unavailable, and offers the Rustup installer |
| Rust analysis | rust-analyzer runs Clippy for checks, shows progress through Fidget, and formats Rust buffers before saving |
| Slow indexing | Definition, references, implementation, and type-definition requests wait for that buffer's server for up to 60 seconds |
| LSP references | Supported servers highlight references after the cursor rests; moving or entering Insert mode clears them |
| Git | Changed and staged lines appear in the sign column; delayed current-line blame is enabled |
| Markdown | Rendering starts automatically, remains visually stable while navigating, and reveals source in Insert mode |
| Clipboard | Ordinary yanks use `unnamedplus`; remote OSC 52/tmux behavior still needs environment-specific verification |
| Plugins | Lazy loads plugins as needed; managed revisions are pinned in `lazy-lock.json` |

## Project-local configuration

Trusted `.nvim.lua` files may override editor or LSP configuration for a
project. The primary supported use is replacing `rust_analyzer.cmd` with a
project-specific wrapper; see `README.md` for the example.
