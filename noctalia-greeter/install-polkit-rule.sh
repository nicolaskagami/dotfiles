#!/usr/bin/env bash
set -euo pipefail

DOTFILES_DIR="$(CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
RULE_TEMPLATE="$DOTFILES_DIR/noctalia-greeter-sync.rules.in"
RULE_PATH="/etc/polkit-1/rules.d/49-noctalia-greeter-sync.rules"

if [ "$(id -u)" -ne 0 ]; then
    echo "Run as root: sudo $DOTFILES_DIR/install-polkit-rule.sh" >&2
    exit 1
fi

SYNC_USER="${SUDO_USER:-}"
if [ -z "$SYNC_USER" ] && [[ "${PKEXEC_UID:-}" =~ ^[0-9]+$ ]]; then
    SYNC_USER="$(id -nu "$PKEXEC_UID")"
fi
SYNC_USER="${SYNC_USER:-${NOCTALIA_SYNC_USER:-}}"
case "$SYNC_USER" in
    ""|*[!a-zA-Z0-9._-]*)
        echo "ERROR: Could not determine a safe desktop username." >&2
        echo "Run this script with sudo/pkexec, or set NOCTALIA_SYNC_USER for automation." >&2
        exit 1
        ;;
esac

if ! id "$SYNC_USER" >/dev/null 2>&1; then
    echo "ERROR: No such desktop user: $SYNC_USER" >&2
    exit 1
fi

RULE_TMP="$(mktemp)"
trap 'rm -f "$RULE_TMP"' EXIT
sed "s/@NOCTALIA_SYNC_USER@/$SYNC_USER/g" "$RULE_TEMPLATE" > "$RULE_TMP"
install -Dm644 "$RULE_TMP" "$RULE_PATH"

echo "Installed $RULE_PATH for $SYNC_USER"
