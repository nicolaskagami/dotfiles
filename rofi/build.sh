#!/usr/bin/env bash

set -euo pipefail

BASE_DIR=$(CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
TARGET="$HOME/.config/rofi/config.rasi"
SOURCE="$BASE_DIR/config.rasi"
BACKUP_DIR="$HOME/.dotfiles_backup/rofi-$(date +%Y%m%d-%H%M%S)"

mkdir -p "$(dirname -- "$TARGET")"

if [ -L "$TARGET" ] && [ "$(readlink -f -- "$TARGET")" = "$(readlink -f -- "$SOURCE")" ]; then
    printf 'Already linked: %s\n' "$TARGET"
    exit 0
fi

if [ -e "$TARGET" ] || [ -L "$TARGET" ]; then
    mkdir -p "$BACKUP_DIR"
    mv -- "$TARGET" "$BACKUP_DIR/config"
    printf 'Backed up: %s\n' "$BACKUP_DIR/config"
fi

ln -s -- "$SOURCE" "$TARGET"
printf 'Linked: %s -> %s\n' "$TARGET" "$SOURCE"
