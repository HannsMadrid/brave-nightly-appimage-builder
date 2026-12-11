#!/usr/bin/env bash
# Graphical Installer for Brave Browser Nightly (Unofficial ByHannsMadrid)
# Copyright (c) 2026 Hanns Madrid (https://dev-hanns.madrid.im)
# Licensed under the ByHannsMadrid Source-Available No-Derivatives License

set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

if ! command -v zenity &> /dev/null; then
    echo "zenity not found; running terminal builder..."
    chmod +x ./build-brave-nightly-appimage.sh
    exec ./build-brave-nightly-appimage.sh
fi

zenity --question --title="Brave Browser Nightly (Unofficial ByHannsMadrid)" --width=440 \
    --text="Build and configure <b>Brave Browser Nightly (Unofficial ByHannsMadrid)</b>?\n\n• Maintained by: Hanns Madrid (ByHannsMadrid)\n• Homepage: https://dev-hanns.madrid.im\n• License: ByHannsMadrid No-Derivatives License"

chmod +x ./build-brave-nightly-appimage.sh ./setup-autoupdate.sh

PASS=$(zenity --password --title="Administrator Password Required" --width=380) || exit 1
if ! printf '%s\n' "$PASS" | sudo -S -v 2>/dev/null; then
    zenity --error --title="Authentication Failed" --width=340 --text="Incorrect password. Build cancelled."
    exit 1
fi
unset PASS

( while true; do sudo -n true; sleep 50; done ) 2>/dev/null &
SUDO_KEEPALIVE_PID=$!
trap 'kill "$SUDO_KEEPALIVE_PID" 2>/dev/null || true' EXIT

BUILD_LOG=$(mktemp)
set +e
./build-brave-nightly-appimage.sh >"$BUILD_LOG" 2>&1 &
BUILD_PID=$!

(
    LAST_LINE=""
    while kill -0 "$BUILD_PID" 2>/dev/null; do
        NEW_LINE=$(grep -E '^# ' "$BUILD_LOG" | tail -n 1 || true)
        if [ -n "$NEW_LINE" ] && [ "$NEW_LINE" != "$LAST_LINE" ]; then
            echo "$NEW_LINE"
            LAST_LINE="$NEW_LINE"
        fi
        sleep 0.5
    done
) | zenity --progress --title="Building Brave-Nightly-ByHannsMadrid" --text="Starting build..." --pulsate --auto-close --no-cancel --width=440

wait "$BUILD_PID"
BUILD_EXIT=$?
set -e

if [ "$BUILD_EXIT" -ne 0 ]; then
    zenity --text-info --title="Build Failed — Log Output" --width=640 --height=420 --filename="$BUILD_LOG"
    rm -f "$BUILD_LOG"
    exit 1
fi
rm -f "$BUILD_LOG"

if zenity --question --title="Enable Auto-Updates?" --width=400 \
    --text="Enable automatic daily background updates via systemd?"; then
    ./setup-autoupdate.sh
fi

zenity --info --title="Build Complete" --width=420 \
    --text="Brave-Nightly-ByHannsMadrid is ready in:\n<b>$SCRIPT_DIR/brave-build/</b>"
