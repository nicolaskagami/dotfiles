#!/usr/bin/env bash
set -euo pipefail
. "$(CDPATH= cd -- "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)/.setup-lib.sh"

setup git \
    --pacman "git" \
    --apt "git" \
    --pkgin "git" \
    --ips "developer/versioning/git"
link gitconfig .gitconfig
