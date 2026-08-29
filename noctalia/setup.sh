#!/usr/bin/env bash
set -euo pipefail

. "$(CDPATH= cd -- "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)/.setup-lib.sh"

install_noctalia_apt_repo() {
    local source_name=$1
    local temporary

    install_packages apt wget ca-certificates
    temporary=$(mktemp)
    wget -qO "$temporary" https://pkg.noctalia.dev/deb/nickh-archive-keyring.deb
    as_root dpkg -i "$temporary"
    as_root wget -qO "/etc/apt/sources.list.d/noctalia-$source_name.sources" \
        "https://pkg.noctalia.dev/deb/noctalia-$source_name.sources"
    as_root apt-get update
    rm -f "$temporary"
}

if ! command -v noctalia >/dev/null 2>&1; then
    case "$(package_manager)" in
        pacman)
            install_packages pacman noctalia adw-gtk-theme qt6ct
            ;;
        apt)
            # shellcheck disable=SC1091
            . /etc/os-release
            source_name=
            if [ "${ID:-}" = debian ] && [ "${VERSION_CODENAME:-}" = trixie ]; then
                source_name=trixie
            elif [ "${ID:-}" = debian ] && grep -q '/sid' /etc/debian_version; then
                source_name=unstable
            elif [ "${ID:-}" = ubuntu ] && [ "${VERSION_CODENAME:-}" = resolute ]; then
                source_name=resolute
            fi
            if [ -z "$source_name" ]; then
                printf 'Noctalia v5 has no compatible package repository for %s %s.\n' \
                    "${NAME:-this system}" "${VERSION_ID:-}" >&2
                exit 1
            fi
            install_noctalia_apt_repo "$source_name"
            install_packages apt noctalia qt6ct bibata-cursor-theme
            ;;
        *)
            printf 'Noctalia is missing and this system has no known package for it.\n' >&2
            exit 1
            ;;
    esac
fi

link config.toml .config/noctalia/config.toml
link sway-windows .local/share/noctalia/plugins/sway-windows
link noctalia-settings.desktop .local/share/applications/noctalia-settings.desktop

noctalia config validate "$HOME/.config/noctalia"
