# BTVG-Core
BTVG95 custom processors, microcontrollers, IDE, firmware and development ecosystem

## Trial 1.0 — 28 workspace modules

1. BTVG:Studio
2. BTVG:Editor
3. BTVG:Projects
4. BTVG:Builder
5. BTVG:Compiler
6. BTVG:Debugger
7. BTVG:Terminal
8. BTVG:Designer
9. BTVG:Database
10. BTVG:AI
11. BTVG:Extensions
12. BTVG:Packages
13. BTVG:Git
14. BTVG:Cloud
15. BTVG:Simulator
16. BTVG:Device Manager
17. BTVG:Firmware
18. BTVG:MicroPython
19. BTVG:Arduino
20. BTVG:Web
21. BTVG:Mobile
22. BTVG:Desktop
23. BTVG:Game Studio
24. BTVG:Docs
25. BTVG:Settings
26. BTVG:Updater
27. BTVG:Testing
28. BTVG:Deployment

The first trial provides a native C++ Windows desktop shell displaying all 28 module entry cards. These are initial workspace entry points; the complete editors, compilers, debuggers, cloud services and device integrations will be implemented in later stages.

## Language roadmap

C, C++, C#, Java, Kotlin, Python, MicroPython, JavaScript, TypeScript, HTML and CSS. A language is considered executable/supported only after its toolchain or runtime integration and tests are implemented.

## Build the Windows trial

Requirements: Visual Studio with the Desktop development with C++ workload and CMake 3.24+.

```powershell
cmake -S . -B build -A x64
cmake --build build --config Release
```

The executable is generated at `build/Release/BTVG-Core.exe`.

## GitHub Actions

The **BTVG:Core Windows Trial** workflow builds the EXE on pushes, pull requests and manual runs. Download the `BTVG-Core-Windows-Trial` artifact from a successful Actions run.

## Hardware connection safety

USB port detection alone must never mark a device as connected. The device status must change only after the selected communication protocol receives and validates a response from the device.

## Trial status

Trial 1.0 — initial dashboard shell and Windows build pipeline. The other modules are planned entry points, not yet fully implemented applications.
