#!/usr/bin/env bash

set -euo pipefail

BASE_DIR=$(CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
DOTFILES_DIR=$(CDPATH= cd -- "$BASE_DIR/.." && pwd)
BACKUP_DIR="$HOME/.dotfiles_backup/sway-$(date +%Y%m%d-%H%M%S)"
BACKUP_CREATED=false

link_item() {
    local source=$1
    local target=$2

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

link_item "$BASE_DIR/config" "$HOME/.config/sway/config"
link_item "$BASE_DIR/move-pane" "$HOME/.config/sway/move-pane"
link_item "$BASE_DIR/cycle-pane" "$HOME/.config/sway/cycle-pane"
link_item "$DOTFILES_DIR/waybar/config.jsonc" "$HOME/.config/waybar/config.jsonc"
link_item "$DOTFILES_DIR/waybar/style.css" "$HOME/.config/waybar/style.css"
link_item "$DOTFILES_DIR/rofi/config.rasi" "$HOME/.config/rofi/config.rasi"
link_item "$DOTFILES_DIR/alacritty/alacritty.toml" "$HOME/.config/alacritty/alacritty.toml"
link_item "$DOTFILES_DIR/mako/config" "$HOME/.config/mako/config"
link_item "$DOTFILES_DIR/swaylock/config" "$HOME/.config/swaylock/config"
link_item "$DOTFILES_DIR/xdg-desktop-portal/sway-portals.conf" "$HOME/.config/xdg-desktop-portal/sway-portals.conf"
link_item "$DOTFILES_DIR/chrome/chrome-flags.conf" "$HOME/.config/chrome-flags.conf"
link_item "$DOTFILES_DIR/environment/10-environment.conf" "$HOME/.config/environment.d/10-environment.conf"

if [ "$BACKUP_CREATED" = true ]; then
    printf 'Backups saved under: %s\n' "$BACKUP_DIR"
fi
