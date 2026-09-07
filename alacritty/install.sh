#!/usr/bin/env bash
set -euo pipefail

script_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
source_file="$script_dir/alacritty.desktop"
applications_dir="${XDG_DATA_HOME:-"$HOME/.local/share"}/applications"
destination="$applications_dir/alacritty.desktop"

mkdir -p "$applications_dir"
install -m 0644 "$source_file" "$destination"

if command -v update-desktop-database >/dev/null 2>&1; then
    update-desktop-database "$applications_dir" >/dev/null 2>&1 || true
fi

echo "Installed Alacritty desktop entry at $destination"
