#!/usr/bin/env bash
set -euo pipefail
. "$(CDPATH= cd -- "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)/.setup-lib.sh"

setup zed \
    --pacman "zed"
link settings.json .config/zed/settings.json
link keymap.json .config/zed/keymap.json
