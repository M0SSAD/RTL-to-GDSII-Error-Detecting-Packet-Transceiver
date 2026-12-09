# RTL-to-GDSII Implementation of a 15-Bit Error-Detecting Packet Transceiver

Complete RTL-to-GDSII ASIC design, verification, synthesis, and physical implementation of a **15-Bit Fixed-Frame Systematic Hamming (15,11) Error-Detecting Packet Transceiver** using the **Synopsys ASIC Design Flow** and the **Nangate 45nm Open Cell Library** (`NangateOpenCellLibrary_PDKv1_3_v2010_12`).

---

## 1. Architecture & Protocol Overview

The top-level module [`transceiver_top`](top/transceiver_top.v) integrates the transmitter (`tx_top`) and receiver (`rx_top`) sharing `clk` and active-low asynchronous reset `rst_n`:

- **Systematic Hamming (15,11) Codeword:** `Codeword[14:0] = {DATA[10:0], P(3), P(2), P(1), P(0)}`
  - `P(3) = D(0)^D(1)^D(2)^D(4)^D(6)^D(7)^D(10)`
  - `P(2) = D(2)^D(3)^D(4)^D(5)^D(7)^D(9)^D(10)`
  - `P(1) = D(1)^D(2)^D(3)^D(4)^D(6)^D(8)^D(9)`
  - `P(0) = D(0)^D(1)^D(2)^D(3)^D(5)^D(7)^D(8)`
- **Fixed 2-Word Packet Framing:**
  - **Idle:** `15'h0000`
  - **Word 0 (Header):** `{11'h7EB, 4'hE}` = `15'h7EBE`
  - **Word 1 (Payload):** `{tx_data[10:0], P(tx_data)}`
- **Receiver Error Detection:** Recomputes parity and checks 4-bit syndrome `S[3:0]`; detects all 1-bit and 2-bit errors in either the header (`DISCARDED` state skips payload) or payload (`rx_error` asserted).

---

## 2. Repository Structure

| Path | Description |
| :--- | :--- |
| [`TX/`](TX/) | Transmitter RTL: `parity_generator.v`, `tx_fsm.v`, `tx_top.v` |
| [`RX/`](RX/) | Receiver RTL: `parity_checker.v`, `rx_fsm.v` (Gray-encoded states), `rx_top.v` |
| [`top/`](top/) | Unified top-level wrapper `transceiver_top.v` |
| [`tb/`](tb/) | Testbenches (`tx_tb.v`, `rx_tb.v`, `top_tb.v`, `gls_tb.v`) and RTL/GLS CSV outputs |
| [`matlab/`](matlab/) | Golden reference model (`hamming_15_11_encode.m`, `hamming_15_11_decode.m`, `hamming_golden_model.m`) & `comparison_report.txt` |
| [`syn/`](syn/) | Part III Design Compiler synthesis (`max_freq` & `min_power`), Formality, PrimeTime 3-corner STA, and VCS/QuestaSim SDF GLS |
| [`pnr/`](pnr/) | Part IV IC Compiler PnR, Hercules DRC, ICC LVS, SPEF RC extraction, GDSII (`output/transceiver_top.gds`), and post-layout signoff |
| [`Screenshots/`](Screenshots/) | Design Vision schematics, Formality equivalence, GLS waveforms, and Milkyway layout stage captures |
| [`Makefile`](Makefile) | Single top-level Makefile automating simulation, MATLAB verification, synthesis, PnR, summary, and cleanup |

---

## 3. Verification & Signoff Summary

### Part I & II: Golden Model & RTL Verification
- **MATLAB Golden Reference vs. RTL (`matlab/comparison_report.txt`):** **12 MATCH, 0 MISMATCH** across clean packets, `Payload_Equals_Header` (`11'h7EB`), 1-bit/2-bit payload errors, and header errors.
- **QuestaSim RTL Testbenches (0 errors, 0 warnings):**
  - `tx_tb`: `PASS=19 FAIL=0`
  - `rx_tb`: `PASS=91 FAIL=0`
  - `top_tb`: `PASS=24 FAIL=0`
  - `gls_tb` (RTL): `PASS=28 FAIL=0`

### Part III & IV: Pre-Layout vs. Post-Layout PPA Summary (`Nangate 45nm`)

| Metric | Pre-Layout (`max_freq`) | Pre-Layout (`min_power`) | Post-Layout (`PnR Final`) |
| :--- | :---: | :---: | :---: |
| **Target Clock / Frequency** | `1.45 ns` (`689.66 MHz`) | `1.45 ns` (`689.66 MHz`) | **`1.45 ns` (`689.66 MHz`)** |
| **Slow Corner STA (0.95V, 125C)** | `+0.0102` / `+0.2025 ns` (`PASS`) | `+0.0099` / `+0.2025 ns` (`PASS`) | **`+0.0720` / `+0.1449 ns` (`PASS`)** |
| **Typical Corner STA (1.10V, 25C)** | `+0.5462` / `+0.0990 ns` (`PASS`) | `+0.5310` / `+0.0966 ns` (`PASS`) | **`+0.7250` / `+0.0448 ns` (`PASS`)** |
| **Fast Corner STA (1.25V, 0C)** | `+0.6432` / `+0.0472 ns` (`PASS`) | `+0.6291` / `+0.0439 ns` (`PASS`) | **`+0.8286` / `+0.0035 ns` (`PASS`)** |
| **Total Power (`0.95V, 125C`)** | `230.31 uW` (`4.71 uW` leak) | `215.07 uW` (`4.50 uW` leak) | **`237.38 uW` (`4.38 uW` leak)** |
| **Clock Gating (`min_power`)** | None (`0` ICGs) | `1` ICG (`15/38` regs = `39.47%`) | `1` ICG + `4` CTS `CLKBUF`s |
| **Standard-Cell Area** | `377.99 um^2` (`184` cells) | `356.44 um^2` (`170` cells) | **`356.17 um^2` (`173` cells)** |
| **Core Area & Utilization** | — | — | **`391.02 um^2` (`91.09%`, 14 rows)** |
| **Total Chip Die Area** | — | — | **`565.22 um^2` (`23.95 x 23.60 um`)** |
| **Clock Tree Skew / Wirelength** | Ideal clock | Ideal clock | **`81.2 ps` skew / `1659 um` (`metal1`-`5`)** |
| **DRC / LVS / Zroute** | — | — | **`0` Hercules DRC / `0` LVS / `0` Route** |
| **Formality Equivalence** | `67/67` (`SUCCEEDED`) | `67/67` (`SUCCEEDED`) | **`67/67` (`SUCCEEDED`)** |
| **SDF Gate-Level Sim (VCS)** | `28/28` (`PASS`, pre-layout SDF) | `28/28` (`PASS`, pre-layout SDF) | **`28/28` (`PASS`, post-route SDF)** |

---

## 4. Quick Start (`Makefile`)

Place the extracted Nangate 45nm PDK (`standard_cell_libraries/NangateOpenCellLibrary_PDKv1_3_v2010_12`) next to the repository root (or set `export PDK_DIR=/path/to/NangateOpenCellLibrary_PDKv1_3_v2010_12`), then run from the project root:

```bash
make help           # List all targets
make sim_rtl        # Run RTL testbenches in QuestaSim
make verify_matlab  # Run MATLAB golden model & automated CSV comparison
make syn            # Part III: frequency sweep, max_freq, min_power, Formality, STA, GLS
make pnr_all        # Part IV: IC Compiler PnR (CORE_UTIL=0.88), SPEF STA, Formality, GLS
make summary        # Print consolidated verification & PPA summary
make all            # Run complete RTL-to-GDSII flow end-to-end
```

See [`syn/README.md`](syn/README.md) and [`pnr/README.md`](pnr/README.md) for detailed stage-by-stage tool instructions and report checklists.
