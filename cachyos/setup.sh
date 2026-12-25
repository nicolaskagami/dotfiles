#!/usr/bin/env bash
set -euo pipefail
. "$(CDPATH= cd -- "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)/.setup-lib.sh"

if ! LC_ALL=C SYSTEMD_COLORS=0 bootctl --no-pager list | grep -E '^[[:space:]]*id: [^ ]+-cachyos-lts\.conf$' >/dev/null; then
    printf 'No CachyOS LTS boot entry found. Boot default unchanged.\n' >&2
    exit 1
fi

# Match future LTS kernel versions as well.
as_root bootctl set-default '*-cachyos-lts.conf'
