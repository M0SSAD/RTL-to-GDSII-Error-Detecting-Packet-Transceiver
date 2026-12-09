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

# 5. Multi-corner Static Timing Analysis (PrimeTime: slow, typical, fast)
make sta SYN_MODE=max_freq
make sta SYN_MODE=min_power

# 6. Gate-Level Simulation with SDF back-annotation (VCS H-2013.06 or QuestaSim)
make gls_vcs SYN_MODE=max_freq
make gls_vcs SYN_MODE=min_power
```

## 3. Achieved Part III Results (`1.45 ns` / `689.66 MHz`)

| Metric | `max_freq` (Baseline) | `min_power` (Clock-Gated) |
| :--- | :---: | :---: |
| **Cell Area** | `377.99 um^2` (`184` cells) | `356.44 um^2` (`170` cells, 15/38 regs gated) |
| **Total Power (`0.95V, 125C`)** | `230.31 uW` (`4.71 uW` leak) | `215.07 uW` (`4.50 uW` leak) |
| **Slow STA (Setup / Hold)** | `+0.0102 ns` / `+0.2025 ns` (`PASS`) | `+0.0099 ns` / `+0.2025 ns` (`PASS`) |
| **Typical STA (Setup / Hold)** | `+0.5462 ns` / `+0.0990 ns` (`PASS`) | `+0.5310 ns` / `+0.0966 ns` (`PASS`) |
| **Fast STA (Setup / Hold)** | `+0.6432 ns` / `+0.0472 ns` (`PASS`) | `+0.6291 ns` / `+0.0439 ns` (`PASS`) |
| **Formality Equivalence** | `67/67` (`SUCCEEDED`) | `67/67` (`SUCCEEDED`) |
| **SDF Gate-Level Sim (VCS)** | `28/28` (`PASS`, `FAIL=0`) | `28/28` (`PASS`, `FAIL=0`) |

## 4. Deliverables Checklist for Report

- **Max Clock Frequency & Min Power**:
  - `reports/max_freq_sweep.txt` (period sweep and calculated $f_{\max}$)
  - `reports/max_freq/qor.rpt`, `timing_setup.rpt`, `timing_hold.rpt`, `area.rpt`, `power.rpt`
  - `reports/min_power/qor.rpt`, `timing_setup.rpt`, `timing_hold.rpt`, `area.rpt`, `power.rpt`, `clock_gating.rpt`
- **Multi-Corner Timing Analysis**:
  - `reports/<mode>/sta_corner_summary.txt`
  - `reports/<mode>/sta_{slow,typical,fast}_{setup,hold,constraints}.rpt`
- **Formal Verification**:
  - `reports/<mode>/fm_status.rpt`, `fm_matched.rpt`, `fm_unmatched.rpt`, `fm_passing_points.rpt`, `fm_failing_points.rpt`
- **Gate-Level Simulation Waveforms**:
  - `tb/gls_tb.vcd` / `logs/gls_sim_<mode>.log`
- **Synthesized Schematics**:
  Launch `design_vision` and load the target/link libraries before reading `.ddc`:
  ```tcl
  source scripts/common_setup.tcl
  set_app_var target_library [list $LIB_SLOW_DB]
  set_app_var link_library   [list * $LIB_SLOW_DB]
  read_ddc ddc/transceiver_top_min_power.ddc
  link
  ```
