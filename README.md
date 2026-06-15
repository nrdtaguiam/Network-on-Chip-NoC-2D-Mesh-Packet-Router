# Network-on-Chip (NoC) 2D-Mesh Packet Router ("noc_mesh_router")

A fully synthesizable, high-performance, and contention-handling 5-port 2D-Mesh NoC Router designed for the SkyWater 130nm PDK synthesis pipeline. The simulation and verification are automated using Icarus Verilog and vvp within a WSL (Windows Subsystem for Linux) context.

---

## 1. Directory Structure

```text
noc_mesh_router/
├── rtl/
│   ├── fifo_buffer.v    # 4-word deep First-Word Fall-Through (FWFT) FIFO buffer
│   ├── arbiter.v        # 5-port Round-Robin Arbiter
│   └── noc_router.v     # Top-level router module integrating XY routing and MUXes
└── tb/
    ├── tb_noc_router.v  # Testbench covering contention, backpressure, and routing
    └── Makefile         # Linux simulation automation wrapper
```

---

## 2. Hardware Architecture & Design Specifications

### Packet Format (32-bit Fixed Width)
Packets are formatted as a single 32-bit word with the following field allocations:
| Bit Range | Field Name | Width (bits) | Description |
|---|---|---|---|
| `[31]` | Packet Valid | 1 | High if the packet is valid, low otherwise |
| `[30:28]` | Destination X | 3 | Target column address in the 2D mesh grid |
| `[27:25]` | Destination Y | 3 | Target row address in the 2D mesh grid |
| `[24:22]` | Source X | 3 | Sender's column address |
| `[21:19]` | Source Y | 3 | Sender's row address |
| `[18:0]` | Payload | 19 | Application-specific data payload |

### Router Ports
The router features five bi-directional directional ports:
- `LOCAL`: Connects to the local processing core.
- `NORTH`: Grid connection going up (+Y direction).
- `EAST`: Grid connection going right (+X direction).
- `SOUTH`: Grid connection going down (-Y direction).
- `WEST`: Grid connection going left (-X direction).

Each port uses a standard **Ready-Valid Handshake Protocol**:
- **Input Port Interface**: `in_data` (32-bit), `in_valid` (1-bit), `in_ready` (1-bit output, backpressure).
- **Output Port Interface**: `out_data` (32-bit), `out_valid` (1-bit output), `out_ready` (1-bit input, backpressure).

### Internal Sub-Modules
1. **Input Buffering (`fifo_buffer.v`)**:
   - Each input port is equipped with a 4-word deep synchronous FIFO buffer.
   - Designed using a First-Word Fall-Through (FWFT) read style to make the head-of-line (HOL) packet combinational and immediately readable by the routing engine.
   - Prevents data loss during routing blockages. Backpressure is asserted (`in_ready = 0`) when a buffer is full.

2. **Routing Engine (XY Routing Logic)**:
   - Evaluated combinationally on the head-of-line packet of each active FIFO.
   - **Algorithm**:
     - If `dest_x > my_x`, route the packet to the `EAST` output.
     - If `dest_x < my_x`, route the packet to the `WEST` output.
     - If `dest_x == my_x` and `dest_y > my_y`, route to the `NORTH` output.
     - If `dest_y < my_y` (when `dest_x == my_x`), route to the `SOUTH` output.
     - If `dest_x == my_x` and `dest_y == my_y`, the packet has reached its destination; route it to the `LOCAL` output.
   - Since routing decisions never switch from Y back to X, XY routing is structurally deadlock-free.

3. **Switch Allocator & Arbiter (`arbiter.v`)**:
   - Each output port has its own 5-port Round-Robin Arbiter to handle port contention.
   - Resolves conflicts when multiple input ports simultaneously request the same output port.
   - Priorities rotate cyclically when a transfer successfully completes (`out_valid && out_ready` handshake), ensuring fair bandwidth allocation and preventing starvation.

---

## 3. Simulation & Verification Results

The testbench (`tb_noc_router.v`) instantiates the router at grid coordinates `(X=2, Y=2)`. It runs two major test scenarios:

### Test Case 1: Port Contention & Backpressure
- **Packet A** (injected at `NORTH` input): Destination `(3,2)`, Source `(2,3)`, Payload `0x1A1A1`.
- **Packet B** (injected at `LOCAL` input): Destination `(3,2)`, Source `(2,2)`, Payload `0x2B2B2`.
- Both packets target `(3,2)`. Since `dest_x = 3 > MY_X = 2`, both request the `EAST` output port.
- **Backpressure Stage**: The downstream `EAST` port holds `out_ready_east = 0`. The packets are safely stored in their respective input FIFOs, and `out_valid_east` goes high.
- **Draining & Arbitration Stage**: Downstream asserts `out_ready_east = 1`.
  - The arbiter grants the `EAST` port to the `LOCAL` input first. Packet B (`0xb492b2b2`) is transmitted, and the `LOCAL` FIFO is popped.
  - The priority pointer rotates. In the next cycle, the arbiter grants the `EAST` port to the `NORTH` input. Packet A (`0xb499a1a1`) is transmitted, and the `NORTH` FIFO is popped.

### Test Case 2: Multi-Directional Routing
Verifies that individual routing requests to all directions are correctly processed:
- **Packet C**: `LOCAL` input to `NORTH` output (Dest `(2,3)`) -> Routes to `NORTH`.
- **Packet D**: `EAST` input to `LOCAL` output (Dest `(2,2)`) -> Routes to `LOCAL`.
- **Packet E**: `LOCAL` input to `WEST` output (Dest `(1,2)`) -> Routes to `WEST`.
- **Packet F**: `LOCAL` input to `SOUTH` output (Dest `(2,1)`) -> Routes to `SOUTH`.

All packets were delivered to the correct ports without packet drops or deadlocks.

---

## 4. How to Run

Compilation and simulation reside inside the WSL Linux environment, while control is run from the Windows host.

### Compile and Simulate
From the project root folder on the Windows host, execute:
```bash
wsl make -C tb
```
This runs the simulation, outputs diagnostic logs to your terminal, and writes `simulation.vcd`.

### Clean Temporary Files
To remove build files and simulation waveforms, run:
```bash
wsl make -C tb clean
```
