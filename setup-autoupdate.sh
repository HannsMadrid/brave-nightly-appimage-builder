#!/usr/bin/env bash
# Daily systemd user timer setup for Brave Browser Nightly (Unofficial ByHannsMadrid)
# Copyright (c) 2026 Hanns Madrid (https://dev-hanns.madrid.im)
# Licensed under the ByHannsMadrid Source-Available No-Derivatives License

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SYSTEMD_USER_DIR="$HOME/.config/systemd/user"
mkdir -p "$SYSTEMD_USER_DIR"

chmod +x "$SCRIPT_DIR/update.sh"

cat > "$SYSTEMD_USER_DIR/brave-nightly-appimage-update.service" << EOF
[Unit]
Description=Update Brave Browser Nightly (Unofficial ByHannsMadrid)
After=network-online.target
Wants=network-online.target

[Service]
Type=oneshot
ExecStart=$SCRIPT_DIR/update.sh
EOF

cat > "$SYSTEMD_USER_DIR/brave-nightly-appimage-update.timer" << EOF
[Unit]
Description=Daily update check for Brave Browser Nightly (Unofficial ByHannsMadrid)

[Timer]
OnCalendar=daily
Persistent=true
RandomizedDelaySec=1h

[Install]
WantedBy=timers.target
EOF

systemctl --user daemon-reload
systemctl --user enable --now brave-nightly-appimage-update.timer
echo "Daily background updates enabled for Brave Browser Nightly (Unofficial ByHannsMadrid)."
