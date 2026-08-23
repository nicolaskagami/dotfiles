#!/usr/bin/env bash

set -euo pipefail

SOURCE_DIR=$(CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
SOURCE="$SOURCE_DIR/config/init.lua"
TARGET="$HOME/.config/nvim/init.lua"
BACKUP_DIR="$HOME/.dotfiles_backup/nvim-$(date +%Y%m%d-%H%M%S)"

mkdir -p "$(dirname -- "$TARGET")"

if [ -L "$TARGET" ] && [ "$(readlink -f -- "$TARGET")" = "$(readlink -f -- "$SOURCE")" ]; then
    printf 'Already linked: %s\n' "$TARGET"
    exit 0
fi

if [ -e "$TARGET" ] || [ -L "$TARGET" ]; then
    mkdir -p "$BACKUP_DIR"
    mv -- "$TARGET" "$BACKUP_DIR/init.lua"
    printf 'Backed up: %s\n' "$BACKUP_DIR/init.lua"
fi

ln -s -- "$SOURCE" "$TARGET"
printf 'Linked: %s -> %s\n' "$TARGET" "$SOURCE"
