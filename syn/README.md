# Part III: Synthesis, Formal Verification, Multi-Corner STA & GLS

This directory contains the complete Synopsys ASIC synthesis and verification flow for `transceiver_top` using the **Nangate 45nm Open Cell Library** (`NangateOpenCellLibrary_PDKv1_3_v2010_12`).

## 1. Prerequisites (Linux Synopsys Environment)

1. Extract `standard_cell_libraries.tar` next to the project directory (`../../standard_cell_libraries/NangateOpenCellLibrary_PDKv1_3_v2010_12`), or set `PDK_DIR`:
   ```bash
   export PDK_DIR=/path/to/NangateOpenCellLibrary_PDKv1_3_v2010_12
   ```
2. Ensure Synopsys tools (`dc_shell`, `design_vision`, `fm_shell`, `pt_shell`, and VCS `H-2013.06`) are on your `PATH`.
   - **VCS GLS:** Point `VCS_HOME` to `/usr/synopsys/H-2013.06` (`setenv VCS_HOME /usr/synopsys/H-2013.06`).
   - **Formality:** Ensure the VM network interface (`eth0`, e.g., Host-Only) is connected before launching `fm_shell`.

## 2. Running the Flow

Run all commands from inside `RTL-to-GDSII-Error-Detecting-Packet-Transceiver/syn/`:

```bash
# 1. Sweep clock periods to find maximum achievable frequency (f_max)
make freq_sweep

# 2. High-speed synthesis at verified f_max (1.45 ns = 689.66 MHz)
make syn_max_freq CLK_PERIOD_MAX=1.45

# 3. Minimum-power synthesis at the same 1.45 ns clock (with integrated clock gating)
make syn_min_power CLK_PERIOD_PWR=1.45

# 4. Formal equivalence verification (Formality)
make fm SYN_MODE=max_freq
make fm SYN_MODE=min_power

# 5. Multi-corner Static Timing Analysis (PrimeTime: slow, worst_low, typical, fast, low_temp)
make sta SYN_MODE=max_freq
make sta SYN_MODE=min_power

# 6. At-speed 1.45 ns Gate-Level Simulation with max & min SDF (VCS H-2013.06 or QuestaSim)
make gls_vcs SYN_MODE=max_freq
make gls_vcs SYN_MODE=min_power
```

## 3. Achieved Part III Results (`1.45 ns` / `689.66 MHz`)

| Metric | `max_freq` (Baseline) | `min_power` (Clock-Gated) |
| :--- | :---: | :---: |
| **Cell Area** | `396.34 um^2` (`190` cells) | `356.44 um^2` (`170` cells, 15/38 regs gated via `CLKGATETST_X1`) |
| **Total Power (`0.95V, 125C`)** | `240.22 uW` (`5.35 uW` leak) | `215.07 uW` (`4.50 uW` leak) |
| **Slow STA (`ss0p95v125c`)** | `+0.0050 ns` / `+0.2025 ns` | `+0.0099 ns` / `+0.2025 ns` |
| **Worst-Low STA (`ss0p95vn40c`)** | `+0.5353 ns` / `+0.0885 ns` | `+0.5294 ns` / `+0.0854 ns` |
| **Typical STA (`tt1p1v25c`)** | `+0.5345 ns` / `+0.0990 ns` | `+0.5310 ns` / `+0.0966 ns` |
| **Fast STA (`ff1p25v0c`)** | `+0.6348 ns` / `+0.0472 ns` | `+0.6291 ns` / `+0.0439 ns` |
| **Low-Temp STA (`ff1p25vn40c`)** | `+0.6599 ns` / `+0.0309 ns` | `+0.6527 ns` / `+0.0279 ns` |
| **Formality Equivalence** | `67/67` (`SUCCEEDED`) | `67/67` (`SUCCEEDED`) |
| **At-Speed `1.45 ns` SDF GLS (VCS)** | `28/28` max & min (`0` viol) | `28/28` max & min (`0` viol) |

*(Note: Pre-CTS PrimeTime flags `DRC_VIOL` solely for `rst_n` `dont_touch` fanout `38 > 16`; `0` setup/hold violations exist across all 5 corners, and `rst_n` is buffered cleanly in Part IV PnR. `CLKGATETST_X8` is excluded via `set_dont_use` to prevent its slow-corner `0.833 ns` min-pulse-width violation at `1.45 ns`.)*

## 4. Deliverables Checklist for Report

- **Max Clock Frequency & Min Power**:
  - `reports/max_freq_sweep.txt` (period sweep and calculated $f_{\max}$)
  - `reports/max_freq/qor.rpt`, `timing_setup.rpt`, `timing_hold.rpt`, `area.rpt`, `power.rpt`
  - `reports/min_power/qor.rpt`, `timing_setup.rpt`, `timing_hold.rpt`, `area.rpt`, `power.rpt`, `clock_gating.rpt`
- **Multi-Corner Timing Analysis**:
  - `reports/<mode>/sta_corner_summary.txt`
  - `reports/<mode>/sta_{slow,worst_low,typical,fast,low_temp}_{setup,hold,constraints}.rpt`
- **Formal Verification**:
  - `reports/<mode>/fm_status.rpt`, `fm_matched.rpt`, `fm_unmatched.rpt`, `fm_passing_points.rpt`, `fm_failing_points.rpt`
- **Gate-Level Simulation Waveforms**:
  - `tb/gls_tb.vcd` / `logs/gls_sim_<mode>_{max,min}.log`
- **Synthesized Schematics**:
  Launch `design_vision` and load the target/link libraries before reading `.ddc`:
  ```tcl
  source scripts/common_setup.tcl
  set_app_var target_library [list $LIB_SLOW_DB]
  set_app_var link_library   [list * $LIB_SLOW_DB]
  read_ddc ddc/transceiver_top_min_power.ddc
  link
  ```
