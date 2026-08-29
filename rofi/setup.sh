#!/usr/bin/env bash
set -euo pipefail
. "$(CDPATH= cd -- "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)/.setup-lib.sh"

setup rofi \
    --pacman "rofi" \
    --apt "rofi" \
    --pkgin "rofi"
link config.rasi .config/rofi/config.rasi
link arc-dark.rasi .config/rofi/arc-dark.rasi
