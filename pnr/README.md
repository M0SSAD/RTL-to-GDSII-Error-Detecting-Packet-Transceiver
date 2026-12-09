# Part IV: Placement & Routing and Post-Layout Verification

This directory contains the Synopsys **IC Compiler** (`icc_shell`), **Hercules DRC**, **PrimeTime** (`pt_shell`), **Formality** (`fm_shell`), **VCS** (`H-2013.06`), and **Milkyway GUI** scripts for `transceiver_top` using the **Nangate 45nm Open Cell Library** (`NangateOpenCellLibrary_PDKv1_3_v2010_12`).

## 1. Inputs from Part III & PDK

- **Synthesized Netlist & Constraints**: `../syn/netlist/transceiver_top_$(SYN_MODE).v` and `.sdc` (defaults to `SYN_MODE=min_power` at `1.45 ns` / `689.66 MHz`, `356.44 um^2`).
- **45nm PDK Physical Files** (auto-detected under `../../standard_cell_libraries/NangateOpenCellLibrary_PDKv1_3_v2010_12` or via `$PDK_DIR`):
  - Milkyway techfile: `tech/techfile/milkyway/FreePDK45_10m.tf`
  - Milkyway reference library: `lib/Back_End/mdb` (`CEL/` & `FRAM/`)
  - TLU+ & layer map: `tech/rcxt/FreePDK45_10m_{Cmax,Cmin}.tlup`, `FreePDK45_10m.map`
  - GDS map: `tech/strmout/FreePDK45_10m_gdsout.map`
  - Calibre decks & SPICE (optional if Calibre is licensed): `tech/runset/calibre/calibre{DRC,LVS}.rul`, `lib/Back_End/spice/NangateOpenCellLibrary.spi`

## 2. Running Part IV on the VM

Run all commands from inside `RTL-to-GDSII-Error-Detecting-Packet-Transceiver/pnr/`:

```bash
# 1. Placement & Routing + Hercules DRC + ICC LVS + SPEF RC extraction + GDSII export
make pnr CORE_UTIL=0.88

# 2. Post-layout multi-corner STA with extracted SPEF (slow, typical, fast)
make post_sta

# 3. Post-layout Formal Verification (ensure VM network eth0 is connected!)
make post_fm

# 4. Post-layout Gate-Level Simulation with post-route SDF (VCS H-2013.06)
make post_gls

# 5. Inspect & screenshot layout stages (02_floorplan .. 06_routed) in Milkyway GUI
make gui

# (Optional) Calibre signoff DRC & LVS on GDSII (requires licensed Calibre/v2lvs):
# make calibre_drc
# make calibre_lvs
```

## 3. Achieved Pre-Layout vs. Post-Layout PPA Summary

| Metric | Pre-Layout (`min_power`) | **Post-Layout (Final PnR)** |
| :--- | :---: | :---: |
| **Clock Period / Frequency** | `1.45 ns` (`689.66 MHz`) | **`1.45 ns` (`689.66 MHz`)** |
| **Slow STA (Setup / Hold)** | `+0.0099 ns` / `+0.2025 ns` (`PASS`) | **`+0.0720 ns` / `+0.1449 ns` (`PASS`)** |
| **Typical STA (Setup / Hold)** | `+0.5310 ns` / `+0.0966 ns` (`PASS`) | **`+0.7250 ns` / `+0.0448 ns` (`PASS`)** |
| **Fast STA (Setup / Hold)** | `+0.6291 ns` / `+0.0439 ns` (`PASS`) | **`+0.8286 ns` / `+0.0035 ns` (`PASS`)** |
| **Total Power (`0.95V, 125C`)** | `215.07 uW` (`4.50 uW` leak) | **`237.38 uW` (`4.38 uW` leak)** |
| **Standard-Cell Area** | `356.44 um^2` (`170` cells) | **`356.17 um^2` (`173` cells, incl. 4 CTS buffers)** |
| **Core Area / Utilization** | — | **`391.02 um^2` (`91.09%`, 14 rows)** |
| **Total Die Area** | — | **`565.22 um^2` (`23.95 x 23.60 um`)** |
| **Clock Tree Skew** | Ideal (`0` buffers) | **`81.2 ps` (4 `CLKBUF`s, `0` DRC)** |
| **DRC / LVS / Route** | — | **`0` Hercules DRC / `0` LVS / `0` Route viols** |
| **Formality Equivalence** | `67/67` (`SUCCEEDED`) | **`67/67` (`SUCCEEDED`)** |
| **SDF Gate-Level Sim (VCS)** | `28/28` (`PASS`) | **`28/28` (`PASS`, post-route SDF)** |

## 4. Deliverables Checklist for Report

- **TCL Scripts**: `scripts/common_pnr_setup.tcl`, `scripts/pnr_icc.tcl`, `scripts/post_sta_corners.tcl`, `scripts/post_fm_verify.tcl`
- **Layout Outputs**: `output/transceiver_top.gds`, `transceiver_top.spef` (`.max`/`.min`), `transceiver_top_pnr.v`, `transceiver_top_lvs.v`, `transceiver_top_pnr.sdf`, `transceiver_top_pnr.sdc`, `transceiver_top.def`
- **Physical Verification**: `reports/icc_verify_drc.rpt`, `icc_verify_drc_nodensity.rpt`, `icc_verify_lvs.rpt`, `icc_verify_zrt_route.rpt`, `icc_verify_pg_nets.rpt`
- **Post-Layout PPA & Signoff**: `reports/placement_utilization_pre_filler.rpt`, `placement_utilization.rpt`, `area.rpt`, `power.rpt`, `qor.rpt`, `clock_tree.rpt`, `clock_skew.rpt`, `post_sta_corner_summary.txt`, `post_fm_status.rpt`
- **Screenshots** (in `../Screenshots/`): `Floorplan.png`, `Powerplan.png`, `Placed.png`, `cts.png`, `routed.png`, and `GLS_Waveform1-4.png`
