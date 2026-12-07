# PicoRV32 RISC-V core: RTL to GDSII on SKY130

Physical implementation of the [PicoRV32](https://github.com/YosysHQ/picorv32) RISC-V CPU core on the open-source SkyWater 130nm process. Place and route is run stage by stage in OpenROAD with Tcl scripts. Timing is met at 40 MHz in the slow, typical and fast corners, with clean DRC and LVS.

![Final routed layout](images/final_layout.png)

## Results

| Metric | Result |
|---|---|
| Clock | 40 MHz (25 ns) |
| Synthesised cells | 6,709 |
| Die size | about 464 x 464 um |
| Cell area | 109,484 um2 |
| Core utilisation | 45% at floorplan, 56% final |
| Power (typical corner, default activity) | 8.0 mW |
| Magic DRC / KLayout DRC | 0 / 0 |
| LVS errors | 0 |
| Antenna violations | 0 |
| Magic vs KLayout GDS (XOR) | 0 differences |

### Timing with extracted parasitics

| Corner | Setup slack | Hold slack | Slew/cap violations |
|---|---|---|---|
| Slow (ss, 100C, 1.60V) | +7.40 ns | +0.71 ns | 0 |
| Typical (tt, 25C, 1.80V) | +13.81 ns | +0.24 ns | 0 |
| Fast (ff, -40C, 1.95V) | +14.12 ns | +0.05 ns | 0 |

Slew and capacitance are checked against the cell library limits (1.50 ns for slew).

## Problems found and fixed

### 1. Slew and capacitance violations at signoff

The first version met setup and hold in every corner, but still had thousands of slew and capacitance violations.

**Cause:** some nets drove too many gates. They had been repaired only in the typical corner, right up to the library limit. After routing, the worst typical-corner slew was 2.39 ns against a 1.50 ns limit, and the slow corner was worse.

**Fix:** repair in the slow corner with a 0.75 ns slew target and 40% capacitance margin, then repair hold in the fast corner.

| | Before | After |
|---|---|---|
| Violations (slow / typical / fast) | 3,233 / 1,365 / 159 | 0 / 0 / 0 |
| Slow-corner setup slack | +6.32 ns | +7.40 ns |
| Cell area | 94,571 um2 | 109,484 um2 |

**Trade-off:** most of the extra area comes from 1,082 hold buffers, added to reach a 0.05 ns hold margin on top of 0.25 ns of clock uncertainty. A smaller hold-only uncertainty should remove many of them.

### 2. Antenna violations after detailed routing

Routing was DRC-clean, but 15 antenna violations were left. The diodes had been placed using planned routes, and filler cells had already taken the free space.

**Fix:** route first, repair antennas on the real wires, reroute, and add fillers last. Violations went from 15 to 3 to 0.

## Layout stages

**Power grid and pins:** met1 rails (red), met4 straps (pink), met5 straps (blue), with the memory pins on the right and the coprocessor pins on the left.

![Power grid and pins](images/power_grid.png)

**Standard cell placement** (first version, before the slew fix)

![Standard cell placement](images/placement.png)

## Flow

| Script | Stage |
|---|---|
| `config.yaml` | LibreLane baseline run, which also provides the synthesised netlist |
| `picorv32.sdc` | Timing constraints |
| `01_floorplan.tcl` | Die, core, rows and tracks |
| `02_power_pins.tcl` | Tap cells, power grid and pin placement |
| `03_place.tcl` | Placement, slew and capacitance repair |
| `04_cts.tcl` | Clock tree synthesis |
| `04b_hold.tcl` | Hold repair in the fast corner |
| `05_route.tcl` | Routing, antenna repair and fillers |
| `06_signoff.tcl` | Parasitic extraction and STA, run once per corner |
| `07_ir.tcl` | Power and IR drop |
| `08_export.tcl` | Export for GDS, DRC and LVS in LibreLane |

`run1/` and `run2/` hold the scripts, logs and reports from before and after the slew fix. The final GDS, metrics and synthesised netlist are in `results/`.

## How to run

You need [LibreLane](https://github.com/librelane/librelane) and the SKY130 PDK. From the LibreLane shell, in this folder:

```bash
export SC=$(find ~/.ciel -type d -path "*sky130A/libs.ref/sky130_fd_sc_hd" | head -1)
export NL=results/synth.nl.v
export RCX=$(dirname "$(find ~/.ciel -name 'rules.openrcx.sky130A.nom.calibre' | head -1)")

for s in 01_floorplan 02_power_pins 03_place 04_cts 04b_hold 05_route; do
  openroad -exit $s.tcl > $s.log 2>&1 || { echo "Failed at $s"; break; }
done

for c in "ss_100C_1v60 max" "tt_025C_1v80 nom" "ff_n40C_1v95 min"; do
  set -- $c
  LIB=$1 RC=$2 openroad -exit 06_signoff.tcl
done
```

## Limitations

- Not fabricated. All results come from open-source signoff tools.
- Power uses default switching activity, not a real workload.
- IR drop treats the top metal straps as an ideal supply, so it is optimistic.
- No SRAM macros yet.

## Next steps

- Add two SRAM macros and compare floorplans: both on one edge, or in opposite corners
- Reduce the hold buffer count
- Push the clock above 40 MHz

## Credits

- CPU design: [PicoRV32](https://github.com/YosysHQ/picorv32) by Claire Xenia Wolf, ISC licence
- Tools: OpenROAD, LibreLane, Yosys, Magic, KLayout, Netgen
- The Tcl scripts and this README were developed with help from an AI assistant (Claude)

**Author:** Srinivas Narasimhan Kaushik
