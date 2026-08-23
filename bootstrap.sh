#!/usr/bin/env bash

set -euo pipefail

DOTFILES_DIR=$(CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)

if ! command -v pacman >/dev/null 2>&1; then
    printf 'This bootstrap targets CachyOS and other Arch-based systems.\n' >&2
    exit 1
fi

"$DOTFILES_DIR/sway/install.sh"
"$DOTFILES_DIR/bash/build.sh"
"$DOTFILES_DIR/nvim/setup.sh"
"$DOTFILES_DIR/nerd-fonts/setup.sh"
"$DOTFILES_DIR/git/build.sh"

printf '\nSetup complete. Select Sway at the login screen.\n'
