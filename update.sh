#!/usr/bin/env bash
# Brave Browser Nightly (Unofficial ByHannsMadrid) - Local Updater & Persistence Migrator
# Copyright (c) 2026 Hanns Madrid (https://dev-hanns.madrid.im)
# Licensed under the ByHannsMadrid Source-Available No-Derivatives License

set -euo pipefail

APP_NAME="Brave-Nightly-ByHannsMadrid"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BUILD_DIR="$SCRIPT_DIR/brave-build"

# Query /releases?per_page=100 for the newest complete Nightly release containing the Linux amd64 zip
RELEASE_JSON=$(curl -fsSL "https://api.github.com/repos/brave/brave-browser/releases?per_page=100" | jq -c 'map(select(.draft == false and ([.assets[]? | (.name | startswith("brave-browser-nightly-")) and (.name | endswith("-linux-amd64.zip"))] | any))) | .[0]')
LATEST_TAG=$(echo "$RELEASE_JSON" | jq -r '.tag_name')
LATEST_VER="${LATEST_TAG#v}"

EXISTING_APPIMAGE=$(find "$BUILD_DIR" -maxdepth 1 -name "${APP_NAME}-*-x86_64.AppImage" 2>/dev/null | head -n 1 || true)

if [ -n "$EXISTING_APPIMAGE" ]; then
    CURRENT_VER=$(basename "$EXISTING_APPIMAGE" | sed -E "s/${APP_NAME}-(.*)-x86_64\.AppImage/\1/")
    if [ "$CURRENT_VER" == "$LATEST_VER" ]; then
        echo "Brave Nightly is already up to date (v${CURRENT_VER})."
        exit 0
    fi
    echo "Update found: v${CURRENT_VER} -> v${LATEST_VER}"
fi

cd "$SCRIPT_DIR"
./build-brave-nightly-appimage.sh

NEW_APPIMAGE="$BUILD_DIR/${APP_NAME}-${LATEST_VER}-x86_64.AppImage"

if [ -n "$EXISTING_APPIMAGE" ] && [ "$EXISTING_APPIMAGE" != "$NEW_APPIMAGE" ]; then
    OLD_CONFIG="${EXISTING_APPIMAGE}.config"
    NEW_CONFIG="${NEW_APPIMAGE}.config"
    if [ -d "$OLD_CONFIG" ]; then
        mv "$OLD_CONFIG" "$NEW_CONFIG"
    fi
    rm -f "$EXISTING_APPIMAGE" "${EXISTING_APPIMAGE}.zsync"
fi

echo "Update complete: $NEW_APPIMAGE"
