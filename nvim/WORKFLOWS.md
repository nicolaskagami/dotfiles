# Neovim workflow inventory

This is a requirements document for making our Neovim configuration feel as
complete and discoverable as Zed while remaining dependable on Helios 3 over
SSH/tmux. It describes workflows, not merely installed plugins.

Baseline: 2026-08-30. Zed means the Linux keymap with Vim mode enabled.
LazyVim means its current defaults; anything requiring a LazyVim extra is
marked **(extra)**. **Ours** means the current [config/init.lua](config/init.lua),
not a proposed future state.

`<leader>` is Space. Status in the **Ours** column:

- ✅: configured and has a reasonably discoverable mapping
- ◐: possible through Neovim or an installed plugin, but incomplete or hard to discover
- ❌: not provided by the current configuration

Current snapshot: **132 complete**, **11 partial**, and **31 missing** out of
174 workflows. Counting complete and partial support, ours covers **143/174
(82.2%)**.

## Projects and files

| Workflow | Zed (Vim mode) | LazyVim | Ours now |
| --- | --- | --- | --- |
| Open a directory as a project | `zed DIR` or `Ctrl-O` | `nvim DIR`; **project extra:** `<leader>fp` | ✅ `nvim DIR`; `<leader>fp` restores a known project/session |
| Find a file in the project | `Ctrl-P` | `<leader><space>` or `<leader>ff` | ✅ `<leader><space>` or `<leader>ff` (project root) |
| Find a Git-tracked file | File finder, filtered by project | `<leader>fg` | ✅ `<leader>fi` |
| Open a recent file | File finder / command palette | `<leader>fr` | ✅ `<leader>fr` |
| Switch project / recent project | Open Recent | **project extra:** `<leader>fp` | ✅ `<leader>fp` selects and restores a recent project session |
| Toggle project file tree | `Ctrl-Shift-E` or `:Explore` | `<leader>e` (project root), `<leader>E` (cwd) | ✅ Neo-tree: `<leader>fe` (project), `<leader>fE` (cwd) |
| Reveal current file in tree | Project Panel auto-reveals it | Explorer follows/reveals current file | ✅ `<leader>fe`; Neo-tree then follows the current file |
| Preview a file without keeping it open | Space in Project Panel | Explorer preview | ✅ Neo-tree `P` toggles preview |
| Create a new unnamed file | `Ctrl-N` / project panel | `<leader>fn` | ✅ `<leader>fn` |
| Create file/directory in the tree | Project Panel `Ctrl-N` / `Alt-Ctrl-N` | Explorer actions | ✅ Neo-tree `a` |
| Rename/move/delete a file | Project Panel; `F2` renames | Explorer actions; LSP-aware rename via `<leader>cR` | ✅ Neo-tree `r`, `m`, `d`; not LSP-file-operation-aware |
| Copy a file path | Command palette actions | Picker/explorer actions; `%` expansions in commands | ✅ `<leader>fy` copies the absolute current-file path |
| Work from project root vs current directory | Workspace roots are explicit | Lowercase picker maps use detected root; uppercase variants use cwd | ✅ Lowercase find/grep/tree maps prefer the Git root, then `Cargo.toml`; uppercase variants use cwd |
| Multiple workspace roots | Add folders to Zed workspace | Possible, but root selection is LSP/cwd based | ❌ No explicit multi-root workflow |
| Project-local editor/LSP settings | `.zed/settings.json` | Neovim/LazyVim config overrides; project-local config possible | ✅ Trusted `.nvim.lua` via `exrc`; important for Oxide custom `rust-analyzer` commands |
| Restore project session after reconnect | Zed restores workspace state / recent projects | `persistence.nvim`: `<leader>qs`, `<leader>ql`, `<leader>qS` | ✅ Persistence: `<leader>qs`, `<leader>ql`, `<leader>qS` |
| Persistent undo across restarts | Built in | Enabled by default | ✅ `undofile` is enabled |
| Read rendered Markdown | Built-in Markdown preview | Render-markdown in the default setup | ✅ Automatic in Markdown; `<leader>mt` toggles and `<leader>mp` enters preview mode |

## Finding, searching, and replacing

| Workflow | Zed (Vim mode) | LazyVim | Ours now |
| --- | --- | --- | --- |
| Search within current buffer | `/`, `?`, `n`, `N`; GUI search via `Ctrl-F` if rebound | `/`, `?`, `n`, `N` with improved result centering | ✅ Native `/`, `?`, `n`, `N`; Escape clears highlight |
| Search text across project | `g/` or `Ctrl-Shift-F`; results are an editable multibuffer | `<leader>/` or `<leader>sg`; picker results | ✅ `<leader>/` or `<leader>fg`; uppercase `<leader>fG` searches cwd |
| Search word/selection across project | Text finder / project search | `<leader>sw` in normal or visual mode | ✅ `<leader>fw` in normal or visual mode |
| Search only open buffers | Search UI | `<leader>sB` | ✅ `<leader>sB` |
| Search current buffer lines with a picker | Buffer search / outline | `<leader>sb` | ✅ `<leader>sb` |
| Search and replace across files | Edit Zed's project-search multibuffer | `<leader>sr` (`grug-far`) | ✅ `<leader>sr` (`grug-far`) |
| Restrict search to path/glob/file type | Project Search filters | Picker options; `grug-far` file filters | ✅ Grug-far exposes file filters in the replace buffer |
| Resume last picker/search | Reopen search tab | `<leader>sR` | ✅ `<leader>sR` |
| Find symbol in current document | `gs` or `Ctrl-Shift-O` | `<leader>ss`; persistent symbols with `<leader>cs` | ✅ `<leader>fs` |
| Find symbol across workspace | `gS` or `Ctrl-T` | `<leader>sS` | ✅ `<leader>fS` |
| Search diagnostics | Diagnostics multibuffer / `:clist` | `<leader>sd` or `<leader>xx` | ✅ `<leader>fd` picker; `<leader>q` location list |
| Search commands / command palette | `Ctrl-Shift-P`; `:` also searches Zed actions in Vim mode | `:` for Ex commands; `<leader>sC` command picker; which-key for prefixes | ✅ `<leader>sC`; Space opens which-key prefixes |
| Search keybindings | Keymap editor / command palette | `<leader>sk` and which-key | ✅ `<leader>sk`; `<leader>?` limits which-key to buffer mappings |
| Search help and manuals | Zed docs / command palette | `<leader>sh`, `<leader>sM` | ✅ `<leader>fh` for help, `<leader>sM` for man pages |
| Search marks, jumps, registers, history | Zed navigation/history actions | `<leader>sm`, `<leader>sj`, `<leader>s"`, `<leader>s/`, `<leader>sc` | ✅ Same `<leader>s…` picker mappings |
| Navigate TODO/FIXME/HACK comments | Text/project search | `]t`, `[t`, `<leader>xt` | ✅ `]t`, `[t`, `<leader>st`, or `<leader>xt` |

## Editing and structural navigation

| Workflow | Zed (Vim mode) | LazyVim | Ours now |
| --- | --- | --- | --- |
| Ordinary motions, operators, text objects | Vim emulation | Native Neovim | ✅ Native Neovim |
| Comment a line or selection | `gcc`, visual `gc` | Native `gcc` / `gc` | ✅ Native Neovim 0.11 mappings |
| Add/change/delete surrounding pairs | `ys`, `cs`, `ds` | **mini-surround extra:** `gsa`, `gsr`, `gsd` | ✅ `ys`, `cs`, `ds` (`nvim-surround`) |
| Automatic closing pairs | Built in | `mini.pairs` | ✅ `nvim-autopairs`, integrated with completion |
| Select syntax-aware enclosing node | Semantic selection | `Ctrl-Space` / Backspace via Flash Tree-sitter | ✅ `Ctrl-Space` grows Tree-sitter selection; Backspace shrinks it |
| Jump quickly to visible text | Search/motions | `s` (Flash labels) | ✅ `s` labels visible matches; `S` uses Tree-sitter targets |
| Move line/selection up or down | Editor actions | `Alt-J`, `Alt-K` | ✅ `Alt-J`, `Alt-K` in normal or visual mode |
| Keep visual selection after indent | Editor action | `<` and `>` reselect | ✅ `<` and `>` reselect |
| Record/replay a macro | `q{register}`, `@{register}` | Native Neovim | ✅ Native Neovim |
| Repeat last edit | `.` | Native Neovim | ✅ Native Neovim |
| Navigate camelCase/snake_case subwords | Optional Zed bindings | Plugin/extra or ordinary word motions | ❌ Ordinary Vim word motions only |
| Indentation guides / active scope | Built in | Snacks indent/scope; toggle `<leader>ug` | ❌ No indent/scope UI |
| Code folding | Syntax-aware folding | LSP/Tree-sitter folds; native `z` commands | ✅ Tree-sitter fold expression with native `z` commands; folds start open |
| Toggle wrap/spell/line numbers/inlay/UI features | Settings / command palette | `<leader>u...` toggle namespace | ✅ `<leader>uw/us/un/ud` plus `<leader>lh` for inlay hints |
| Yank/paste history | Clipboard/history actions | **yanky extra:** `<leader>p`, `[y`, `]y` | ✅ Persistent Yanky ring: `<leader>p`, `[y`, `]y` |
| Format current file/range manually | Format action | `<leader>cf`; injected languages `<leader>cF` | ✅ Rust buffer `<leader>lf`; no generic non-Rust formatter pipeline |
| Format automatically on save | Configurable per language | Enabled by default, toggle with `<leader>uf` / `<leader>uF` | ✅ Rust only, synchronously through LSP; no toggle |
| Save quickly from any mode | `Ctrl-S` / autosave setting | `Ctrl-S` | ✅ `Ctrl-S` in normal, insert, or visual mode |

## Buffers, tabs, windows, and layout

| Workflow | Zed (Vim mode) | LazyVim | Ours now |
| --- | --- | --- | --- |
| Understand open-file model | GUI tabs are files | Bufferline displays buffers as tab-like items; Neovim tabs remain window layouts | ✅ Bufferline visualizes files; `<leader><tab>` explicitly owns tab layouts |
| Switch recent/open file | `Ctrl-Tab` MRU switcher | `<leader>,` or `<leader>fb` picker; `<leader>bb` alternate buffer | ✅ `<leader>fb` picker; `<leader>bb` alternate buffer |
| Next/previous open buffer | Tab actions | `Shift-H`/`Shift-L` or `[b`/`]b` | ✅ `Shift-H`/`Shift-L` or `[b`/`]b` |
| Close current file without breaking layout | `:bd` / close tab | `<leader>bd` | ✅ `<leader>bd` |
| Close other/hidden buffers | Tab actions | `<leader>bo`, `<leader>bi` | ✅ `<leader>bo`, `<leader>bi`; modified buffers are kept |
| Pin/reorder displayed buffers | Pin/reorder tabs | Bufferline maps such as `<leader>bp`, `[B`, `]B` | ✅ `<leader>bp` pins; `[B`/`]B` reorder Bufferline entries |
| Split horizontally/vertically | `:sp`, `:vs` | `<leader>-`, vertical-split mapping; native `Ctrl-W s/v` | ✅ `<leader>-`, `<leader>\|`, or native `Ctrl-W s/v` |
| Focus adjacent pane | `Ctrl-W h/j/k/l` | `Ctrl-H/J/K/L` and native `Ctrl-W` | ✅ `Ctrl-H/J/K/L`, including from a terminal |
| Resize pane | Mouse / actions | `Ctrl-Arrow` | ✅ `Ctrl-Arrow` |
| Open definition in a split | `Ctrl-W gd` | Open from picker in split or split then `gd` | ✅ `Ctrl-W gd` vertical; `Ctrl-W gD` horizontal |
| Zoom/maximize current pane | Pane zoom action | `<leader>wm` | ✅ `<leader>wm` toggles maximize/equalize |
| Distraction-free / Zen mode | Centered layout settings | `<leader>uz` | ✅ `<leader>uz` toggles a centered 100-column Zen window |
| Create/navigate Neovim tab layouts | Zed file tabs | `<leader><tab>...` | ✅ `<leader><tab>` provides create/close/first/last/next/previous mappings |
| Scratch buffer | New untitled tab | `<leader>.`, choose with `<leader>S` | ✅ Persistent project scratch with `<leader>.`; select/new named scratches with `<leader>S`/`<leader>sN` |
| Restore layout/session | Workspace restore | Persistence mappings | ✅ `<leader>qs`, `<leader>ql`, or `<leader>qS` |

## Completion, snippets, and inline assistance

| Workflow | Zed (Vim mode) | LazyVim | Ours now |
| --- | --- | --- | --- |
| Trigger completion | Automatic; insert `Ctrl-X Ctrl-O` | Automatic Blink; key behavior shown in completion menu | ✅ Automatic `nvim-cmp`; `Ctrl-Space` forces it |
| Accept exact selected completion | Enter/Tab according to menu | Enter / `Ctrl-Y` depending on preset | ✅ Enter, but only if an item was explicitly selected |
| Navigate completion items | Menu keys | Tab/Shift-Tab and menu keys | ✅ Tab/Shift-Tab |
| Read completion documentation | Completion detail pane | Auto documentation; `Ctrl-B`/`Ctrl-F` scroll | ✅ `Ctrl-B`/`Ctrl-F`; not automatically obvious |
| Expand and jump through snippets | LSP snippets / editor snippets | Blink snippets / configured engine | ✅ LuaSnip; Tab/Shift-Tab |
| Load a useful snippet library | Zed language snippets | `friendly-snippets` with Blink | ✅ `friendly-snippets` is lazy-loaded into LuaSnip |
| Signature help while typing | Automatically displayed / language action | Insert `Ctrl-K`; normal `gK` | ✅ Insert `Ctrl-K` or normal `gK` |
| AI inline completion/chat/edit | Native Agent/Assistant; insert `Ctrl-X Ctrl-A` for inline assistant | Opt-in AI extras (Copilot, Sidekick, Avante, Claude Code, etc.) | ❌ No AI integration |

## LSP and code intelligence

| Workflow | Zed (Vim mode) | LazyVim | Ours now |
| --- | --- | --- | --- |
| Go to definition | `gd` | `gd` | ✅ `gd`; waits for indexing |
| Go to declaration | `gD` | `gD` | ✅ `gD` |
| Go to type definition | `gy` | `gy` | ✅ `gy` (also `grt`); waits for indexing |
| Go to implementation | `gI` | `gI` | ✅ `gI` (also `gri`); waits for indexing |
| Find all references/usages | `gA` | `gr` | ✅ `gA` (also `grr`); waits for indexing |
| Hover type/docs | Hover action / Vim `K` where applicable | `K` | ✅ `K` from Neovim LSP defaults |
| Rename symbol | `cd` | `<leader>cr` | ✅ `cd` (also `grn`) |
| Show code actions | `g.` | `<leader>ca` | ✅ `g.` (also `gra`) |
| Source/organize-import actions | Code actions | `<leader>cA`; language extras may add organize-import maps | ✅ `<leader>cA` requests source actions |
| Run/refresh code lens | Inline run buttons/actions | `<leader>cc`, `<leader>cC` | ✅ `<leader>cc` runs; `<leader>cC` refreshes code lenses |
| Incoming/outgoing call hierarchy | Language action | `gai`, `gao` | ✅ `gai`, `gao` |
| Navigate highlighted references | Editor selection/navigation | `[[`, `]]` when supported | ✅ References highlight on hold; `[[`/`]]` navigate them |
| Toggle inlay hints | Language settings / command palette | `<leader>uh` | ✅ `<leader>lh` |
| Inspect server state/configuration | Language-server status menu/logs | `<leader>cl` LSP info; health checks | ✅ `:LspInfo`/`<leader>li`; `:LspLog`/`<leader>ll` |
| Restart/stop language server | Command palette actions | `:LspRestart`, `:LspStop` through lspconfig tooling | ✅ `:LspRestart`/`<leader>lr`; `:LspStop`/`<leader>ls` |
| Load nonstandard project server command | Project settings | Per-server/project overrides | ✅ `.nvim.lua` can replace `rust_analyzer.cmd`, ideal for Hubris |
| Add another language server | Zed extension/settings | Enable LazyVim language extra or configure lspconfig | ❌ Rust is the only configured server; another server needs a small config module |

## Diagnostics and problems

| Workflow | Zed (Vim mode) | LazyVim | Ours now |
| --- | --- | --- | --- |
| See diagnostics inline/gutter | Built in | Built in | ✅ Signs and virtual text (not limited to current line despite the comment's wording) |
| Explain diagnostic under cursor | `gh` / hover diagnostic | `<leader>cd` | ✅ `gh` (also `<leader>e`) |
| Next/previous diagnostic | `]d`, `[d` | `]d`, `[d` | ✅ `]d`, `[d` |
| Next/previous error or warning only | Diagnostics actions | `]e`/`[e`, `]w`/`[w` | ✅ `]e`/`[e`, `]w`/`[w` |
| Browse all project diagnostics | `:clist` / diagnostics multibuffer | `<leader>xx` Trouble or `<leader>sd` picker | ✅ `<leader>xx` panel or `<leader>fd` picker |
| Browse current-buffer diagnostics | Diagnostics filter | `<leader>xX` / `<leader>sD` | ✅ `<leader>xX` panel or `<leader>fD` picker |
| Persistent diagnostics/symbol side panel | Diagnostics / Outline panels | Trouble `<leader>xx`, `<leader>cs` | ✅ Trouble: `<leader>xx`, `<leader>cs` |
| Toggle diagnostics globally/per buffer | Settings/actions | `<leader>ud` | ✅ `<leader>ud` toggles the current buffer |
| Send diagnostics to list and navigate | Diagnostics multibuffer | Trouble / location list / quickfix | ✅ `<leader>q` creates location list; native `[l`/`]l` navigate, but workflow is undocumented |

## Rust development

| Workflow | Zed (Vim mode) | LazyVim | Ours now |
| --- | --- | --- | --- |
| Obtain/use `rust-analyzer` | Finds system version or downloads one | **Rust extra:** requires `rust-analyzer` on PATH; warns when absent | ✅ Verifies the real command, warns when Rustup's component is missing, and offers `:RustAnalyzerInstall` / `<leader>lI` |
| See indexing/check progress | Status bar language-server indicator | LSP progress/notifications | ✅ Fidget, plus navigation waits up to 60 seconds for indexing |
| Run `cargo check`/Clippy on save | rust-analyzer configuration / flycheck actions | **Rust extra:** rust-analyzer diagnostics, all features/proc macros enabled | ✅ rust-analyzer runs `clippy` on save |
| Run current binary/example/test runnable | Inline run button / task picker | **Rust extra:** `:RustLsp runnables` / `:RustLsp run` | ❌ Open terminal and type the Cargo command |
| Rerun last runnable | Rerun task | **Rust extra:** `:RustLsp! runnables` or task/test tooling | ❌ No remembered runner |
| Run nearest test | Inline run button | **test + Rust extras:** `<leader>tr` | ❌ Terminal `cargo test name` manually |
| Run current/all test files | Task/test actions | **test + Rust extras:** `<leader>tt`, `<leader>tT` | ❌ Terminal only |
| View test tree/output and jump to failures | Test panel / terminal | **test extra:** `<leader>ts`, `<leader>to`, `<leader>tO` | ❌ Terminal output only; no errorformat/quickfix integration |
| Expand macro | rust-analyzer action | **Rust extra:** `:RustLsp expandMacro` | ❌ LSP extension exists, but native config exposes no command |
| Explain Rust error code | Diagnostic/code action | **Rust extra:** `:RustLsp explainError` | ◐ `rustc --explain` in terminal only |
| Open Cargo.toml dependency docs/update info | Cargo.toml integration | **Rust extra:** `crates.nvim` hover/actions/completion | ❌ Plain TOML highlighting; no crates integration |
| Debug a Rust target | Built-in Rust debugger / debug panel | **Rust + DAP extras:** `<leader>dr` chooses debuggables; DAP mappings control session | ❌ No DAP/debug adapter. LazyVim's default codelldb library-path logic also needs an illumos override |
| Use per-project custom analyzer command | Project settings | rustaceanvim/LSP override | ✅ `.nvim.lua`, including Oxide `cargo xtask rust-analyzer` wrappers |
| Switch target/features/check command per project | Project settings | rustaceanvim settings/project override | ◐ Possible in `.nvim.lua`, but there is no template or documented recipe |
| Edit Cargo.toml with completion | Built-in TOML + crate knowledge | **Rust extra:** crates.nvim | ◐ Tree-sitter TOML only; no TOML LSP or crate completion |

## Git and code review

| Workflow | Zed (Vim mode) | LazyVim | Ours now |
| --- | --- | --- | --- |
| See modified/staged lines in gutter | Built-in Git status | Gitsigns; staged signs | ✅ Gitsigns; separate staged signs |
| See current-line blame | Git blame actions | `<leader>gb` for selected line; other Gitsigns blame maps | ✅ Always-on delayed inline blame; toggle `<leader>hb` |
| Next/previous changed hunk | `]c` / Git actions | `]h`, `[h` | ✅ `]c`, `[c` |
| Preview current hunk | Inline diff action / `:diff` | `<leader>ghp` | ✅ `<leader>hp` or `<leader>hi` |
| Stage/unstage selected hunk/lines | Git panel/diff actions | `<leader>ghs` | ✅ `<leader>hs`, including visual selection |
| Discard/reset hunk | `:revert` / diff action | `<leader>ghr` | ✅ `<leader>hr` |
| Stage/reset whole file | Git panel | `<leader>ghS`, `<leader>ghR` | ✅ `<leader>hS`, `<leader>hR` |
| Open full repository status and stage files | `:Git` Git panel | Lazygit `<leader>gg` when installed; picker `<leader>gs` | ✅ Fugitive `<leader>gg`; picker `<leader>gs` |
| Diff current file against index/HEAD | Git diff view | `<leader>ghd`, `<leader>ghD` | ✅ `<leader>gd`, `<leader>hd`, `<leader>hD` |
| Review all changes as a file tree + diff | Git panel/diff | Picker or optional diffview/Neogit extras | ✅ Diffview `<leader>gv` |
| View current file history | File history action | `<leader>gf` | ✅ Diffview `<leader>gh` |
| View repository commit history | Git log | `<leader>gl` / `<leader>gL` | ✅ `<leader>gc` picker; Fugitive commands also available |
| Full blame view | Git blame panel | Gitsigns blame buffer | ✅ `<leader>gb` Fugitive blame |
| Commit/push/pull/rebase | Git panel | Lazygit when installed, or terminal | ✅ Fugitive `:Git` supports these, but only status/diff/blame are documented in maps |
| Resolve merge conflicts | Git conflict UI | Neovim diff/Git UI, optional extras | ✅ Conflict markers and choices: `co/ct/cb/c0`, `[x`/`]x`, and quickfix commands |
| Open/copy forge URL for line/selection | Git permalink actions | `<leader>gB`, `<leader>gY` | ❌ No git-browse integration |
| Browse GitHub issues/PRs/reviews | Native collaboration/forge integration varies | Optional Octo/GitHub extras | ❌ No forge integration |

## Terminal, tasks, builds, and tests

| Workflow | Zed (Vim mode) | LazyVim | Ours now |
| --- | --- | --- | --- |
| Toggle an integrated terminal | `Ctrl-Backtick` or `:term` | `Ctrl-/` or `<leader>ft` | ✅ `Ctrl-/` or `<leader>tt` toggles one reusable split |
| Open terminal at project root vs cwd | Terminal settings/tasks | `<leader>ft` root, `<leader>fT` cwd | ✅ `<leader>tt` opens at project root; `<leader>tT` opens at cwd |
| Move between editor and terminal panes | Dock/pane navigation | Terminal-aware window navigation | ✅ `Ctrl-H/J/K/L` works directly from terminal mode |
| Create/select multiple named terminals | Terminal panel | Snacks terminal instances | ✅ `<leader>tn` creates/toggles a named terminal; `<leader>ts` selects one |
| Define project tasks | `.zed/tasks.json` | **Overseer extra:** project templates/tasks | ❌ Shell/Make/Cargo files exist outside the editor; no task UI |
| Pick and run a task/command | `Ctrl-Shift-R` | **Overseer extra:** `<leader>oo` | ❌ Type command in terminal |
| Rerun last task | Terminal/task rerun action | Overseer task actions or test runner | ❌ Shell history only |
| Monitor/background/stop tasks | Terminal task tabs/panel | **Overseer extra:** `<leader>ow`, `<leader>ot` | ❌ tmux/shell job control only |
| Build and turn compiler errors into navigable items | Tasks/diagnostics | Overseer/`:make`/language extras | ◐ Native `:make` and quickfix exist, but `makeprg`/`errorformat` are not configured |
| Run an arbitrary shell command | Terminal/task picker | Terminal or `:!command` | ✅ `:!command` / `:terminal`, though undiscoverable |
| Keep work alive through disconnects | Zed remote session behavior | tmux owns persistence, not LazyVim | ✅ tmux can preserve Neovim and shells; editor config adds nothing |

## Debugging

| Workflow | Zed (Vim mode) | LazyVim | Ours now |
| --- | --- | --- | --- |
| Choose/start debug target | Debug panel / `F4` contextual task | **DAP extra:** `<leader>dc`; Rust extra offers `<leader>dr` debuggables | ❌ No DAP |
| Toggle/condition breakpoint | Debug UI/actions | **DAP extra:** `<leader>db`, `<leader>dB` | ❌ No DAP |
| Continue/pause/terminate | Debug toolbar/actions | **DAP extra:** `<leader>dc`, `<leader>dP`, `<leader>dt` | ❌ No DAP |
| Step into/over/out | Debug toolbar / function keys | **DAP extra:** `<leader>di`, `<leader>dO`, `<leader>do` | ❌ No DAP |
| Inspect scopes, variables, stack | Debug panel | **DAP UI extra:** `<leader>du` | ❌ No DAP UI |
| Evaluate expression under cursor/selection | Debug console/action | **DAP UI extra:** `<leader>de` | ❌ No DAP |
| Open debug REPL | Debug console | **DAP extra:** `<leader>dr` (conflicts conceptually with Rust debuggables based on context) | ❌ No DAP |
| Debug nearest Rust test | Inline debug action | **test + DAP + Rust extras:** `<leader>td` | ❌ No DAP/test adapter |
| Debug on illumos | Zed does not run there | Requires an illumos-compatible LLDB adapter and config override; default Rust-extra codelldb assumptions are Linux/macOS-oriented | ❌ Must be designed and verified; cannot assume Mason's CodeLLDB binary works |

## Discovery, maintenance, and troubleshooting

| Workflow | Zed (Vim mode) | LazyVim | Ours now |
| --- | --- | --- | --- |
| Discover available commands | `Ctrl-Shift-P`; searchable actions | Which-key on Space/prefixes; `<leader>sC` | ✅ Space opens which-key; `<leader>sC` searches commands |
| Discover current-buffer mappings | Keymap editor/context view | `<leader>?` | ✅ `<leader>?` for buffer-local which-key; `<leader>sk` searches all maps |
| Know which plugin owns a behavior | Extensions/settings UI | `:Lazy`, which-key descriptions, `:verbose map` | ✅ Which-key surfaces descriptions; `:Lazy` and `:verbose map` provide provenance |
| Install/update/rollback plugins | Zed extensions UI | `:Lazy`; lockfile-based rollback | ✅ `:Lazy`; the lockfile is tracked beside the config |
| Reproduce exact plugin versions on Helios | Zed manages its version/extensions | Commit `lazy-lock.json` | ✅ `config/lazy-lock.json` is the configured, tracked lockfile |
| Install/update language tools | Zed extensions/downloads | Mason UI plus external/system overrides | ◐ Rust analyzer has `:RustAnalyzerInstall`; other tools remain external (`rustup`, IPS/pkgsrc, Cargo) |
| Check overall health | Status/log actions | `:checkhealth`, `:LazyHealth`/plugin health checks | ✅ `:ConfigDoctor`/`<leader>uD` checks dependencies; `:ConfigHealth`/`<leader>uc` runs plugin checks |
| Inspect LSP/log/indexing failures | Language-server logs/status | LSP info/log commands and health checks | ✅ `<leader>li/ll/lr/ls` inspect state/logs and restart or stop clients |
| Profile slow startup | Zed diagnostics | `:Lazy profile` / startup profiling | ✅ `:ConfigProfile` or `<leader>up` opens Lazy's profile |
| Learn the chosen key vocabulary | Zed Vim docs | Which-key groups and generated keymap reference | ✅ Which-key groups the `b/c/f/g/h/l/m/q/s/t/u/w/x` leader families |
| Keep configuration modular | Settings/keymap/tasks files | Standard `lua/config` and `lua/plugins` modules | ✅ `init.lua` only orchestrates named `lua/config` and domain-based `lua/plugins` modules |
| Work without Internet after provisioning | Installed app/extensions remain | Plugins/tools must already be cached or packaged | ◐ Plugins are cached after first sync; bootstrap needs GitHub; no offline/bootstrap plan |

## SSH, tmux, and clipboard

| Workflow | Zed (Vim mode) | LazyVim | Ours now |
| --- | --- | --- | --- |
| Copy editor text to local workstation clipboard | Zed is the local GUI | Neovim `+` register via clipboard provider/OSC 52; terminal and tmux must pass it through | ◐ `clipboard=unnamedplus` is set, but no verified OSC 52/tmux policy |
| Paste local clipboard into remote editor | Zed GUI paste | Terminal paste or remote clipboard provider | ◐ Terminal paste works; `+` register may not reflect the local clipboard |
| Preserve colors, undercurl, and special keys | GUI rendering | Depends on terminal, `$TERM`, and tmux overrides | ◐ `termguicolors` is enabled; no documented tmux/terminal requirements |
| Display icons reliably | GUI icons/fonts | Nerd Font on the local terminal | ◐ Config uses Nerd Font OS glyphs but does not verify/fallback cleanly for a plain font |
| Recover after SSH disconnect | Zed remote workspace behavior | tmux/session plugin | ✅ tmux preserves live work; Persistence restores saved layouts and `undofile` preserves history |
| Open a URL/file with system GUI | Zed opens locally | `gx` invokes system handler on remote host unless integrated specially | ◐ Native `gx` is unlikely to do the desired thing on headless Helios |

## Collaboration and AI

| Workflow | Zed (Vim mode) | LazyVim | Ours now |
| --- | --- | --- | --- |
| Chat/agent over project files | Native Agent Panel | Optional Sidekick/Claude Code/Avante/CopilotChat extras | ❌ No integration; use an external CLI/tmux pane |
| Inline AI edit or completion | Native assistant/Copilot support | Optional AI completion/chat extras | ❌ No integration |
| Review AI-generated diffs before accepting | Native agent diff UI | Depends on selected AI extra | ❌ External CLI plus Git/Diffview can review resulting changes manually |

## Initial gaps suggested by the inventory

This section records the gaps that informed the first implementation pass; it
is historical context, while the status tables above describe the current config.

| Priority | Capability cluster | Why it matters |
| --- | --- | --- |
| P0 | Discoverability: which-key, command/keymap pickers, coherent Zed-compatible LSP keys | Existing capabilities feel missing when their commands cannot be found or remembered |
| P0 | Project tree and file operations | This is the largest everyday gap relative to Zed |
| P0 | Terminal/task/test workflow | Rust development currently falls out to an unstructured shell for every run/test cycle |
| P0 | Session, persistent undo, and SSH/tmux clipboard policy | Remote work makes recovery and clipboard behavior foundational rather than decorative |
| P1 | Rust actions: runnables, tests, macro expansion, errors, Cargo.toml/crates | Native LSP covers navigation but not rust-analyzer's useful extensions |
| P1 | Diagnostics/symbol panel and project replace | Pickers are good for jumping, but not for persistent triage or editing many results |
| P1 | Editing affordances: surround, autopairs, and structural selection | Zed provides these without setup; ours currently does not |
| P1 | Buffer/window ergonomics | The underlying model works, but routine switching/closing/layout operations are obscure |
| P2 | Debugging | Valuable, but illumos adapter support must be proven before building UI around it |
| P2 | AI integration | Depends on whether the Zed assistant was part of the actual workflow |
| P2 | Forge/PR integration | Git editing/review is already strong; remote forge operations can remain in CLI initially |

## Sources and scope notes

- [Zed: finding and navigation](https://zed.dev/docs/finding-navigating)
- [Zed: Vim mode](https://zed.dev/docs/vim)
- [Zed: project panel](https://zed.dev/docs/project-panel)
- [Zed: multibuffers](https://zed.dev/docs/multibuffers)
- [Zed: running and testing](https://zed.dev/docs/running-testing)
- [Zed: tasks](https://zed.dev/docs/tasks)
- [Zed: debugger](https://zed.dev/docs/debugger)
- [Zed: terminal](https://zed.dev/docs/terminal)
- [LazyVim: generated current keymap reference](https://www.lazyvim.org/keymaps)
- [LazyVim: Rust extra](https://www.lazyvim.org/extras/lang/rust)
- [LazyVim: current defaults and configuration](https://www.lazyvim.org/configuration/general)
- [Our current configuration](config/init.lua)

The table intentionally distinguishes a dedicated workflow from a feature that
is merely technically possible. Neovim can perform almost every item through an
Ex command, Lua expression, shell escape, or plugin. That does not make the
workflow complete, discoverable, or pleasant.
