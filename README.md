# RTL-to-GDSII Implementation of a 15-Bit Error-Detecting Packet Transceiver

Complete end-to-end ASIC implementation—from MATLAB golden modeling and Verilog RTL design to Logic Synthesis, Formal Verification, Placement & Routing, RC Extraction, and Physical Signoff—for a **15-Bit Fixed-Frame Systematic Hamming (15,11) Error-Detecting Packet Transceiver**, implemented using the **Synopsys ASIC Design Flow** on the **Nangate 45nm Open Cell Library** (`NangateOpenCellLibrary_PDKv1_3_v2010_12`).

---

## 1. Introduction & Project Objective

High-speed serial and wireless physical links are vulnerable to channel noise that corrupts transmitted bits in transit. This project designs, verifies, synthesizes, and lays out a physical-layer packet transceiver that:
- Encapsulates an **11-bit user payload** into a synchronized **2-word (15-bit/word) frame**;
- Appends **4 systematic Hamming (15,11) parity bits** capable of **single-bit and double-bit error detection** (`SECDED`-class detection without correction);
- Synchronizes on a fixed Start-of-Frame header on the receiver side, validates both header and payload syndromes independently, and prevents false re-triggering even when payload data equals the header pattern (`11'h7EB`).

**Target Technology & 5-Corner Signoff PVT Suite:**
- **PDK:** Nangate 45nm Open Cell Library (`FreePDK45`, 10-metal stack, standard-cell row height `1.40 um`, site width `0.19 um`)
- **Slow (WC Setup):** `NangateOpenCellLibrary_ss0p95v125c.db` (`0.95 V`, `125 °C`)
- **Worst-Low (Cold Slow):** `NangateOpenCellLibrary_ss0p95vn40c.db` (`0.95 V`, `-40 °C`)
- **Typical (Nominal):** `NangateOpenCellLibrary_tt1p1v25c.db` (`1.10 V`, `25 °C`)
- **Fast (0 °C):** `NangateOpenCellLibrary_ff1p25v0c.db` (`1.25 V`, `0 °C`)
- **Low-Temp (BC Hold):** `NangateOpenCellLibrary_ff1p25vn40c.db` (`1.25 V`, `-40 °C`, used as `-min_version` hold corner in DC and ICC)

---

## 2. Protocol & Framing Specification

### 2.1 Systematic Hamming (15,11) Codeword Format
Every active word on the 15-bit physical link uses Systematic Form, placing the 11 data bits in the MSBs and the 4 parity bits in the LSBs:

```text
Codeword[14:0] = { DATA[10:0], P(3), P(2), P(1), P(0) }
```

**TX Parity Generation Equations (`parity_generator.v`):**
- `P(3) = D(0) ^ D(1) ^ D(2) ^ D(4) ^ D(6) ^ D(7) ^ D(10)`
- `P(2) = D(2) ^ D(3) ^ D(4) ^ D(5) ^ D(7) ^ D(9) ^ D(10)`
- `P(1) = D(1) ^ D(2) ^ D(3) ^ D(4) ^ D(6) ^ D(8) ^ D(9)`
- `P(0) = D(0) ^ D(1) ^ D(2) ^ D(3) ^ D(5) ^ D(7) ^ D(8)`

**RX Syndrome Check (`parity_checker.v`):**
The receiver recomputes parity from `rx_link_in[14:4]` and XORs with `rx_link_in[3:0]` to produce the 4-bit syndrome `S[3:0]`:
- `S[3:0] == 4'b0000` $\rightarrow$ Valid word (`rx_error = 0`)
- `S[3:0] != 4'b0000` $\rightarrow$ Single- or double-bit error detected (`rx_error = 1`)

### 2.2 Fixed 2-Word Synchronous Packet Framing
When idle, the link drives `15'h0000`. Asserting `tx_start` triggers a 2-cycle frame transfer:

| Cycle | Field | `Codeword[14:4]` (Data) | `Codeword[3:0]` (Parity) | Full 15-bit Word | Description |
| :---: | :---: | :---: | :---: | :---: | :--- |
| **Idle** | `IDLE` | `11'h000` | `4'h0` | `15'h0000` | No active frame |
| **Word 0** | `HDR` | `11'h7EB` | `4'hE` | `15'h7EBE` | Start-of-Frame synchronization header |
| **Word 1** | `PAYLOAD` | `tx_data[10:0]` | `P(tx_data)` | `{tx_data, P}` | Encoded 11-bit user payload word |

---

## 3. RTL Design & Architecture

### 3.1 Top-Level Hierarchy (`transceiver_top`)

```mermaid
flowchart LR
    subgraph transceiver_top["transceiver_top (clk, rst_n)"]
        direction TB
        subgraph u_tx["u_tx : tx_top"]
            PG["parity_generator<br/>(Combinational XOR Tree)"]
            TXFSM["tx_fsm<br/>(IDLE / HDR / PAYLOAD)<br/>17 Flip-Flops"]
            PG -->|"parity_bits[3:0]"| TXFSM
        end
        subgraph u_rx["u_rx : rx_top"]
            PC["parity_checker<br/>(Syndrome XOR Tree)"]
            RXFSM["rx_fsm (Gray-Encoded)<br/>(MONITORING / DISCARDED / PAYLOAD)<br/>21 Flip-Flops"]
            PC -->|"S[3:0]"| RXFSM
        end
    end
    TX_IN["tx_start, tx_data[10:0]"] --> u_tx
    u_tx --> TX_OUT["tx_busy, tx_link_out[14:0]"]
    RX_IN["rx_link_in[14:0]"] --> u_rx
    u_rx --> RX_OUT["rx_data[10:0], rx_valid, rx_error"]
```

| Port | Direction | Width | Description |
| :--- | :---: | :---: | :--- |
| `clk` | Input | 1 | System clock (rising-edge triggered) |
| `rst_n` | Input | 1 | Active-low asynchronous reset |
| `tx_start` | Input | 1 | Starts a 2-word packet transmission when sampled high in `IDLE` or `PAYLOAD` |
| `tx_data` | Input | 11 | 11-bit user payload sampled simultaneously with `tx_start` |
| `tx_busy` | Output | 1 | High while TX is transmitting `HDR` and `PAYLOAD` |
| `tx_link_out` | Output | 15 | Synchronous 15-bit physical transmit link (`15'h0000` when idle) |
| `rx_link_in` | Input | 15 | Synchronous 15-bit physical receive link |
| `rx_data` | Output | 11 | Decoded 11-bit payload data presented during `PAYLOAD` state |
| `rx_valid` | Output | 1 | Asserted on valid `HDR` detection and error-free `PAYLOAD` reception |
| `rx_error` | Output | 1 | Asserted if `HDR` fails check or `PAYLOAD` has non-zero syndrome `S[3:0]` |

### 3.2 Transmitter Microarchitecture (`TX/`)
- **`parity_generator.v`:** Purely combinational Hamming (15,11) parity encoder computing `parity_bits[3:0]` from `data_in[10:0]`.
- **`tx_fsm.v`:** 3-state Mealy/Moore FSM (`IDLE = 2'b00`, `HDR = 2'b01`, `PAYLOAD = 2'b10`) with **17 registers** (`state_reg[1:0]`, `data_input_reg[10:0]`, `input_parity_reg[3:0]`):
  - When `tx_start` is asserted in `IDLE` or `PAYLOAD` (supporting **zero-bubble back-to-back packets**), `tx_fsm` latches `{data_in, parity_bits}` into `{data_input, input_parity}` and transitions to `HDR`.
  - In `HDR`, drives `tx_busy = 1` and `tx_link_out = {11'h7EB, 4'hE}` (`15'h7EBE`), then unconditionally advances to `PAYLOAD`.
  - In `PAYLOAD`, drives `tx_busy = 1` and `tx_link_out = {data_input, input_parity}`, returning to `HDR` if `tx_start` is re-asserted or `IDLE` otherwise.
  - *Low-power synthesis advantage:* Because the 15 payload/parity registers load only under `(tx_start && (state == IDLE || state == PAYLOAD))`, Design Compiler automatically infers an integrated clock gate (`CLKGATE`) to freeze those 15 registers whenever idle.

### 3.3 Receiver Microarchitecture (`RX/`)
- **`parity_checker.v`:** Purely combinational syndrome calculator XORing recomputed parity with `data_in[3:0]` to form `S[3:0]`.
- **`rx_fsm.v`:** Uses **Gray-encoded states** (`MONITORING = 2'b00`, `DISCARDED = 2'b01`, `PAYLOAD = 2'b11`) to minimize state-bit switching and registers incoming words (`data_in_reg[14:0]`, `S_reg[3:0]`, `cs_reg[1:0]` = **21 registers**):
  - **`MONITORING`:** Ignores `15'h0000` idle words. On any non-zero word, verifies `data_in[14:4] == 11'h7EB && S == 4'b0000`. If valid, asserts `rx_valid = 1` and transitions to `PAYLOAD`; if corrupted (either wrong header bits or non-zero syndrome), asserts `rx_error = 1` and transitions to `DISCARDED`.
  - **`DISCARDED`:** Skips the following payload cycle cleanly (`rx_valid = 0`, `rx_error = 0`) and returns to `MONITORING`, preventing a corrupted header's payload from being misread as a new header.
  - **`PAYLOAD`:** Outputs `rx_data = data_in[14:4]`, asserts `rx_valid = 1` if `S == 4'b0000` or `rx_error = 1` otherwise, and unconditionally returns to `MONITORING` (so payload `11'h7EB` cannot falsely trigger a new frame).

---

## 4. Part I & II: Golden Reference & RTL Verification

- **MATLAB Golden Model (`matlab/`):** [`hamming_golden_model.m`](matlab/hamming_golden_model.m) sweeps 100+ vectors (including `0x000`, `0x7FF`, and `0x7EB`) across error-free, all 15 single-bit errors, and all $\binom{15}{2} = 105$ double-bit error masks, then automatically compares RTL simulation results (`tb/rtl_results.csv`) against the golden encoder/decoder:
  - **`matlab/comparison_report.txt`:** **`Total: 12 MATCH, 0 MISMATCH`**
- **QuestaSim 2021.1 RTL Simulations (0 errors, 0 warnings):**
  - `tx_tb` (normal frames, back-to-back frames): **`PASS=19 FAIL=0`**
  - `rx_tb` (clean, header errors, all 15 single-bit & swept 2-bit payload errors): **`PASS=91 FAIL=0`**
  - `top_tb` (`transceiver_top` end-to-end + MATLAB CSV logger): **`PASS=24 FAIL=0`**
  - `gls_tb` (extended suite adding 2-bit header errors): **`PASS=28 FAIL=0`**

---

## 5. Part III: Logic Synthesis & Pre-Layout Verification

Synthesis was executed in **Synopsys Design Compiler (`G-2012.06-SP2`)** using [`syn/scripts/constraints.sdc`](syn/scripts/constraints.sdc) (`0.15 ns` setup / `0.05 ns` hold uncertainty, `0.10 ns` clock transition, false path on async `rst_n`, `20%` I/O delay budget, `BUF_X2` driving cell, and `20 fF` output loads).

### 5.1 Clock Period Sweep (`syn/reports/max_freq_sweep.txt`)

| Clock Period (ns) | Target Freq (MHz) | Setup WNS (ns) | Effective Period (ns) | Achievable $f_{\max}$ (MHz) | Cell Area ($\mu\text{m}^2$) | Status |
| :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| `1.500` | `666.67` | `+0.0027` | `1.4973` | `667.88` | `378.25` | MET |
| **`1.450`** | **`689.66`** | **`+0.0021`** | **`1.4479`** | **`690.67`** | **`377.99`** | **MET (Optimal)** |
| `1.400` | `714.29` | `-0.0318` | `1.4318` | `698.42` | `404.32` | Violated |
| `1.350` | `740.74` | `-0.0505` | `1.4005` | `714.05` | `394.74` | Violated |
| `1.300` | `769.23` | `-0.0750` | `1.3750` | `727.29` | `418.15` | Violated |
| `1.250` | `800.00` | `-0.1682` | `1.4182` | `705.13` | `415.49` | Violated |
| `1.200` | `833.33` | `-0.1689` | `1.3689` | `730.53` | `405.38` | Violated |

### 5.2 High-Speed (`max_freq`) vs. Low-Power (`min_power`) Synthesis at `1.45 ns` (`689.66 MHz`)
- **`max_freq`:** Baseline `compile_ultra -no_autoungroup` (with `-40 °C low_temp` hold fixing and `CLKGATETST_X8` banned for MPW) $\rightarrow$ **`396.34 um^2`** (`190` leaf cells), **`240.22 uW`** total power (`5.35 uW` leakage).
- **`min_power`:** Enabled `set_max_dynamic_power 0`, `set_max_leakage_power 0`, and integrated clock gating (`compile_ultra -gate_clock`) $\rightarrow$ gated **15/38 registers (`39.47%`)** via `SNPS_CLOCK_GATE_HIGH_tx_fsm` (`CLKGATETST_X1`), reducing cell count to `170`, cutting total area by **10.1%** (**`356.44 um^2`**), total power by **10.5%** (**`215.07 uW`**), and leakage by **15.9%** (**`4.50 uW`**) at the exact same `689.66 MHz` speed.
- **Pre-Layout Signoff (Both Modes):**
  - **PrimeTime 5-Corner STA (`slow`, `worst_low`, `typical`, `fast`, `low_temp`):** **0 setup/hold violations across all 5 corners** (only pre-CTS `rst_n` `dont_touch` fanout `38 > 16`, flagged as `DRC_VIOL` and buffered cleanly during PnR).
  - **Formality Equivalence (`fm_shell`):** **`SUCCEEDED`** — **`67/67` passing points** (`29` primary outputs + `38` flip-flops, `0` failing).
  - **VCS (`H-2013.06`) At-Speed `1.45 ns` SDF GLS (Max & Min SDF):** **`GLS TB: PASS=28 FAIL=0`** on **both** `max` and `min` SDF corners for both modes, with `0` annotation errors and `0` timing check violations.

| Synthesized Schematic (`transceiver_top`) | Formal Equivalence (`67/67` Passing) | SDF Gate-Level Simulation (`PASS=28`) |
| :---: | :---: | :---: |
| ![Transceiver Schematic](Screenshots/Transceiver.png) | ![Formality Verification](Screenshots/Formality.png) | ![GLS Waveform](Screenshots/GLS_Waveform3.png) |

---

## 6. Part IV: Placement & Routing and Post-Layout Signoff

Physical implementation was performed in **Synopsys IC Compiler (`G-2012.06-ICC-SP2`)** starting from the clock-gated `min_power` netlist (`1.45 ns` / `689.66 MHz`) at **`CORE_UTIL=0.78`**:

1. **Floorplan & Power Grid:** Compact **`21.28 um x 21.00 um`** core (`446.88 um^2`, **15 horizontal rows**, `1680` placement sites) with `2.0 um` ring channels giving a **`25.28 um x 25.00 um`** die (**`632.00 um^2`**). Built `metal3` (H) / `metal4` (V) `VDD`/`VSS` power rings (`0.25 um` wide), a centered vertical `metal4` strap pair, and 15 `metal1` standard-cell rails.
2. **Placement (`place_opt`):** Achieved **`83.27%` pre-filler standard-cell utilization** (`1399/1680` sites; `82.80%` non-fixed, `185` cells, `372.13 um^2` cell area) with `+25 ps` setup and `+35 ps` hold optimization guardbands.
3. **Clock Tree Synthesis (`clock_opt`):** Synthesized a balanced clock tree using **7 `CLKBUF` cells** (`8` total clock cells incl. `CLKGATETST_X4`, `6.916 um^2` buffer area) feeding 38 sinks with **`27.3 ps` skew**, `0.1576 ns` longest path, and `0` clock DRC violations.
4. **Routing & Fillers (`route_opt` + `insert_stdcell_filler`):** Zroute completed all 227 nets across `metal1`–`metal5` (`1919 um` total wirelength, `1329` vias) with 188 `FILLCELL` instances (`31` `FILLCELL_X4` + `157` `FILLCELL_X2`) and `0` open/short errors.
5. **Post-Layout Verification & Extraction:**
   - **Synopsys Hercules DRC (`icc_verify_drc_nodensity.rpt`):** **`No DRC error is reported!`**
   - **Synopsys ICC LVS (`icc_verify_lvs.rpt`):** **`0` Floating Nets, `0` Short Nets, `0` Open Nets, `0` Electrical Equivalent Errors**
   - **Synopsys ICC PG Verification (`icc_verify_pg_nets.rpt`):** **`Checked 2 nets, 0 have Errors`**
   - **RC Extraction (TLU+ `Cmax`/`Cmin`):** Exported `transceiver_top.spef` (`.max`/`.min`, `225/226 = 99.6%` annotated), `transceiver_top_pnr.v`, `transceiver_top_lvs.v`, `transceiver_top_pnr.sdf`, `transceiver_top.def`, and `transceiver_top.gds`.
   - **PrimeTime Post-Layout 5-Corner STA (with SPEF & propagated clock):**
     - `slow` (`0.95 V, 125 °C`): Setup **`+0.0317 ns`**, Hold **`+0.0512 ns`** $\rightarrow$ **PASS** (effective post-layout $f_{\max} = \mathbf{705.07\text{ MHz}}$)
     - `worst_low` (`0.95 V, -40 °C`): Setup **`+0.7172 ns`**, Hold **`+0.1034 ns`** $\rightarrow$ **PASS**
     - `typical` (`1.10 V, 25 °C`): Setup **`+0.6979 ns`**, Hold **`+0.1130 ns`** $\rightarrow$ **PASS**
     - `fast` (`1.25 V, 0 °C`): Setup **`+0.8123 ns`**, Hold **`+0.0542 ns`** $\rightarrow$ **PASS**
     - `low_temp` (`1.25 V, -40 °C`): Setup **`+0.8461 ns`**, Hold **`+0.0374 ns`** $\rightarrow$ **PASS**
     - **0 constraint violations** across ICC and all 5 PrimeTime corners (`0` MPW, `0` `max_fanout`, `0` `max_transition`, `0` `max_capacitance`).
   - **Post-Layout Formality:** **`SUCCEEDED` (`67/67` passing, `0` failing)**
   - **Post-Layout VCS At-Speed `1.45 ns` SDF GLS (Max & Min SDF):** **`GLS TB: PASS=28 FAIL=0`** on both corners, `0` timing check violations.

| Floorplan & Power Grid (`03_powerplan`) | Placement (`04_placed`, `83.27%`) | Final Routed Layout (`06_routed`) |
| :---: | :---: | :---: |
| ![Powerplan](Screenshots/Powerplan.png) | ![Placement](Screenshots/Placed.png) | ![Final Routed Layout](Screenshots/routed.png) |

---

## 7. Pre-Layout vs. Post-Layout PPA Comparison

| Metric | Pre-Layout (`max_freq`) | Pre-Layout (`min_power`) | Post-Layout (`PnR Final`) |
| :--- | :---: | :---: | :---: |
| **Target Clock / Frequency** | `1.45 ns` (`689.66 MHz`) | `1.45 ns` (`689.66 MHz`) | **`1.45 ns` (`689.66 MHz`)** |
| **Slow Corner STA (`ss0p95v125c`)** | `+0.0050` / `+0.2025 ns` | `+0.0099` / `+0.2025 ns` | **`+0.0317` / `+0.0512 ns` (`PASS`)** |
| **Worst-Low STA (`ss0p95vn40c`)** | `+0.5353` / `+0.0885 ns` | `+0.5294` / `+0.0854 ns` | **`+0.7172` / `+0.1034 ns` (`PASS`)** |
| **Typical Corner STA (`tt1p1v25c`)** | `+0.5345` / `+0.0990 ns` | `+0.5310` / `+0.0966 ns` | **`+0.6979` / `+0.1130 ns` (`PASS`)** |
| **Fast Corner STA (`ff1p25v0c`)** | `+0.6348` / `+0.0472 ns` | `+0.6291` / `+0.0439 ns` | **`+0.8123` / `+0.0542 ns` (`PASS`)** |
| **Low-Temp STA (`ff1p25vn40c`)** | `+0.6599` / `+0.0309 ns` | `+0.6527` / `+0.0279 ns` | **`+0.8461` / `+0.0374 ns` (`PASS`)** |
| **Constraint Violations** | `rst_n` fanout only (pre-CTS) | `rst_n` fanout only (pre-CTS) | **`0` (All 5 corners + ICC)** |
| **Total Power (`0.95V, 125C`)** | `240.22 uW` (`5.35 uW` leak) | `215.07 uW` (`4.50 uW` leak) | **`258.61 uW` (`4.78 uW` leak)** |
| **Clock Gating / CTS** | `0` ICGs / Ideal clock | `1` `CLKGATETST_X1` (`15/38` regs) / Ideal | **`CLKGATETST_X4` + `7` `CLKBUF`s (`27.3 ps` skew)** |
| **Standard-Cell Area** | `396.34 um^2` (`190` cells) | `356.44 um^2` (`170` cells) | **`372.13 um^2` (`185` cells)** |
| **Core Area & Utilization** | N/A | N/A | **`446.88 um^2` (`83.27%`, 15 rows)** |
| **Total Chip Die Area** | N/A | N/A | **`632.00 um^2` (`25.28 x 25.00 um`)** |
| **Signal Wirelength** | N/A | N/A | **`1919 um` (`metal1`–`metal5`, `1329` vias)** |
| **DRC / LVS / PG / Zroute** | N/A | N/A | **`0` Hercules DRC / `0` LVS / `0` PG / `0` Route** |
| **Formality Equivalence** | `67/67` (`SUCCEEDED`) | `67/67` (`SUCCEEDED`) | **`67/67` (`SUCCEEDED`)** |
| **At-Speed `1.45 ns` SDF GLS (VCS)** | `28/28` max & min (`0` viol) | `28/28` max & min (`0` viol) | **`28/28` max & min (`0` viol)** |

---

## 8. Repository Structure & Quick Start

```text
.
├── Makefile              # Top-level automation across RTL sim, MATLAB, Synthesis, and PnR
├── TX/                   # parity_generator.v, tx_fsm.v, tx_top.v
├── RX/                   # parity_checker.v, rx_fsm.v, rx_top.v
├── top/                  # transceiver_top.v
├── tb/                   # tx_tb.v, rx_tb.v, top_tb.v, gls_tb.v, rtl_results.csv, gls_results.csv
├── matlab/               # MATLAB golden model & automated comparison report
├── syn/                  # Part III DC/FM/PT/VCS scripts, netlists, SDF, DDC, logs, reports
├── pnr/                  # Part IV ICC/PT/FM/VCS scripts, GDSII, SPEF, DEF, logs, reports
└── Screenshots/          # Schematic, Formality, GLS waveform, and PnR layout images
```

Place the extracted Nangate 45nm PDK (`standard_cell_libraries/NangateOpenCellLibrary_PDKv1_3_v2010_12`) next to the repository root (or export `PDK_DIR`), then run:

```bash
make help           # Show all available targets
make sim_rtl        # Run QuestaSim RTL testbenches
make verify_matlab  # Run MATLAB golden model & automated CSV comparison
make syn            # Part III: frequency sweep, max_freq, min_power, Formality, STA, GLS
make pnr_all        # Part IV: IC Compiler PnR (CORE_UTIL=0.78), 5-corner SPEF STA, Formality, GLS
make summary        # Print consolidated verification & PPA summary
make all            # Run complete RTL-to-GDSII flow end-to-end
```

See [`syn/README.md`](syn/README.md) and [`pnr/README.md`](pnr/README.md) for detailed stage-by-stage tool instructions and report deliverables.
