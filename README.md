# BTVG:Core

**Version:** 1.0.011  
**Publisher:** BTVG95  
**Platforms:** Windows, Linux and macOS

BTVG:Core is a cross-platform starting point for the BTVG95 development workspace. This foundation release includes a C++ launcher, branded dashboard, 28-module directory and a setup-preferences wizard.

## What works in this foundation release

- Native C++ launcher for Windows, Linux and macOS; opens the bundled dashboard in the system browser.
- Responsive dark-blue dashboard with BTVG:Core branding and Inter typography (internet connection is needed to fetch the web font; system fonts are used as fallback).
- Directory of all 28 planned workspace modules.
- One setup assistant with welcome, module selection, custom setup ("None of these"), installation-folder preference and JSON export.
- CMake build and GitHub Actions packaging for Windows, Linux and macOS.

## Important scope note

The setup assistant **saves preferences only**. It does not install IDEs or development toolchains yet. The 28 entries are workspace areas, not 28 completed applications. Individual integrations, actual installation and update services will be delivered in later releases. This avoids presenting placeholder modules as working software.

## Build

Requirements: CMake 3.24+ and a C++20 compiler.

```sh
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build --config Release
cmake --install build --prefix package
```

Keep the `assets` folder beside the executable. Launch `BTVG-Core` (or `BTVG-Core.exe`) to open the dashboard.

## GitHub Actions

The **BTVG:Core 1.0.011 Foundation Builds** workflow creates separate ZIP artifacts for Windows, Linux and macOS. The executable and dashboard assets are packaged together.

## Device status

No hardware connection is assumed. Future device support must verify a real protocol response before displaying a device as connected.
