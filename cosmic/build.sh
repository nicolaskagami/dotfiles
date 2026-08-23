#!/usr/bin/env bash

set -euo pipefail

SOURCE_DIR=$(CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
TARGET="$HOME/.config/cosmic"
BACKUP_DIR="$HOME/.dotfiles_backup/cosmic-$(date +%Y%m%d-%H%M%S)"

if [ -L "$TARGET" ] && [ "$(readlink -f -- "$TARGET")" = "$(readlink -f -- "$SOURCE_DIR")" ]; then
    printf 'Already linked: %s\n' "$TARGET"
    exit 0
fi

if [ -e "$TARGET" ] || [ -L "$TARGET" ]; then
    mkdir -p "$BACKUP_DIR"
    mv -- "$TARGET" "$BACKUP_DIR/cosmic"
    printf 'Backed up: %s\n' "$BACKUP_DIR/cosmic"
fi

mkdir -p "$(dirname -- "$TARGET")"
ln -s -- "$SOURCE_DIR" "$TARGET"
printf 'Linked: %s -> %s\n' "$TARGET" "$SOURCE_DIR"
