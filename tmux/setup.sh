#!/usr/bin/env bash
set -euo pipefail
. "$(CDPATH= cd -- "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)/.setup-lib.sh"

setup tmux \
    --pacman "tmux" \
    --apt "tmux" \
    --pkgin "tmux" \
    --ips "terminal/tmux"
link tmux.conf .config/tmux/tmux.conf
