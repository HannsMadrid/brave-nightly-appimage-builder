# Brave Browser Nightly (Unofficial ByHannsMadrid) — AppImage Builder

![Total Downloads](https://img.shields.io/github/downloads/HannsMadrid/brave-nightly-appimage-builder/total?label=AppImage%20Downloads&color=9333ea)
![License](https://img.shields.io/badge/License-ByHannsMadrid%20No--Derivatives-orange)

**Maintained by [Hanns Madrid (ByHannsMadrid)](https://dev-hanns.madrid.im)** • Contact: `dev-hanns@madrid.im`

Build scripts and automated AppImage releases for the Linux **Nightly** channel of Brave Browser—featuring portable `.config` persistence, AppArmor sandbox setup, and `.zsync` delta updates.

## Repositories by Hanns Madrid
* **Homepage:** [https://dev-hanns.madrid.im](https://dev-hanns.madrid.im)
* **Stable:** [HannsMadrid/brave-appimage-builder](https://github.com/HannsMadrid/brave-appimage-builder)
* **Beta:** [HannsMadrid/brave-beta-appimage-builder](https://github.com/HannsMadrid/brave-beta-appimage-builder)
* **Nightly:** [HannsMadrid/brave-nightly-appimage-builder](https://github.com/HannsMadrid/brave-nightly-appimage-builder)

---

## Quick Start

### One-Line Terminal Build
```bash
bash <(curl -fsSL https://raw.githubusercontent.com/HannsMadrid/brave-nightly-appimage-builder/main/build-brave-nightly-appimage.sh)
```

### Graphical Installer
```bash
git clone https://github.com/HannsMadrid/brave-nightly-appimage-builder.git
cd brave-nightly-appimage-builder
chmod +x gui-installer.sh && ./gui-installer.sh
```

---

## Features & Delta Updates
* **Portable Persistence:** Creates a sibling `<AppImageName>.config` folder to keep bookmarks, extensions, and settings isolated across updates.
* **First-Run AppArmor Helper:** Detects restricted user namespaces on Ubuntu 24.04+ and Debian systems and offers a one-click graphical setup prompt on first launch.
* **Delta Updates (`.zsync`):** Pre-built binaries on the [Releases](https://github.com/HannsMadrid/brave-nightly-appimage-builder/releases) page work directly with **Gear Lever**, **`AppImageUpdate`**, or `./Brave-Nightly-ByHannsMadrid-*-x86_64.AppImage --update-appimage`.

---

## Disclaimer & License
**Unofficial community project—not affiliated with, endorsed by, or sponsored by Brave Software, Inc.**
* "Brave" and the Brave logo are registered trademarks of Brave Software, Inc.
* Brave binaries are governed by the [Mozilla Public License 2.0 (MPL 2.0)](https://github.com/brave/brave-browser/blob/master/LICENSE).
* Build scripts and wrappers in this repository are Copyright (c) 2026 Hanns Madrid (`dev-hanns@madrid.im`), licensed under the **ByHannsMadrid Source-Available No-Derivatives License** (see `LICENSE`). External modifications and derivative distributions are prohibited without written permission.
