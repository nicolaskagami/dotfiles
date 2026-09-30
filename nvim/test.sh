#!/usr/bin/env bash
set -euo pipefail

test_dir=$(CDPATH= cd -- "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)
nvim_bin="${NVIM:-nvim}"
"$nvim_bin" --headless -u NONE -l "$test_dir/test-rust-library.lua"
"$nvim_bin" --headless -u "$test_dir/config/init.lua" -l "$test_dir/test.lua"
