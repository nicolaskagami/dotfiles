#!/usr/bin/env bash
set -euo pipefail

. "$(CDPATH= cd -- "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd -P)/.setup-lib.sh"

setup cc \
    --pacman "gcc" \
    --apt "gcc"

mkdir -p "$HOME/.local/bin"
native_client="$HOME/.local/bin/noctalia-msg"
temporary=$(mktemp "${TMPDIR:-/tmp}/noctalia-msg.XXXXXX")
trap 'rm -f "$temporary"' EXIT

cc -O2 -std=c11 -Wall -Wextra -Wpedantic -Werror \
    "$SETUP_DIR/client.c" -o "$temporary"
install -m 755 "$temporary" "$native_client"
printf 'Installed: %s\n' "$native_client"

ipc_config=official.conf
if "$SETUP_DIR/smoke-test" "$native_client"; then
    ipc_config=native.conf
else
    smoke_test_status=$?
    if [ "$smoke_test_status" -eq 2 ]; then
        printf 'Using official Noctalia IPC; rerun this setup inside a running Noctalia session to test the native client.\n'
    else
        printf 'Using official Noctalia IPC because the native compatibility test failed.\n'
    fi
fi

link "$ipc_config" .config/sway/noctalia-ipc.conf
