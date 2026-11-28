# Two-Player FPGA Reaction Timer

A two-player reaction game written in Verilog for the **Terasic DE1-SoC** (Intel Cyclone V) with an **LT24 LCD**.
After a five-second countdown the screen shows **GO**, and the first player to press their button wins.

> University of Leeds · ELEC5566M · Mini-project, Group 20 · 2025

<!-- Add a photo or short GIF of the game running on the board here:
![Demo](docs/demo.gif) -->

## How it plays

| Step | LCD screen | What happens |
|---|---|---|
| 1 | Title | Any button continues |
| 2 | Instructions | `START` begins a round |
| 3 | Ready | 7-segment display counts down 5 → 1 |
| 4 | GO | First valid press from P1 or P2 wins |
| 5 | Winner (P1 / P2) | Any button returns to the instructions |

The current state is also shown on LEDs `LEDR[2:0]`.

## Architecture

```
 KEY[3:0] ──► button_input ×4 ──► fsm_controller ──► display ──► LT24Display ──► LT24 LCD
 (sync + debounce, one-cycle pulse)      │   ▲          │
                                         │   │          └─ 6 image ROMs (title, ins, ready, go, win1, win2)
                                         ▼   │
                                     timer_module ──► seg_display ──► HEX0
```

| Module | Role |
|---|---|
| `top.v` | Top level: wires the blocks to the board pins |
| `fsm_controller.v` | Game FSM: TITLE → INSTRUCTION → READY → GO → WIN, picks the winner |
| `button_input.v` | Synchronises and debounces each push-button and outputs a single-cycle valid press |
| `timer_module.v` | Five-second countdown before GO and drives the 7-segment digit |
| `seg_display.v` | BCD to 7-segment decoder |
| `display.v` | Scans the screen, selects the ROM for the current state and expands RGB233 to RGB565 |
| `rom_*.v` + `*.mif` | 320×240 images (`ready` is a cropped band) stored in on-chip M10K memory |
| `LT24Display.v` | LT24 driver IP **by Thomas Carpenter, University of Leeds** (unchanged) |
| `scripts/pic_2_hex.m` | MATLAB: converts an image into an RGB233 `.mif` ROM file |

## Build

1. Open `Main_Fsm.qpf` in Quartus Prime (22.1 Lite or later).
2. Compile. Pins and I/O standards are in `Main_Fsm.qsf`; timing constraints are in `reaction_timer.sdc`.
3. Program the DE1-SoC with the `.sof` from `output_files/` and plug the LT24 into GPIO-0.

| Board control | Function |
|---|---|
| `KEY0` | Player 2 |
| `KEY1` | Restart |
| `KEY2` | Start |
| `KEY3` | Player 1 |
| `SW0` | Reset |

## Simulation

```bash
# Self-checking game-logic test (Icarus Verilog), runs in seconds
iverilog -g2005 -o sim testbenches/tb_selfcheck.v testbenches/display_stub.v \
  src/top.v src/fsm_controller.v src/timer_module.v src/button_input.v src/seg_display.v
vvp sim
```

It checks that the countdown runs, that a press during READY is ignored, that the first press after GO wins, and how a simultaneous press is resolved.
`testbenches/tb.v` is the original stimulus testbench for ModelSim/Questa.

## Known limitations and next steps

- **Fixed countdown**: GO always appears after 5 s, so players can anticipate it. A random delay from an LFSR would make it fairer.
- **No false-start penalty**: pressing early is ignored instead of losing the round.
- **Tie-break**: if both presses arrive on the same clock edge, Player 1 wins.
- **Reaction time not displayed**: the game shows who won, not the time in milliseconds.
- **Memory**: the six images use about 3.2 Mbit of the 4 Mbit block RAM. Most images only use 8 colours, so a 3-bit palette would save around 60%.

## Team and credits

Two-person team project:

- **Vishnudeva Govindarajan** ([@vishnudevav](https://github.com/vishnudevav); course commits as @VishnudevaG)
- **Schuyler0122** ([@Schuyler0122](https://github.com/Schuyler0122))
- `LT24Display.v`: Thomas Carpenter, University of Leeds

Originally developed in the course repository for ELEC5566M at the University of Leeds and republished here as a portfolio copy.
