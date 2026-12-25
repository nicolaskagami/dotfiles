#!/usr/bin/env bash
set -euo pipefail
. "$(CDPATH= cd -- "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)/.setup-lib.sh"

setup rofi \
    --pacman "rofi" \
    --apt "rofi" \
    --pkgin "rofi"
# Calculator results are copied with wl-copy in config.rasi.
setup wl-copy \
    --pacman "wl-clipboard" \
    --apt "wl-clipboard" \
    --pkgin "wl-clipboard"
# Ask Rofi which modes it loaded. Plugin names and directories vary by distro.
if ! rofi -no-config -help 2>/dev/null | grep -E '^[[:space:]]*-display-calc[[:space:]]' >/dev/null; then
    install_packages "$(package_manager)" rofi-calc
fi
link config.rasi .config/rofi/config.rasi
link arc-dark.rasi .config/rofi/arc-dark.rasi
