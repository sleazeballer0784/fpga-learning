# CLAUDE.md: FPGA learning project (Nexys A7 → RISC-V CPU)

This file gives you (Claude) the context to continue guiding me through a self-study FPGA plan. I'm an NUS student (CS1010, so I know C basics). I'm learning digital design on my own, and the goal is a RISC-V CPU on an FPGA to strengthen hardware/FPGA internship applications.

---

## How to teach me (important, follow these)

1. **Start every step by saying concretely what the end result will do**: what the board will show, or what the simulation waveform/console will show. Give this before any concepts or code.
2. **When explaining code, go line by line and say literally what each word and line does.** No analogies and no abstract framing. Example of the style I want: "`<=` is a non-blocking assignment: the new value is stored at the clock edge, at the same moment as every other `<=`."
3. **I write the code, you review it.** For each step, give me: the end result, the concepts, and a **spec** (module name, ports, required behaviour, and any new syntax shown as a small generic pattern). Don't hand me complete files. When I'm stuck, give a **hint** on the specific part I ask about, not the full answer, unless I explicitly ask for the answer.
4. **Review my code like a code review**: list each bug, explain why it's wrong and what it would actually do in hardware, and say what to change. Point out what I got right too. Let me make the fixes myself.
5. Keep instructions click-by-click when they involve Vivado menus. I sometimes get lost in the tool flow.
6. Simulate before going to the board, from stage 3 onwards.

---

## Setup

- **Board:** Digilent **Nexys A7-100T**, FPGA part **`xc7a100tcsg324-1`** (Artix-7). Digilent board files are NOT installed; the part is selected directly.
- **Tools:** Vivado (GUI) on Windows. Builds, simulation and programming are done by me in Vivado. Git runs from **PowerShell** (not Vivado's Tcl console).
- **Project folder:** `E:\fpgalearning\project_1`.
- **Git/GitHub:** repo in the project folder, remote `https://github.com/sleazeballer0784/fpga-learning.git`, branch `main`. Commit after every working step:
  ```
  git add .
  git commit -m "short description of what works"
  git push
  ```
  `.gitignore` excludes Vivado-generated output: `*.runs/ *.cache/ *.hw/ *.sim/ *.gen/ *.ip_user_files/ .Xil/ *.jou *.log *.str`
- **Language:** SystemVerilog (`.sv`). Use `logic` for all hardware signals; `int` only for parameters, loop counters and testbench bookkeeping.
- **Constraints:** `Nexys-A7-100T-Master.xdc` (copied into the project folder). Lines are uncommented as ports are needed. Port names are uppercase and must match `top.sv` exactly.

### Nexys A7 facts I've already learned
- Clock: `CLK100MHZ`, 100 MHz (pin E3). Both its `set_property` line and its `create_clock` line must be uncommented in the XDC.
- `SW[15:0]` and `LED[15:0]`: active-high. `SW[0]`/`LED[0]` are the rightmost.
- 7-seg: segments `CA`–`CG` and `DP` plus digit enables `AN[7:0]`, **all active-low**. All 8 digits share the segment wires. `AN[0]` = rightmost digit.
- Buttons `BTNC/BTNU/BTND/BTNL/BTNR`: active-high. `CPU_RESETN`: **active-low** (0 when pressed).
- Built-in USB-UART on the same micro-USB cable as programming (`UART_TXD_IN` / `UART_RXD_OUT`), for stage 4.
- Programming: micro-USB in the **PROG UART** port, power switch ON, JP3 jumper on USB. Switch the board on **before** Hardware Manager → Auto Connect. If it was switched on afterwards: right-click localhost → Close Server → Auto Connect again.
- The design is lost when the power goes off (volatile). Reprogram each session.

### Vivado gotchas I've hit (check these first when something fails)
- New source files must be created as **SystemVerilog**, not Verilog (otherwise `logic`/`always_comb` cause syntax errors).
- Delete Vivado's template code from new files (the Define Module dialog), or you get duplicate module definitions.
- "Could not find a top module" usually means a syntax error in `top.sv`.
- "Bitstream already up to date" plus no change on the board means the file wasn't saved (look for `*` in the tab name).
- Program Device "top.bit does not exist" means the bitstream hasn't been generated yet or the build failed.
- Simulation shows `Z` on clock/inputs means it's simulating `top` instead of the testbench. Fix: Simulation Sources → right-click the testbench → **Set as Top**.
- "simulate.log being used by another process" means the old simulation is still running. Fix: File → Close Simulation, end `xsimk.exe` in Task Manager, or restart Vivado.
- A signal added to the waveform after a run shows nothing until **Restart** and **Run All**.
- A module only gets built if it's reachable from `top` (nested under it in the Sources tree). Testbenches never go on the board.
- Simulation only runs 1000 ns by default (`# run 1000ns` in the log). If the testbench needs longer, click **Run All**, or the summary/`$finish` never happens.
- The log line `Simulation top is '...'` shows which module is being simulated; check it first when a testbench prints nothing.
- Vivado only reads **saved** files. Save in VS Code (no white dot on the tab) before every build or simulation.
- Build errors are in the **Messages** tab or Design Runs → right-click `impl_1` → Open Run Log, not in the simulator's Tcl output. "Unconstrained Logical Port: N ports" = N ports in `top.sv` have no uncommented XDC line.
- An error is often reported one line late (a missing `;` shows up as "syntax error near" the next line's first word).
- Red underlines in VS Code can be false (its checker may read `.sv` as plain Verilog). Vivado's compile messages are what count.

---

## Coding patterns I've learned (the core toolkit)

1. Module with ports and parameters: `module name #(parameter int P = ...) (input logic a, output logic b);`
2. `assign` for continuous connections and calculations.
3. `always_comb` + `case` for lookup tables and muxes (give every output a value on every path / `default`, to avoid latches).
4. `always_ff @(posedge clk)` counter with a limit (`<=` assignments).
5. Synchronizer: `sync <= {sync[0], raw};` and use `sync[1]` (for any outside input).
6. Edge detector: `press = btn & ~btn_prev;` (a one-clock pulse).
7. Placing modules: `name #(.P(value)) inst (.port(signal), ...);`
8. Synchronous reset: check `if (rst)` first inside `always_ff`.
9. Testbench: no ports, `always #5 clk = ~clk;`, `initial begin ... #delay ...; $finish; end`, small parameter values for fast simulation.
10. Self-checking testbench: nested `for (int i = 0; ...)` loops over inputs, `#1` before reading a combinational output, a reference model stored at the same width as the DUT output, `if (result !== expected)` (`!==` catches X/Z), `int errors`, `$display("... %0d %b %h", ...)`, summary + `$finish`.
11. Multiplexed display: free-running `refresh` counter, `digit = refresh[18:17]`, one `case (digit)` sets both the value and the active-low one-hot `AN`.
12. Two-block FSM: `typedef enum logic [2:0] {...} state_t;`, `always_ff` state register (reset first), `always_comb` next-state with `next = state;` as the first line, and a separate `always_comb case (state)` assigning every output in every branch (Moore).
13. FSM testbench: drive inputs and call checks on `@(negedge clk)` (the design acts on posedge, so this avoids races); a one-clock press = `@(negedge clk) x = 1;` then `@(negedge clk) x = 0;`; a `task automatic check(input ...)` for repeated checks.
14. Wrapper module: `btn_pulse` = `debouncer` instance + edge detector, passing parameters down with `#(.STABLE(STABLE))`. Replication: `{8{x}}`.

Rules I know: `=` in `always_comb`, `<=` in `always_ff`; one driver per signal; widths matter (wide values get silently truncated); concatenation `{a, b}` puts the first item at the high bits.

---

## Progress so far

### Stage 1: tool flow ✅
Switches → LEDs; AND/OR/XOR/NOT; majority vote; equality (`==` vs bitwise XNOR + reduction); reversing bits (concatenation or a `for` loop in `always_comb`). Git and GitHub set up.

### Stage 2: combinational logic ✅
- `hex_to_7seg.sv`: 4-bit hex → 7-segment pattern (`{a,b,c,d,e,f,g}`, 1 = on; inverted at the output because the display is active-low).
- 4-bit adder with carry: `assign {carry, sum} = a + b;`
- `alu.sv`: 4-bit ALU, `op` 3 bits: 000 ADD, 001 SUB, 010 AND, 011 OR, 100 XOR, 101 SLT. A=`SW[3:0]`, B=`SW[7:4]`, op=`SW[10:8]`, zero flag on `LED[15]`.

### Stage 3: sequential logic ✅
- ✅ Step 1: 1 Hz LED blinker; two blinkers at different rates.
- ✅ Step 2: `blinker.sv` module with `MAX` parameter; first testbench `tb_blinker.sv` (MAX = 4), waveform checked.
- ✅ Step 3: button counter (saw switch bounce on real hardware), then `debouncer.sv` (`STABLE` parameter, default 1,000,000 = 10 ms; includes the 2-FF synchronizer) with testbench `tb_debouncer.sv` (STABLE = 10, fake bouncy input). Then an up/down counter: BTNU +1, BTND −1, a separate debouncer instance and edge detector for each button, one shared 4-bit counter.
- ✅ Step 4: synchronous reset from `CPU_RESETN` (inverted with `~`, passed through a debouncer instance), checked first in the counter's `always_ff`.
- ✅ Step 5: multi-digit display. The 4 rightmost digits show `SW[15:0]` as 4 hex digits: a 19-bit `refresh` counter, `digit = refresh[18:17]` (~1.31 ms per digit), one `always_comb case (digit)` setting `hex` and `AN`, one shared `hex_to_7seg`. Buttons/reset/counter kept, `LED[3:0]` = `count`. Commit `2b8dae0`.
- ✅ Step 6: self-checking testbench `tb_alu.sv`. Exhaustive: 6 ops × 16 × 16 = 1536 tests, all pass; also checked that it catches a deliberately broken SUB. Commit `82c1567`.
- ✅ Step 7: FSM combination lock, working on the board.
  - Code: BTNU, BTNU, BTNL, BTNR.
  - 6 states (`typedef enum logic [2:0]`): `IDLE`, `GOT1`, `GOT2`, `GOT3`, `OPEN`, `WRONG`. Center → `IDLE` from any state (checked first). Any wrong direction from IDLE/GOT1–3 → `WRONG`. `OPEN`/`WRONG` stay until center or reset.
  - Moore outputs: `progress` (0000/0001/0011/0111/1111/0000), `unlocked`, `wrong`.
  - `lock_fsm` ports: `clk, rst, up, down, left, right, centre` (one-clock pulses) → `unlocked, wrong, progress[3:0]`.
  - ✅ `lock_fsm.sv` written; ✅ `tb_fsm_lock.sv` (self-checking: `@(negedge clk)` to drive one-clock pulses, a `check` task, 7 scenarios) — all checks pass.
  - ✅ `btn_pulse.sv` (debouncer instance + edge detector, `STABLE` passed through). ✅ top: reset debouncer (level) + 5 `btn_pulse` instances (`z_up` … `z_centre` → `up_p` … `centre_p`), `lock_fsm locky`, `LED[3:0]`=progress, `LED[4]`=wrong, `LED[15:8]`=`{8{unlocked}}`; the up/down counter was removed. 7-seg still shows the switches.
- Debouncer rewrite exercise: reviewed line by line (synchronizer, counter, trusted value) instead of rewriting; closed, `debouncer2.sv` deleted.

### Stage 4: talking to the outside world (in progress)
- 🔄 **Step 1 (current): UART transmitter.** The spec has been given. Plan: `uart_tx.sv` (one byte: `start` pulse + `data[7:0]` → `tx` line, `busy`; parameter `CLKS_PER_BIT` = 868; FSM IDLE/START/DATA/STOP; baud counter + bit index + shift register), `tb_uart_tx.sv` (CLKS_PER_BIT = 4, self-checking: samples `tx` mid-bit and rebuilds the byte), then a "Hello!" sender in top (BTNC triggers it) and the XDC line for `UART_RXD_OUT`.

### Files in the project now
Design: `top.sv`, `hex_to_7seg.v` (a Verilog file, not `.sv`), `debouncer.sv`, `btn_pulse.sv`, `alu.sv` (not used by top), `blinker.sv` (unused now), `lock_fsm.sv` (ports `up, down, left, right, centre` — British spelling). Simulation: `tb_blinker.sv`, `tb_debouncer.sv`, `tb_alu.sv`, `tb_fsm_lock.sv` (module `tb_fsm_lock`). Constraints: `Nexys-A7-100T-Master.xdc`. **Read the actual files in the repo before advising**; they're the source of truth.

---

## Roadmap to the RISC-V CPU (remaining)

Each step lists what I should see when it's done.

### Stage 3: finish
- ✅ **Step 5: multi-digit display:** 4 different hex digits shown at once.
- ✅ **Step 6: self-checking testbench:** a testbench for `alu.sv` that applies inputs, compares against expected values and prints `PASS` / `FAIL: ... expected ...` in the console (`$display`, `if` checks, error count, loops over test vectors). This is the key verification skill for internships.
- ✅ **Step 7: finite state machine:** a combination lock. Enter a button sequence; LEDs show unlocked or wrong. Cover: state encoding with `typedef enum`, the two-block FSM style (`always_ff` state register + `always_comb` next-state/outputs), blocking vs non-blocking assignments, and why you never gate the clock (use clock enables instead). Simulate it with a testbench first.

### Stage 4: talking to the outside world
- **Step 1: UART transmitter:** press a button and "Hello!" appears in a PC serial terminal (e.g. PuTTY or Tera Term, 115200 baud, 8N1). Baud-rate tick counter (100 MHz / 115200 ≈ 868 clocks per bit), shift register, start/stop bits, FSM.
- **Step 2: UART receiver:** type a key on the PC and its ASCII code shows on the 7-seg display. Synchronize the RX line, sample mid-bit.
- **Step 3: echo:** characters typed on the PC are sent back (e.g. converted to uppercase).
- **Step 4 (optional): VGA:** a bouncing square on a monitor (640×480 timing, 25 MHz pixel clock, 12-bit colour port).

### Stage 5: RISC-V CPU
- **Reading first:** Harris & Harris, *Digital Design and Computer Architecture: RISC-V Edition*, chapters 6 (architecture/ISA) and 7 (microarchitecture). (I also have Patt & Patel's *Introduction to Computing Systems*, whose chapters 4–5 cover the LC-3 von Neumann model as background.)
- **Step 1: register file:** 32 × 32-bit, 2 read ports and 1 write port, x0 always reads 0. A self-checking testbench.
- **Step 2: 32-bit ALU:** extend my 4-bit ALU to RV32I operations, with a self-checking testbench.
- **Step 3: memories:** instruction and data memory in block RAM; load a program with `$readmemh` from a hex file.
- **Step 4: single-cycle CPU:** a datapath plus control unit for a subset of RV32I: `add sub and or xor slt addi lw sw beq jal` (extend later). Write a small assembly program (e.g. sum 1..10), assemble it to machine code (e.g. with the RARS or Venus assemblers), and watch the registers change in simulation.
- **Step 5: on the board:** memory-mapped output (a store to a special address drives the LEDs/7-seg), so my CPU runs my program on the real board.
- **Step 6: CPU + UART:** a memory-mapped UART transmitter so the CPU prints text to the PC terminal. This is the main demo.
- **Step 7 (stretch): 5-stage pipeline** with hazard handling (forwarding, stalls, flushes).

### Résumé polish (throughout / at the end)
- Everything in git with meaningful commits.
- A README with a block diagram, a waveform screenshot and a short demo video.
- Read Vivado's timing report and be able to explain "meets timing at X MHz".
- Try Verilator or cocotb for verification.

**Time estimate:** roughly 60–80 focused hours to the main CPU demo; a pipeline adds about 20–40.
