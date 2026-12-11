#!/usr/bin/env bash
# Graphical Installer for Brave Nightly AppImage (ByHannsMadrid)
# Copyright (c) 2026 Hanns Madrid (HannsMadrid) - https://dev-hanns.madrid.im
# Licensed under the MIT License

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

install_gui_tool() {
    if ! command -v zenity &> /dev/null; then
        if command -v apt-get &> /dev/null; then
            sudo apt-get update && sudo apt-get install -y zenity
        elif command -v dnf &> /dev/null; then
            sudo dnf install -y zenity
        elif command -v pacman &> /dev/null; then
            sudo pacman -Sy --noconfirm zenity
        else
            echo "Zenity not found. Falling back to terminal installer..."
            chmod +x ./build-brave-nightly-appimage.sh
            exec ./build-brave-nightly-appimage.sh
        fi
    fi
}
install_gui_tool

if ! zenity --question \
    --title="Brave Nightly AppImage Builder (ByHannsMadrid)" \
    --width=460 \
    --text="<b>Brave Browser Nightly (ByHannsMadrid)</b>\nMaintained by Hanns Madrid (https://dev-hanns.madrid.im)\n\nThis wizard will:\n• Install FUSE &amp; required dependencies\n• Configure AppArmor sandbox permissions\n• Download &amp; package the latest Brave Nightly AppImage\n• Set up portable bookmark/profile persistence\n\nDo you want to proceed?"; then
    exit 0
fi

ENABLE_AUTOUPDATE=false
if zenity --question \
    --title="Automatic Updates (ByHannsMadrid)" \
    --width=420 \
    --text="Would you also like to enable <b>automatic daily background updates</b> via systemd?"; then
    ENABLE_AUTOUPDATE=true
fi

if ! sudo -n true 2>/dev/null; then
    PASS=$(zenity --password --title="Administrator Authentication Required") || exit 1
    echo "$PASS" | sudo -S true || {
        zenity --error --title="Authentication Failed" --text="Incorrect sudo password. Installation cancelled."
        exit 1
    }
fi

chmod +x ./build-brave-nightly-appimage.sh ./update.sh ./setup-autoupdate.sh

(
    echo "10"
    echo "# Initializing build environment..."
    ./build-brave-nightly-appimage.sh | while IFS= read -r line; do
        echo "# $line"
        case "$line" in
            *"[1/5]"*) echo "20" ;;
            *"[2/5]"*) echo "35" ;;
            *"[3/5]"*) echo "55" ;;
            *"[4/5]"*) echo "80" ;;
            *"[5/5]"*) echo "92" ;;
        esac
    done

    if [ "$ENABLE_AUTOUPDATE" = true ]; then
        echo "96"
        echo "# Enabling daily systemd background updates..."
        ./setup-autoupdate.sh >/dev/null 2>&1
    fi

    echo "100"
    echo "# Installation Complete!"
) | zenity --progress \
    --title="Building Brave Nightly (ByHannsMadrid)" \
    --width=480 \
    --text="Starting build..." \
    --percentage=0 \
    --auto-close

BUILT_APP=$(find "$SCRIPT_DIR/brave-nightly-build" -maxdepth 1 -name "Brave-Nightly-ByHannsMadrid-*-x86_64.AppImage" | head -n 1)

if [ -n "$BUILT_APP" ] && [ -f "$BUILT_APP" ]; then
    if zenity --question \
        --title="Success! (ByHannsMadrid)" \
        --width=460 \
        --text="<b>Brave Nightly (ByHannsMadrid) is ready!</b>\n\nSaved to:\n<tt>$BUILT_APP</tt>\n\nWould you like to launch it now?"; then
        nohup "$BUILT_APP" >/dev/null 2>&1 &
    fi
else
    zenity --error --title="Build Error" --text="Something went wrong during packaging. Run ./build-brave-nightly-appimage.sh in a terminal to inspect the output."
    exit 1
fi
