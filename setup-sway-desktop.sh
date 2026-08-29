#!/usr/bin/env bash
set -euo pipefail

DOTFILES_DIR=$(CDPATH= cd -- "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)
. "$DOTFILES_DIR/.setup-lib.sh"
manager=$(package_manager)

if [ "$#" -ne 0 ]; then
    printf 'This setup takes no arguments.\n' >&2
    exit 1
fi

if [ "$(id -u)" -eq 0 ]; then
    printf 'Run this setup as your desktop user, not as root. It will request sudo when needed.\n' >&2
    exit 1
fi

if [ "$manager" = apt ]; then
    as_root apt-get update
fi

setups=(
    bash
    git
    nvim
    nerd-fonts
    alacritty
    sway
    noctalia
)

for folder in "${setups[@]}"; do
    printf '\n==> %s\n' "$folder"
    "$DOTFILES_DIR/$folder/setup.sh"
done

if [ "$manager" = pacman ] || { [ "$manager" = apt ] && grep -q '^ID=debian' /etc/os-release; }; then
    printf '\n==> noctalia-greeter\n'
    "$DOTFILES_DIR/noctalia-greeter/setup.sh"
else
    printf '\nNoctalia Greeter is not packaged for Ubuntu; the existing login method was left unchanged.\n'
fi

printf '\nDesktop setup complete. Reboot when convenient.\n'
