#!/usr/bin/env bash
set -euo pipefail
. "$(CDPATH= cd -- "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)/.setup-lib.sh"

setup cosmic-settings \
    --pacman "cosmic-settings"
for source in "$SETUP_DIR"/*; do
    [ -d "$source" ] || continue
    name=$(basename "$source")
    link "$name" ".config/cosmic/$name"
done
