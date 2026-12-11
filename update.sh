#!/usr/bin/env bash
# Brave Nightly AppImage Local Updater (ByHannsMadrid)
# Copyright (c) 2026 Hanns Madrid (HannsMadrid) - https://dev-hanns.madrid.im
# Licensed under the MIT License

set -euo pipefail

APP_NAME="Brave-Nightly-ByHannsMadrid"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BUILD_DIR="$SCRIPT_DIR/brave-nightly-build"

echo "Checking for latest Brave Nightly release..."
LATEST_TAG=$(curl -fsSL "https://api.github.com/repos/brave/brave-browser/releases?per_page=100" | jq -r '[.[] | select(.prerelease == true and (.name | test("Nightly"; "i")) and ([.assets[]?.name | select(test("linux-amd64\\.zip$"))] | length > 0))][0] | .tag_name // empty')
LATEST_VER="${LATEST_TAG#v}"

if [ -z "$LATEST_VER" ] || [ "$LATEST_VER" == "null" ]; then
    echo "Error: Could not fetch latest Brave Nightly version from GitHub."
    exit 1
fi

EXISTING_APPIMAGE=$(find "$BUILD_DIR" -maxdepth 1 -name "${APP_NAME}-*-x86_64.AppImage" 2>/dev/null | head -n 1 || true)

if [ -n "$EXISTING_APPIMAGE" ]; then
    CURRENT_VER=$(basename "$EXISTING_APPIMAGE" | sed -E "s/${APP_NAME}-(.*)-x86_64\.AppImage/\1/")
    if [ "$CURRENT_VER" == "$LATEST_VER" ]; then
        echo "Brave Nightly (ByHannsMadrid) is already up to date (v${CURRENT_VER})."
        exit 0
    fi
    echo "Update found: v${CURRENT_VER} -> v${LATEST_VER}"
else
    echo "No existing build found. Building v${LATEST_VER}..."
fi

cd "$SCRIPT_DIR"
./build-brave-nightly-appimage.sh

NEW_APPIMAGE="$BUILD_DIR/${APP_NAME}-${LATEST_VER}-x86_64.AppImage"

if [ -n "$EXISTING_APPIMAGE" ] && [ "$EXISTING_APPIMAGE" != "$NEW_APPIMAGE" ]; then
    OLD_CONFIG="${EXISTING_APPIMAGE}.config"
    NEW_CONFIG="${NEW_APPIMAGE}.config"
    
    if [ -d "$OLD_CONFIG" ]; then
        echo "Migrating bookmarks and profile data to new version..."
        mv "$OLD_CONFIG" "$NEW_CONFIG"
    fi
    
    echo "Removing old AppImage ($EXISTING_APPIMAGE)..."
    rm -f "$EXISTING_APPIMAGE"
fi

echo "Update complete! Ready to launch: $NEW_APPIMAGE"
