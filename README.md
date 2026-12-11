# Brave Nightly AppImage Builder (ByHannsMadrid)
**Maintained by [Hanns Madrid](https://dev-hanns.madrid.im)** | [GitHub Profile](https://github.com/HannsMadrid) | Contact: `dev-hanns@madrid.im`

A self-contained build script and graphical installer that packages the official Linux **Nightly** release of Brave Browser into a portable, persistent AppImage with automatic AppArmor and FUSE configuration.

## Quick One-Line Install (Terminal)
Build and package the latest **Brave Nightly (ByHannsMadrid)** AppImage directly in your current folder:
```bash
bash <(curl -s https://raw.githubusercontent.com/HannsMadrid/brave-nightly-appimage-builder/main/build-brave-nightly-appimage.sh)
```

## Graphical Installer (GUI with Pop-up Progress Bars)
Prefer visual dialogs over terminal text? Run the GUI installer:
```bash
git clone https://github.com/HannsMadrid/brave-nightly-appimage-builder.git
cd brave-nightly-appimage-builder
chmod +x gui-installer.sh && ./gui-installer.sh
```

## Features
* **Portable Persistence:** Automatically creates a `.config` directory alongside the AppImage to preserve bookmarks, history, and extensions across updates.
* **System Setup:** Installs required `libfuse2` dependencies and configures AppArmor profiles for Chromium sandboxing.
* **Self-Updating:** Includes manual and scheduled update support via `update.sh` and `systemd` user timers.
* **Embedded Metadata:** Includes AppStream (`metainfo.xml`) and Desktop metadata visible in Linux software centers and file properties.

## Other Channels ByHannsMadrid
* **Stable Channel:** [github.com/HannsMadrid/brave-appimage-builder](https://github.com/HannsMadrid/brave-appimage-builder)
* **Beta Channel:** [github.com/HannsMadrid/brave-beta-appimage-builder](https://github.com/HannsMadrid/brave-beta-appimage-builder)
* **Nightly Channel:** [github.com/HannsMadrid/brave-nightly-appimage-builder](https://github.com/HannsMadrid/brave-nightly-appimage-builder)
* **Developer Homepage:** [https://dev-hanns.madrid.im](https://dev-hanns.madrid.im)

## Disclaimer & Trademarks
**This is an unofficial community project (ByHannsMadrid) and is not affiliated with, endorsed by, or sponsored by Brave Software, Inc.** 
* "Brave" and the Brave logo are registered trademarks of Brave Software, Inc.
* The Brave Browser Nightly binary fetched by this script is licensed under the [Mozilla Public License 2.0 (MPL 2.0)](https://github.com/brave/brave-browser/blob/master/LICENSE).
* All build scripts, GUI wrappers, and metadata in this repository are Copyright (c) 2026 Hanns Madrid (ByHannsMadrid), licensed under the MIT License.
