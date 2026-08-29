#!/usr/bin/env bash
set -euo pipefail

. "$(CDPATH= cd -- "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)/.setup-lib.sh"

desktop_user=$(id -un)
if [ "$(id -u)" -eq 0 ]; then
    desktop_user=${SUDO_USER:-}
    if [ -z "$desktop_user" ] && [ -n "${PKEXEC_UID:-}" ]; then
        desktop_user=$(id -nu "$PKEXEC_UID")
    fi
    if [ -z "$desktop_user" ]; then
        desktop_user=$(stat -c %U "$SETUP_DIR")
    fi
fi

case "$desktop_user" in
    ''|root|*[!a-zA-Z0-9._-]*)
        printf 'Could not safely determine the desktop user. Run this script as that user or with sudo.\n' >&2
        exit 1
        ;;
esac
id "$desktop_user" >/dev/null 2>&1 || { printf 'No such user: %s\n' "$desktop_user" >&2; exit 1; }

desktop_home=$(getent passwd "$desktop_user" | cut -d: -f6)
HOME=$desktop_home
export HOME

if ! command -v systemctl >/dev/null 2>&1; then
    printf 'Noctalia Greeter requires a systemd-based system.\n' >&2
    exit 1
fi

setup noctalia-greeter-session \
    --pacman "noctalia-greeter" \
    --apt "noctalia-greeter"

session_command=$(command -v noctalia-greeter-session)
state_dir=/var/lib/noctalia-greeter

if ! id greeter >/dev/null 2>&1; then
    nologin_shell=$(command -v nologin)
    as_root useradd --system --home-dir "$state_dir" --shell "$nologin_shell" greeter
fi

for system_setup in \
    /usr/share/noctalia-greeter/setup_greeter_system.sh \
    /usr/local/share/noctalia-greeter/setup_greeter_system.sh
do
    if [ -x "$system_setup" ]; then
        as_root "$system_setup"
        break
    fi
done

greetd_config=$(mktemp)
polkit_rule=$(mktemp)
trap 'rm -f "$greetd_config" "$polkit_rule"' EXIT

render_template greetd-config.toml.in \
    "SESSION_COMMAND=$session_command" >"$greetd_config"
render_template noctalia-greeter-sync.rules.in \
    "NOCTALIA_SYNC_USER=$desktop_user" >"$polkit_rule"

as_root install -Dm644 "$greetd_config" /etc/greetd/config.toml
as_root chown -R greeter:greeter "$state_dir"
as_root install -Dm644 "$polkit_rule" /etc/polkit-1/rules.d/49-noctalia-greeter-sync.rules

other_managers=
for manager in gdm gdm3 lightdm sddm; do
    if systemctl is-enabled "$manager.service" >/dev/null 2>&1; then
        other_managers="$other_managers $manager"
    fi
done

if [ -n "$other_managers" ]; then
    printf 'Enabled display manager(s):%s\n' "$other_managers"
    read -r -p 'Disable them and enable greetd? [y/N]: ' answer
    case "$answer" in
        y|Y|yes|YES)
            for manager in $other_managers; do
                as_root systemctl disable "$manager.service"
            done
            ;;
        *) printf 'Greeter files installed; display-manager switch skipped.\n'; exit 1 ;;
    esac
fi

as_root systemctl enable greetd.service
printf 'Configured Noctalia Greeter and passwordless appearance sync for %s.\n' "$desktop_user"
