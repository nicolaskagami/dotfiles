#!/usr/bin/env bash

set -euo pipefail

SOURCE_DIR=$(CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
TARGET_DIR="$HOME/.config/waybar"
BACKUP_DIR="$HOME/.dotfiles_backup/waybar-$(date +%Y%m%d-%H%M%S)"

link_file() {
    local source=$1
    local target=$2

    if [ -L "$target" ] && [ "$(readlink -f -- "$target")" = "$(readlink -f -- "$source")" ]; then
        printf 'Already linked: %s\n' "$target"
        return
    fi

    if [ -e "$target" ] || [ -L "$target" ]; then
        mkdir -p "$BACKUP_DIR"
        mv -- "$target" "$BACKUP_DIR/$(basename -- "$target")"
        printf 'Backed up: %s\n' "$BACKUP_DIR/$(basename -- "$target")"
    fi

    ln -s -- "$source" "$target"
    printf 'Linked: %s -> %s\n' "$target" "$source"
}

mkdir -p "$TARGET_DIR"
link_file "$SOURCE_DIR/config.jsonc" "$TARGET_DIR/config.jsonc"
link_file "$SOURCE_DIR/style.css" "$TARGET_DIR/style.css"
