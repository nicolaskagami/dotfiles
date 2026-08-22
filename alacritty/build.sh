#!/usr/bin/env bash

set -euo pipefail

BASE_DIR=$(CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
TARGET="$HOME/.config/alacritty/alacritty.toml"
BACKUP_DIR="$HOME/.dotfiles_backup/alacritty-$(date +%Y%m%d-%H%M%S)"

mkdir -p "$(dirname -- "$TARGET")"

if [ -L "$TARGET" ] && [ "$(readlink -f -- "$TARGET")" = "$(readlink -f -- "$BASE_DIR/alacritty.toml")" ]; then
    printf 'Already linked: %s\n' "$TARGET"
    exit 0
fi

if [ -e "$TARGET" ] || [ -L "$TARGET" ]; then
    mkdir -p "$BACKUP_DIR"
    mv -- "$TARGET" "$BACKUP_DIR/alacritty.toml"
    printf 'Backed up: %s\n' "$BACKUP_DIR/alacritty.toml"
fi

ln -s -- "$BASE_DIR/alacritty.toml" "$TARGET"
printf 'Linked: %s -> %s\n' "$TARGET" "$BASE_DIR/alacritty.toml"

