# BTVG:Core

**Version:** 1.0.011  
**Publisher:** BTVG95  
**Platforms:** Windows, Linux and macOS

BTVG:Core is the BTVG95 development workspace. This branch adds the Windows command launcher, initial Install Tools wizard, folder-picker setup script, uninstaller flow, and project-file conventions to the existing dashboard foundation.

## Implemented in this branch

- Existing cross-platform C++ launcher and branded dashboard are preserved.
- Windows CLI launchers: CLI/bc.cmd and CLI/bc.ps1.
- Typing bc displays the command list; supported commands include bc --version, bc list, bc doctor, bc create, bc run, bc config, bc update, and bc uninstall.
- The exact command bc rq install-tools opens a grouped Windows checkbox wizard with all 40 requested tools selected by default.
- PowerShell performs supported package installations and opens CMD with a status/location report.
- Setup provides a native Windows folder picker, remembers the current install directory, and adds the CLI directory to the current user's PATH.
- Uninstaller has two locked checked options (remove BTVG:Core and remove tools tracked as installed by BTVG:Core) and one optional unchecked option (remove user projects and personal data).
- Project creation generates a root ProjectName.cds, firmware/firmware.fwcds, and starter language files under src/, plus include/, libraries/, assets/, and build/.

## Important implementation limits

This is an initial Windows implementation, not a finished installer release. The manifest contains all 40 requested tool choices, but entries marked manual do not yet have an automated installer adapter. Package IDs and unattended installation options still require clean-machine validation. The selected tools folder is saved as a preference; vendor package managers may install into their own default locations. The firmware/firmware.sdcs binary is not fabricated: a real board-specific build adapter and a defined binary container format are required before it is generated.

The CLI's build, update, and device operations are guarded until their compiler, signed update feed, and device adapters exist. The uninstaller only removes tools recorded as newly installed by BTVG:Core; pre-existing tools are left alone.

## Build

Requirements: CMake 3.24+ and a C++20 compiler.

```sh
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build --config Release
cmake --install build --prefix package
```

## GitHub Actions

The foundation workflow builds Windows, Linux and macOS ZIP artifacts. This branch adds Windows setup scripts to the packaged payload; signed EXE/MSI installer packaging remains a separate build step.

## Device status

No hardware connection is assumed. Device status must require a verified response over the selected protocol.

## Installation artifacts

The Windows workflow now compiles a setup EXE with NSIS and an MSI with WiX. The NSIS setup writes a standalone `BTVG-Core-Uninstall.exe` into the chosen install directory. The Android workflow builds a debug APK using the same dashboard assets. These outputs must pass CI before they are considered available. The Windows app is built with the MSVC runtime statically linked; it does not require a separate BTVG application DLL. No placeholder DLL is shipped.
