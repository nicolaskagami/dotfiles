#!/usr/bin/env bash
set -euo pipefail

. "$(CDPATH= cd -- "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)/.setup-lib.sh"

case "$(package_manager)" in
    pacman)
        install_packages pacman \
            sway swaybg swayidle pipewire pipewire-pulse wireplumber \
            brightnessctl grim slurp wl-clipboard imagemagick \
            networkmanager bluez bluez-utils upower power-profiles-daemon xorg-xwayland \
            jq xdg-utils dbus noto-fonts noto-fonts-emoji \
            xdg-desktop-portal xdg-desktop-portal-gtk xdg-desktop-portal-wlr
        ;;
    apt)
        install_packages apt \
            sway swaybg swayidle pipewire pipewire-pulse wireplumber \
            brightnessctl grim slurp wl-clipboard imagemagick \
            network-manager bluez upower power-profiles-daemon xwayland \
            jq xdg-utils dbus-user-session \
            fonts-noto-core fonts-noto-color-emoji \
            xdg-desktop-portal xdg-desktop-portal-gtk xdg-desktop-portal-wlr
        ;;
    *)
        if ! command -v sway >/dev/null 2>&1; then
            printf 'Sway is missing and this system has no known desktop package set.\n' >&2
            exit 1
        fi
        ;;
esac

if command -v systemctl >/dev/null 2>&1; then
    as_root systemctl enable --now NetworkManager
    as_root systemctl enable --now bluetooth
fi

link config .config/sway/config
link move-pane .config/sway/move-pane
link cycle-pane .config/sway/cycle-pane
link pick-color .config/sway/pick-color
link xdg-desktop-portal.conf .config/xdg-desktop-portal/sway-portals.conf

"$SETUP_DIR/noctalia-ipc/setup.sh"
