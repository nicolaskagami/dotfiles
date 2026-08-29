#!/usr/bin/env bash

# Shared implementation for the declarative setup scripts.

SETUP_DIR=$(CDPATH= cd -- "$(dirname "${BASH_SOURCE[1]:-${BASH_SOURCE[0]}}")" && pwd -P)

package_manager() {
    if command -v pacman >/dev/null 2>&1; then
        printf '%s\n' pacman
    elif command -v apt-get >/dev/null 2>&1; then
        printf '%s\n' apt
    elif command -v pkgin >/dev/null 2>&1; then
        printf '%s\n' pkgin
    elif command -v pkg >/dev/null 2>&1; then
        printf '%s\n' ips
    else
        printf '%s\n' unknown
    fi
}

as_root() {
    if [ "$(id -u)" -eq 0 ]; then
        "$@"
    elif command -v sudo >/dev/null 2>&1; then
        sudo "$@"
    elif command -v pfexec >/dev/null 2>&1; then
        pfexec "$@"
    else
        printf 'Administrative access is required to run: %s\n' "$*" >&2
        return 1
    fi
}

install_packages() {
    local installer=$1
    shift

    case "$installer" in
        pacman) as_root pacman -S --needed --noconfirm "$@" ;;
        apt) as_root apt-get install --yes "$@" ;;
        pkgin) as_root pkgin -y install "$@" ;;
        ips) as_root pkg install --accept "$@" ;;
        *)
            printf 'No known package manager can install: %s\n' "$*" >&2
            return 1
            ;;
    esac
}

setup() {
    local program=${1:-}
    local installer
    local package_installer
    local packages
    local selected_packages=

    if [ -z "$program" ]; then
        printf 'setup requires a program name.\n' >&2
        return 1
    fi
    shift

    installer=$(package_manager)
    while [ "$#" -gt 0 ]; do
        case "$1" in
            --pacman|--apt|--pkgin|--ips) package_installer=${1#--} ;;
            *) printf 'Unknown installer parameter: %s\n' "$1" >&2; return 1 ;;
        esac
        if [ "$#" -lt 2 ]; then
            printf 'Missing package list after %s.\n' "$1" >&2
            return 1
        fi
        packages=$2
        if [ "$package_installer" = "$installer" ]; then
            selected_packages=$packages
        fi
        shift 2
    done

    command -v "$program" >/dev/null 2>&1 && return
    if [ -n "$selected_packages" ]; then
        # Package lists are trusted declarations from this repository.
        # shellcheck disable=SC2086
        install_packages "$installer" $selected_packages
        command -v "$program" >/dev/null 2>&1 && return
    fi

    printf '%s is missing and this system has no known package for it.\n' "$program" >&2
    return 1
}

backup_existing() {
    local target=$1
    local backup_root="$HOME/.dotfiles_backup/$(date +%Y%m%d-%H%M%S)-$$"
    local relative_target

    if [ -e "$target" ] || [ -L "$target" ]; then
        relative_target=${target#"$HOME"/}
        mkdir -p "$backup_root/$(dirname "$relative_target")"
        mv "$target" "$backup_root/$relative_target"
        printf 'Backed up: %s\n' "$target"
    fi
}

backup_and_link() {
    local source=$1
    local target=$2

    mkdir -p "$(dirname "$target")"

    if [ -L "$target" ] && [ "$(readlink "$target")" = "$source" ]; then
        printf 'Already linked: %s\n' "$target"
        return
    fi

    backup_existing "$target"
    ln -s "$source" "$target"
    printf 'Linked: %s -> %s\n' "$target" "$source"
}

link() {
    local source="$SETUP_DIR/$1"
    local target=$2

    case "$target" in
        /*) ;;
        *) target="$HOME/$target" ;;
    esac
    backup_and_link "$source" "$target"
}

render_template() {
    local content
    local key
    local replacement
    local value

    content=$(<"$SETUP_DIR/$1")
    shift
    for replacement in "$@"; do
        key=${replacement%%=*}
        value=${replacement#*=}
        content=${content//@$key@/$value}
    done
    printf '%s\n' "$content"
}
