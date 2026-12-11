#!/usr/bin/env bash
# Brave Browser Nightly (Unofficial ByHannsMadrid) - AppImage Builder
# Copyright (c) 2026 Hanns Madrid (https://dev-hanns.madrid.im)
# Licensed under the ByHannsMadrid Source-Available No-Derivatives License

set -euo pipefail

APP_NAME="Brave-Nightly-ByHannsMadrid"
GITHUB_USER="HannsMadrid"
REPO_NAME="brave-nightly-appimage-builder"
WORK_DIR="$PWD/brave-build"
APPDIR="$WORK_DIR/$APP_NAME.AppDir"

echo "# [1/5] Installing Dependencies & FUSE..."
echo "=== [1/5] Installing Dependencies & FUSE ==="
install_deps() {
    if command -v apt-get &> /dev/null; then
        sudo -n apt-get update 2>/dev/null || sudo apt-get update
        sudo apt-get install -y curl jq unzip libfuse2t64 || sudo apt-get install -y curl jq unzip libfuse2
    elif command -v dnf &> /dev/null; then
        sudo dnf install -y curl jq unzip fuse fuse-libs
    elif command -v pacman &> /dev/null; then
        sudo pacman -Sy --noconfirm curl jq unzip fuse2
    else
        echo "Ensure curl, jq, unzip, and libfuse2 are installed."
    fi
}
install_deps

echo "# [2/5] Configuring AppArmor Sandbox Profile..."
echo "=== [2/5] Configuring AppArmor Profile for Chromium/Brave Sandbox ==="
setup_apparmor() {
    if command -v apparmor_parser &> /dev/null && [ -d /etc/apparmor.d ]; then
        echo "Creating AppArmor profile to allow unprivileged user namespaces for Brave-Nightly-ByHannsMadrid..."
        sudo tee /etc/apparmor.d/brave-nightly-appimage > /dev/null << 'EOF'
abi <abi/4.0>,
include <tunables/global>

profile brave-nightly-appimage /**/Brave-Nightly-ByHannsMadrid*.AppImage flags=(unconfined) {
  userns,
  include if exists <local/brave-nightly-appimage>
}
EOF
        sudo apparmor_parser -r /etc/apparmor.d/brave-nightly-appimage || true
    fi
}
setup_apparmor

echo "# [3/5] Fetching Latest Brave Nightly Release..."
echo "=== [3/5] Fetching Latest Brave Nightly Release ==="
rm -rf "$APPDIR"
mkdir -p "$APPDIR/usr/bin" "$APPDIR/usr/share/icons/hicolor/256x256/apps" "$APPDIR/usr/share/metainfo"
cd "$WORK_DIR"

# Query /releases?per_page=100 for the newest complete Nightly release containing the Linux amd64 zip
RELEASE_JSON=$(curl -fsSL "https://api.github.com/repos/brave/brave-browser/releases?per_page=100" | jq -c 'map(select(.draft == false and ([.assets[]? | (.name | startswith("brave-browser-nightly-")) and (.name | endswith("-linux-amd64.zip"))] | any))) | .[0]')

if [ -z "$RELEASE_JSON" ] || [ "$RELEASE_JSON" == "null" ]; then
    echo "Error: Could not find a Brave Nightly release on GitHub API."
    exit 1
fi

LATEST_TAG=$(echo "$RELEASE_JSON" | jq -r '.tag_name')
VERSION="${LATEST_TAG#v}"
ZIP_URL=$(echo "$RELEASE_JSON" | jq -r '.assets[] | select((.name | startswith("brave-browser-nightly-")) and (.name | endswith("-linux-amd64.zip"))) | .browser_download_url' | head -n 1)

if [ -z "$ZIP_URL" ] || [ "$ZIP_URL" == "null" ]; then
    echo "Error: Could not resolve download URL for Brave Nightly (tag: $LATEST_TAG)."
    exit 1
fi

echo "# [3/5] Downloading Brave Nightly v${VERSION}..."
echo "Downloading Brave Nightly v${VERSION} from ${ZIP_URL}..."
curl -fL --progress-bar "$ZIP_URL" -o brave.zip
unzip -q brave.zip -d "$APPDIR/usr/bin/"
rm brave.zip

# Handle zips that extract into a nested subfolder vs flat into usr/bin
if [ ! -f "$APPDIR/usr/bin/brave-browser-nightly" ]; then
    SUBDIR=$(find "$APPDIR/usr/bin" -mindepth 1 -maxdepth 2 -name "brave-browser-nightly" -exec dirname {} \; | head -n 1)
    if [ -n "$SUBDIR" ] && [ "$SUBDIR" != "$APPDIR/usr/bin" ]; then
        mv "$SUBDIR"/* "$APPDIR/usr/bin/"
        rmdir "$SUBDIR" 2>/dev/null || true
    fi
fi

echo "# [4/5] Configuring Persistence (.config) & Metadata..."
echo "=== [4/5] Configuring Persistence (.config), Metadata & First-Run Helper ==="
LOGO_FILE=$(find "$APPDIR/usr/bin" -maxdepth 2 -name "product_logo_256*.png" | head -n 1)
if [ -z "$LOGO_FILE" ]; then
    LOGO_FILE=$(find "$APPDIR/usr/bin" -maxdepth 2 -name "product_logo_*.png" | sort -r | head -n 1)
fi
if [ -n "$LOGO_FILE" ]; then
    cp "$LOGO_FILE" "$APPDIR/brave-browser.png"
    cp "$LOGO_FILE" "$APPDIR/usr/share/icons/hicolor/256x256/apps/brave-browser.png"
else
    echo "Warning: No product_logo PNG found inside archive; creating placeholder icon."
    printf '\x89PNG\r\n\x1a\n\x00\x00\x00\rIHDR\x00\x00\x00\x01\x00\x00\x00\x01\x08\x06\x00\x00\x00\x1f\x15\xc4\x89\x00\x00\x00\nIDATx\x9cc\x00\x01\x00\x00\x05\x00\x01\r\n-\xb4\x00\x00\x00\x00IEND\xaeB`\x82' > "$APPDIR/brave-browser.png"
    cp "$APPDIR/brave-browser.png" "$APPDIR/usr/share/icons/hicolor/256x256/apps/brave-browser.png"
fi

cat > "$APPDIR/brave-browser.desktop" << EOF
[Desktop Entry]
Version=1.0
Name=Brave Browser Nightly (Unofficial ByHannsMadrid)
GenericName=Web Browser
Comment=Unofficial Nightly AppImage maintained by Hanns Madrid (https://dev-hanns.madrid.im)
Exec=brave-browser-nightly %U
StartupNotify=true
Terminal=false
Icon=brave-browser
Type=Application
Categories=Network;WebBrowser;
MimeType=text/html;text/xml;application/xhtml+xml;x-scheme-handler/http;x-scheme-handler/https;
X-AppImage-Author=Hanns Madrid (ByHannsMadrid)
X-AppImage-Homepage=https://dev-hanns.madrid.im
X-AppImage-Contact=dev-hanns@madrid.im
X-AppImage-Channel=Nightly
EOF

cat > "$APPDIR/usr/share/metainfo/brave-nightly-appimage-builder.appdata.xml" << EOF
<?xml version="1.0" encoding="UTF-8"?>
<component type="desktop-application">
  <id>brave-nightly-appimage-builder</id>
  <metadata_license>CC0-1.0</metadata_license>
  <project_license>LicenseRef-ByHannsMadrid-NoDerivatives</project_license>
  <name>Brave Browser Nightly (Unofficial ByHannsMadrid)</name>
  <summary>Unofficial Brave Nightly AppImage packaged by Hanns Madrid</summary>
  <description>
    <p>Portable AppImage distribution of Brave Browser (Nightly channel) maintained by Hanns Madrid (ByHannsMadrid).</p>
    <p>Homepage: https://dev-hanns.madrid.im | Contact: dev-hanns@madrid.im</p>
  </description>
  <url type="homepage">https://dev-hanns.madrid.im</url>
  <url type="bugtracker">https://github.com/HannsMadrid/brave-nightly-appimage-builder</url>
  <developer_name>Hanns Madrid (ByHannsMadrid)</developer_name>
</component>
EOF

cat > "$APPDIR/AppRun" << 'EOF'
#!/usr/bin/env bash
HERE="$(dirname "$(readlink -f "${0}")")"

if [[ "${1:-}" == "--about-builder" ]]; then
    echo "Brave Browser Nightly (Unofficial ByHannsMadrid)"
    echo "Maintained by: Hanns Madrid (ByHannsMadrid)"
    echo "Homepage: https://dev-hanns.madrid.im"
    echo "Repository: https://github.com/HannsMadrid/brave-nightly-appimage-builder"
    echo "Contact: dev-hanns@madrid.im"
    echo "Script License: ByHannsMadrid Source-Available No-Derivatives License"
    exit 0
fi

# First-Run AppArmor Helper for Ubuntu 24.04+ / Debian userns restrictions
setup_apparmor_runtime() {
    if [ -f /proc/sys/kernel/apparmor_restrict_unprivileged_userns ]; then
        RESTRICTED=$(cat /proc/sys/kernel/apparmor_restrict_unprivileged_userns 2>/dev/null || echo 0)
        if [ "$RESTRICTED" == "1" ] && [ ! -f "/etc/apparmor.d/brave-nightly-appimage" ]; then
            PROFILE_CONTENT="abi <abi/4.0>,
include <tunables/global>

profile brave-nightly-appimage /**/Brave-Nightly-ByHannsMadrid*.AppImage flags=(unconfined) {
  userns,
  include if exists <local/brave-nightly-appimage>
}"
            if command -v zenity &> /dev/null && command -v pkexec &> /dev/null && [ -n "${DISPLAY:-}${WAYLAND_DISPLAY:-}" ]; then
                if zenity --question --title="AppArmor Sandbox Setup" --width=420 \
                    --text="Ubuntu/Debian restricts unprivileged user namespaces needed by Brave's sandbox.\n\nWould you like to configure the AppArmor profile for Brave-Nightly-ByHannsMadrid now?"; then
                    printf "%s\n" "$PROFILE_CONTENT" | pkexec tee /etc/apparmor.d/brave-nightly-appimage > /dev/null
                    pkexec apparmor_parser -r /etc/apparmor.d/brave-nightly-appimage || true
                fi
            elif [ -t 0 ]; then
                echo "AppArmor restricts user namespaces on this system. Configure profile with sudo? [y/N]"
                read -r ans
                if [[ "$ans" =~ ^[Yy]$ ]]; then
                    printf "%s\n" "$PROFILE_CONTENT" | sudo tee /etc/apparmor.d/brave-nightly-appimage > /dev/null
                    sudo apparmor_parser -r /etc/apparmor.d/brave-nightly-appimage || true
                fi
            fi
        fi
    fi
}
setup_apparmor_runtime

if [ -n "${APPIMAGE:-}" ]; then
    PORTABLE_CONFIG="$(dirname "$APPIMAGE")/$(basename "$APPIMAGE").config"
else
    PORTABLE_CONFIG="$HERE/brave.config"
fi
mkdir -p "$PORTABLE_CONFIG"

if [[ "${1:-}" == "--update-appimage" ]]; then
    if command -v appimageupdatetool &> /dev/null; then
        appimageupdatetool "$APPIMAGE"
        exit 0
    else
        echo "appimageupdatetool not found. Use Gear Lever or re-run build-brave-nightly-appimage.sh."
        exit 1
    fi
fi

exec "$HERE/usr/bin/brave-browser-nightly" --user-data-dir="$PORTABLE_CONFIG" "$@"
EOF
chmod +x "$APPDIR/AppRun"

echo "# [5/5] Packaging AppImage..."
echo "=== [5/5] Packaging AppImage ==="
curl -fsSL "https://github.com/AppImage/appimagetool/releases/download/continuous/appimagetool-x86_64.AppImage" -o appimagetool
chmod +x appimagetool

UPDATE_INFO="gh-releases-zsync|${GITHUB_USER}|${REPO_NAME}|latest|${APP_NAME}-*-x86_64.AppImage.zsync"
ARCH=x86_64 ./appimagetool --appimage-extract-and-run -u "$UPDATE_INFO" "$APPDIR" "$PWD/${APP_NAME}-${VERSION}-x86_64.AppImage"

echo "Build complete: $WORK_DIR/${APP_NAME}-${VERSION}-x86_64.AppImage"
