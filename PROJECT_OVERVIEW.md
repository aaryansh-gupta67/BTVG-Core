# BTVG:Core
BTVG95 experimental processor, microcontroller, firmware, and developer-tool ecosystem.

## Components
1. BTVG:Core IDE — edit .cds (C/C++) and .sdcs (MicroPython).
2. BTVG:Core Firmware — build the proposed .fdws firmware package.
3. BTVG:Core SDK — C/C++ APIs, drivers, and libraries.
4. BTVG:Core MicroPython — runtime port and board support.
5. BTVG:Core Boards — hardware designs and board definitions.
6. BTVG:Core CLI — command-line build and device tools.
7. BTVG:Core AppHub — manage IDE, SDK, board packages, and firmware.

## Hardware roadmap
The first research target is BTVG:Core C1, a 32-bit RISC-V-compatible experimental CPU. The first RTL is a simulation-first ALU proof of concept, not a complete microcontroller or production silicon.

USB-A is a family connector requirement. Each board must specify its USB role and have its power, wiring, protection, and programming design reviewed before fabrication.

No BTVG:Core silicon or production board has been manufactured yet.
