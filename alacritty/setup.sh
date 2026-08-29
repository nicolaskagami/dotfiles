#!/usr/bin/env bash
set -euo pipefail
. "$(CDPATH= cd -- "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)/.setup-lib.sh"

setup alacritty \
    --pacman "alacritty" \
    --apt "alacritty" \
    --pkgin "alacritty"
link alacritty.toml .config/alacritty/alacritty.toml
