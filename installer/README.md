# BTVG:Core installer components

- setup.ps1 provides a native Windows folder picker, detects the current installation location, copies the packaged application, saves the install path and registers the CLI folder in the current user's PATH.
- setup.cmd launches the setup script.
- install-tools.ps1 displays the grouped 40-tool checkbox wizard, with all requested tools checked by default.
- The tools folder has a native Windows folder picker.
- Selected entries are processed in PowerShell. Supported adapters use winget, npm or pip and are recorded in the ProgramData BTVG95 managed-tools inventory.
- The final status and reported locations are opened in a new Command Prompt window.
- uninstall.ps1 locks the first two removal options on: remove BTVG:Core and remove tools recorded as installed by BTVG:Core. Removing user projects and personal data is optional and unchecked by default.

This is an initial Windows implementation. A full product installer still needs packaging into signed EXE/MSI installers, completed adapters for all tools, verified package IDs, and end-to-end tests on clean Windows machines.


## Windows installation packages

The release workflow compiles `windows-installer.nsi` into `BTVG-Core-Setup.exe`, generates `BTVG-Core.msi` with WiX, and the NSIS setup writes `BTVG-Core-Uninstall.exe` into the installation folder. The uninstaller runs the existing PowerShell removal wizard. The C++ application uses a statically linked MSVC runtime, so a separate BTVG DLL is not required by this launcher build.

## Android package

The Android Gradle project builds a debug APK and packages the repository dashboard assets in its WebView. This debug APK is for testing/sideloading and is not a Play Store-signed release.
