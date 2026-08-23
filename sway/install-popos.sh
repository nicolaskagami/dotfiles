#!/usr/bin/env bash

set -euo pipefail

BASE_DIR=$(CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
DOTFILES_DIR=$(CDPATH= cd -- "$BASE_DIR/.." && pwd)

if ! command -v apt-get >/dev/null 2>&1; then
    printf 'This installer targets Pop!_OS and other Ubuntu-based systems.\n' >&2
    exit 1
fi

sudo apt-get update
sudo apt-get install --yes \
    sway swaybg swaylock swayidle \
    alacritty rofi waybar mako-notifier \
    cosmic-panel cosmic-applets cosmic-settings-daemon cosmic-settings \
    wireplumber pipewire-pulse playerctl brightnessctl \
    grim slurp wl-clipboard \
    pavucontrol dolphin gnome-calculator firefox \
    network-manager bluez bluez-tools \
    xdg-desktop-portal xdg-desktop-portal-gtk xdg-desktop-portal-wlr \
    policykit-1-gnome xwayland \
    fonts-noto fonts-noto-color-emoji fontconfig \
    jq git neovim bash-completion \
    build-essential cmake pkg-config \
    rustup libexpat1-dev libfontconfig-dev libfreetype-dev libxkbcommon-dev libssl-dev \
    libgtk-4-dev libadwaita-1-dev libgdk-pixbuf-2.0-dev libepoxy-dev

sudo systemctl enable NetworkManager
sudo systemctl enable bluetooth
sudo usermod --shell /bin/bash "$USER"

export PATH="$HOME/.cargo/bin:$PATH"
rustup toolchain install stable --profile minimal
rustup default stable

if ! command -v satty >/dev/null 2>&1; then
    cargo install satty --locked
fi

mkdir -p "$HOME/.local/bin"
if [ -x "$HOME/.cargo/bin/satty" ]; then
    ln -sfn -- "$HOME/.cargo/bin/satty" "$HOME/.local/bin/satty"
fi

"$BASE_DIR/build.sh"
"$DOTFILES_DIR/cosmic/build.sh"
"$DOTFILES_DIR/cosmic/sway-workspaces-applet/install.sh"

printf '\nSway and COSMIC components are installed. Run ../bootstrap.sh for the remaining shared dotfiles.\n'
