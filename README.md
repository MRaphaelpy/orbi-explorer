<div align="center">

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/brand/logos/orbi-wordmark-dark.svg">
  <img src="docs/brand/logos/orbi-wordmark-light.svg" width="360" alt="ORBI">
</picture>

### File Explorer · *Your files, in orbit.*

A fast, private file manager for Android. **No ads, no tracking, no internet.**

[![CI](https://github.com/MRaphaelpy/orbi-explorer/actions/workflows/ci.yml/badge.svg)](https://github.com/MRaphaelpy/orbi-explorer/actions/workflows/ci.yml)
[![License: GPL-3.0](https://img.shields.io/badge/license-GPL--3.0-8B7CFF)](LICENSE)
![Flutter 3.47](https://img.shields.io/badge/Flutter-3.47-55D6E8?logo=flutter&logoColor=white)
![Android](https://img.shields.io/badge/Android-111522?logo=android&logoColor=55D6E8)
![No internet permission](https://img.shields.io/badge/internet-none-242D42)

**English** · [Português](README.pt-BR.md)

</div>

---

ORBI brings back the feel of the classic ES File Explorer, without the parts that ruined it.
The release build has **no `INTERNET` permission at all**: it is removed even if a plugin
tries to add it (`android/app/src/release/AndroidManifest.xml`). Your files, searches
and preferences never leave the device.

## Screenshots

<div align="center">
<h3>ORBI theme (default)</h3>
<table>
  <tr>
    <td align="center"><img src="docs/screenshots/home.png" width="200" alt="Home screen"><br><sub>Home</sub></td>
    <td align="center"><img src="docs/screenshots/drawer.png" width="200" alt="Side menu"><br><sub>Side menu</sub></td>
    <td align="center"><img src="docs/screenshots/browser.png" width="200" alt="Folder with thumbnails"><br><sub>Folders</sub></td>
    <td align="center"><img src="docs/screenshots/search.png" width="200" alt="Search results"><br><sub>Search</sub></td>
  </tr>
  <tr>
    <td align="center"><img src="docs/screenshots/viewer.png" width="200" alt="Image viewer"><br><sub>Image viewer</sub></td>
    <td align="center"><img src="docs/screenshots/analyzer.png" width="200" alt="Storage analyzer"><br><sub>Storage analyzer</sub></td>
    <td align="center"><img src="docs/screenshots/settings.png" width="200" alt="Settings"><br><sub>Settings</sub></td>
    <td align="center"><img src="docs/screenshots/themes.png" width="200" alt="Theme picker"><br><sub>Themes</sub></td>
  </tr>
</table>
</div>

<div align="center">
<h3>Material Expressive theme</h3>
<table>
  <tr>
    <td align="center"><img src="docs/screenshots/home-expressive.png" width="200" alt="Home screen, Material Expressive theme"><br><sub>Home</sub></td>
    <td align="center"><img src="docs/screenshots/drawer-expressive.png" width="200" alt="Side menu, Material Expressive theme"><br><sub>Side menu</sub></td>
    <td align="center"><img src="docs/screenshots/settings-expressive.png" width="200" alt="Settings, Material Expressive theme"><br><sub>Settings</sub></td>
    <td align="center"><img src="docs/screenshots/themes-expressive.png" width="200" alt="Theme picker with accent colors"><br><sub>Themes and accent colors</sub></td>
  </tr>
</table>
</div>

## Features

| | |
|---|---|
| 📁 **Browsing** | Internal storage, SD card, Downloads and root (`/`). Several windows at once, path bar, list or grid, thumbnails, hidden files, sorting by name, size, date or type, and favorite folders. |
| ✂️ **File operations** | Copy, cut, paste, rename and delete, with conflict handling (overwrite, skip, rename, apply to all). Built-in trash, ZIP compression, archive extraction, share, open with, copy path and properties. |
| 🗂️ **Library** | Images, music, videos, documents, APKs, archives and recent files (last 7 days). Backed by Android's MediaStore and cached, so it opens instantly and refreshes in the background. |
| 🔍 **Search** | Same query format as ES: several words, `"exact phrase"`, results ranked by matches. Filters for size, date, hidden files and subfolders. Quick search or deep full-scan search, plus history. |
| 🖼️ **Built-in viewers** | Image viewer that swipes through the folder, audio and video player with a queue, text editor and ZIP/JAR viewer. Everything else opens in another app. |
| 📦 **App manager** | List, open, back up the APK (to `Orbi/Backups`), share the APK, open system details and uninstall user apps. |
| 📊 **Storage analyzer** | Space used by folder and by category, and the 50 largest files. |
| 🎨 **Themes** | **Classic ES** (the old ES look) and **Material Expressive** (Material 3 Expressive shapes and wavy progress), each with its own home screen and side menu. Light, dark or system mode and a choice of accent color. |
| 🌍 **Languages** | Brazilian Portuguese, English and Spanish, or follow the system. |

## Privacy

- No `INTERNET` or `ACCESS_NETWORK_STATE` permission in release builds.
- No ads, no analytics, no accounts.
- Everything ORBI stores (favorites, search history, category cache, settings) stays on the device.

<details>
<summary><b>Permissions ORBI asks for, and why</b></summary>

| Permission | Why |
|---|---|
| `MANAGE_EXTERNAL_STORAGE` | Access to all files (Android 11+) |
| `READ_EXTERNAL_STORAGE` / `WRITE_EXTERNAL_STORAGE` | File access on older Android versions |
| `QUERY_ALL_PACKAGES` | List installed apps in the app manager |
| `REQUEST_DELETE_PACKAGES` | Uninstall apps |
| `REQUEST_INSTALL_PACKAGES` | Hand an APK to the Android installer when you open it |
| `READ_MEDIA_IMAGES` / `VIDEO` / `AUDIO` | Added by the `open_filex` plugin |

On first launch ORBI asks for access to all files and shows nothing else until it is granted.

</details>

## Building

You need Flutter **3.47.8** (pinned in `.fvmrc`; `material_3_expressive` needs 3.47 or later)
and the Android SDK.

```sh
flutter pub get        # also generates the translations
flutter run            # debug build on the connected device
flutter build apk      # release APK, with no network access
```

With FVM, use `fvm flutter ...` instead of `flutter ...`.

<details>
<summary><b>Trouble with accented paths</b></summary>

Some tools break when the project path has accented characters (such as "Área de trabalho"):

- If `flutter analyze` fails with a `FormatException`, run it from a copy of the
  project in an ASCII-only path.
- `fvm use` writes its configuration to the home folder instead. To change versions,
  edit `.fvmrc` and the `.fvm/flutter_sdk` link by hand.

</details>

## Brand

Logos, app icon, colors (Orbit Violet `#8B7CFF`, Cosmic Cyan `#55D6E8`, Space Navy `#111522`)
and the brand guide are in [`docs/brand/`](docs/brand/).

## Project structure

```
lib/
  domain/     Entities and interfaces (ports), no Flutter
  data/       Implementations: Android (MethodChannel), dart:io and plugins
  features/   One folder per feature: navigation, search, actions, themes…
  app/        Wiring (composition_root.dart), shell and permission screen
  l10n/       Translations (.arb)
android/app/src/main/kotlin/…/MainActivity.kt   MediaStore, volumes and apps
```

The architecture, how to extend the app (new file systems, viewers, actions, themes)
and the code conventions are in [ARCHITECTURE.md](ARCHITECTURE.md) (in Portuguese).

## Contributing

Contributions are welcome. A few rules keep the code consistent:

- Import Material from `package:material_ui/material_ui.dart`, never from
  `package:flutter/material.dart`.
- In screens, use the `App*` components from `features/theming/components/`, so that
  switching themes also switches the components.
- No user-visible text in code: add the key to all three `lib/l10n/app_*.arb` files
  and use `context.l10n.key`.

## License

Copyright © 2026 mraphaelpy.

ORBI is free software, released under the [GNU General Public License v3.0](LICENSE).
You can use, study, change and share it; modified versions you distribute must also be
released under the GPL-3.0, with their source code.

<div align="center"><sub>Made by <b>mraphaelpy</b> · Inspired by the classic ES File Explorer, not affiliated with it.</sub></div>
