# BTVG:Core
BTVG95 experimental processor, microcontroller, firmware, and developer-tool ecosystem.

## Components
1. BTVG:Core IDE — create projects with a root `.cds` complete-sketch descriptor and native language files under `src/`.
2. BTVG:Core Firmware — keep the firmware project descriptor (`.fwcds`) and compiled binary output (`.sdcs`) inside the project's `firmware/` folder.
3. BTVG:Core SDK — C/C++ APIs, drivers, and libraries.
4. BTVG:Core MicroPython — runtime port and board support.
5. BTVG:Core Boards — hardware designs and board definitions.
6. BTVG:Core CLI — project creation, environment checks, and tool setup.
7. BTVG:Core AppHub — manage IDE, SDK, board packages, and firmware.

## CLI
- `bc` displays all commands.
- `bc --version` displays the installed version.
- `bc rq install-tools` opens the graphical tool selector and runs supported selected installers.
- `bc create` creates the standard project folder structure.

## Hardware roadmap
The first research target is BTVG:Core C1, a 32-bit RISC-V-compatible experimental CPU. The first RTL is a simulation-first ALU proof of concept, not a complete microcontroller or production silicon.

USB-A is a family connector requirement. Each board must specify its USB role and have its power, wiring, protection, and programming design reviewed before fabrication.

No BTVG:Core silicon or production board has been manufactured yet.
