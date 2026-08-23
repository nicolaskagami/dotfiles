#!/usr/bin/env bash

set -euo pipefail

sudo pacman -S --needed \
    sway swaybg swaylock swayidle \
    alacritty rofi \
    cosmic-panel cosmic-applets cosmic-settings-daemon cosmic-settings \
    cosmic-icon-theme cosmic-sound-theme \
    waybar mako \
    pipewire pipewire-pulse wireplumber playerctl brightnessctl \
    grim slurp satty \
    pavucontrol dolphin gnome-calculator firefox \
    networkmanager bluez bluez-utils \
    xdg-desktop-portal xdg-desktop-portal-gtk xdg-desktop-portal-wlr \
    polkit-kde-agent wl-clipboard xorg-xwayland \
    noto-fonts noto-fonts-emoji ttf-meslo-nerd fontconfig \
    jq git neovim bash-completion \
    base-devel cmake rust

sudo systemctl enable NetworkManager
sudo systemctl enable bluetooth
sudo usermod --shell /bin/bash "$USER"

BASE_DIR=$(CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
DOTFILES_DIR=$(CDPATH= cd -- "$BASE_DIR/.." && pwd)

"$BASE_DIR/build.sh"
"$DOTFILES_DIR/cosmic/build.sh"
"$DOTFILES_DIR/cosmic/sway-workspaces-applet/install.sh"
