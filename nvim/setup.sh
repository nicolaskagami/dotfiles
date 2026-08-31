#!/usr/bin/env bash
set -euo pipefail
. "$(CDPATH= cd -- "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)/.setup-lib.sh"

setup nvim \
    --pacman "neovim" \
    --apt "neovim" \
    --pkgin "neovim"
setup git \
    --pacman "git" \
    --apt "git" \
    --pkgin "git" \
    --ips "developer/versioning/git"
setup rg \
    --pacman "ripgrep" \
    --apt "ripgrep" \
    --pkgin "ripgrep"

tree_sitter_cli_ok() {
    command -v tree-sitter >/dev/null 2>&1 &&
        tree-sitter --version 2>/dev/null |
        awk '{
            found = 1
            split($2, version, ".")
            ok = version[1] > 0 || version[2] > 26 ||
                (version[2] == 26 && version[3] >= 1)
        } END { exit !(found && ok) }'
}

if nvim --headless --clean \
    "+lua vim.cmd.cquit(vim.fn.has('nvim-0.12') == 1 and 0 or 1)"; then
    if [ "$(uname -s)" = SunOS ]; then
        if ! tree_sitter_cli_ok; then
            if ! command -v cargo >/dev/null 2>&1; then
                printf 'Neovim 0.12 requires tree-sitter-cli 0.26.1+; install it with Cargo.\n' >&2
                exit 1
            fi
            cargo install tree-sitter-cli --locked
        fi
    else
        setup tree-sitter \
            --pacman "tree-sitter-cli" \
            --apt "tree-sitter-cli"
    fi
    if ! tree_sitter_cli_ok; then
        printf 'Neovim 0.12 requires tree-sitter-cli 0.26.1 or newer.\n' >&2
        exit 1
    fi
fi
if [ "$(uname -s)" = SunOS ]; then
    setup gmake --pkgin "gmake"
    if ! command -v gcc >/dev/null 2>&1 && ! command -v cc >/dev/null 2>&1; then
        printf 'A C compiler is required for Treesitter parsers; expose gcc or cc on PATH.\n' >&2
        exit 1
    fi
else
    setup gcc \
        --pacman "gcc" \
        --apt "gcc"
    setup make \
        --pacman "make" \
        --apt "make"
fi

link config/init.lua .config/nvim/init.lua
