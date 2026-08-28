#!/usr/bin/env bash
set -euo pipefail

DOTFILES_DIR="$(CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
SESSION_BIN="/usr/bin/noctalia-greeter-session"
STATE_DIR="/var/lib/noctalia-greeter"

if [ "$(id -u)" -ne 0 ]; then
    echo "Run as root: sudo bash $DOTFILES_DIR/install.sh" >&2
    exit 1
fi

echo "==> Installing noctalia-greeter (+ greetd)"
pacman -S --needed --noconfirm noctalia-greeter

if [ ! -x "$SESSION_BIN" ]; then
    echo "ERROR: $SESSION_BIN not found after install" >&2
    exit 1
fi

echo "==> Ensuring 'greeter' user exists"
if ! id greeter >/dev/null 2>&1; then
    useradd --system --home-dir "$STATE_DIR" --shell /usr/bin/nologin greeter
fi

echo "==> Installing /etc/greetd/config.toml"
install -Dm644 "$DOTFILES_DIR/greetd-config.toml" /etc/greetd/config.toml

echo "==> Installing $STATE_DIR/greeter.toml"
install -Dm644 "$DOTFILES_DIR/greeter.toml" "$STATE_DIR/greeter.toml"
chown -R greeter:greeter "$STATE_DIR"

echo "==> Installing Noctalia greeter sync authorization"
"$DOTFILES_DIR/install-polkit-rule.sh"

echo "==> Switching display manager: disable sddm, enable greetd"
systemctl disable sddm
systemctl enable greetd

echo
echo "Done. Reboot to see the Noctalia Greeter."
echo "Noctalia greeter appearance sync is authorized for the installing user."
