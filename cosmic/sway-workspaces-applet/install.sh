#!/usr/bin/env bash

set -euo pipefail

SOURCE_DIR=$(CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
TARGET_BIN="$HOME/.local/bin/cosmic-applet-sway-workspaces"
TARGET_DESKTOP="$HOME/.local/share/applications/com.nicolas.SwayWorkspaces.desktop"

cargo build --release --manifest-path "$SOURCE_DIR/Cargo.toml"

mkdir -p "$(dirname -- "$TARGET_BIN")" "$(dirname -- "$TARGET_DESKTOP")"
ln -sfn -- "$SOURCE_DIR/target/release/cosmic-applet-sway-workspaces" "$TARGET_BIN"
if [ -L "$TARGET_DESKTOP" ]; then
    unlink -- "$TARGET_DESKTOP"
fi
sed "s|@APPLET_BINARY@|$TARGET_BIN|g" \
    "$SOURCE_DIR/com.nicolas.SwayWorkspaces.desktop" >"$TARGET_DESKTOP"
printf 'Installed COSMIC Sway workspace applet. Restart cosmic-panel to load it.\n'
