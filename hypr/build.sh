#!/usr/bin/env bash

set -euo pipefail

BASE_DIR=$(CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
DOTFILES_DIR=$(CDPATH= cd -- "$BASE_DIR/.." && pwd)
BACKUP_DIR="$HOME/.dotfiles_backup/wayland-$(date +%Y%m%d-%H%M%S)"
BACKUP_CREATED=false

link_item() {
    local source=$1
    local target=$2

    if [ ! -e "$source" ]; then
        printf 'Missing dotfile source: %s\n' "$source" >&2
        exit 1
    fi

    mkdir -p "$(dirname -- "$target")"

    if [ -L "$target" ] && [ "$(readlink -f -- "$target")" = "$(readlink -f -- "$source")" ]; then
        printf 'Already linked: %s\n' "$target"
        return
    fi

    if [ -e "$target" ] || [ -L "$target" ]; then
        local relative_target=${target#"$HOME"/}
        local backup_target="$BACKUP_DIR/$relative_target"

        mkdir -p "$(dirname -- "$backup_target")"
        mv -- "$target" "$backup_target"
        BACKUP_CREATED=true
        printf 'Backed up: %s -> %s\n' "$target" "$backup_target"
    fi

    ln -s -- "$source" "$target"
    printf 'Linked: %s -> %s\n' "$target" "$source"
}

link_item "$BASE_DIR/hyprland.lua" "$HOME/.config/hypr/hyprland.lua"
link_item "$BASE_DIR/config" "$HOME/.config/hypr/config"
link_item "$BASE_DIR/xdph.conf" "$HOME/.config/hypr/xdph.conf"
link_item "$DOTFILES_DIR/noctalia/config.toml" "$HOME/.config/noctalia/config.toml"
link_item "$DOTFILES_DIR/noctalia/settings.toml" "$HOME/.local/state/noctalia/settings.toml"

if [ "$BACKUP_CREATED" = true ]; then
    printf 'Backups saved under: %s\n' "$BACKUP_DIR"
fi
