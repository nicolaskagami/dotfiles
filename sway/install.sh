#!/usr/bin/env bash

set -euo pipefail

sudo pacman -S --needed sway swaybg waybar fuzzel swaylock swayidle mako \
    xdg-desktop-portal-wlr polkit-kde-agent

"$(dirname -- "${BASH_SOURCE[0]}")/build.sh"

