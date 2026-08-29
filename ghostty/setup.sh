#!/usr/bin/env bash
set -euo pipefail
. "$(CDPATH= cd -- "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)/.setup-lib.sh"

setup ghostty \
    --pacman "ghostty"
link config.ghostty .config/ghostty/config
