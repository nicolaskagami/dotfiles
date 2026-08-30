#!/usr/bin/env bash
set -euo pipefail

test_dir=$(CDPATH= cd -- "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)
nvim_bin="${NVIM:-nvim}"
rust_file="${1:-}"

if [[ -z "$rust_file" ]]; then
    echo "usage: $0 PATH/TO/FILE.rs" >&2
    exit 2
fi

NVIM_RUST_TEST_FILE="$rust_file" \
    "$nvim_bin" --headless -u "$test_dir/config/init.lua" -l "$test_dir/test-rust.lua"
