#!/usr/bin/env bash
# ==============================================================================
# run_gls_vcs.sh — Synopsys VCS At-Speed GLS (BOTH max and min SDF corners)
# Uses Synopsys VCS H-2013.06 (32-bit linux) if present on the VM.
# Run from: RTL-to-GDSII-Error-Detecting-Packet-Transceiver/syn/
# ==============================================================================
set -euo pipefail

if [[ -d "/usr/synopsys/H-2013.06/bin" ]]; then
    export VCS_HOME="/usr/synopsys/H-2013.06"
    export PATH="${VCS_HOME}/bin:${PATH}"
fi

SYN_MODE="${SYN_MODE:-max_freq}"
CLK_PERIOD="${CLK_PERIOD:-1.45}"
PDK_DIR="${PDK_DIR:-../../standard_cell_libraries/NangateOpenCellLibrary_PDKv1_3_v2010_12}"
if [[ ! -d "${PDK_DIR}" && -d "/home/standard_cell_libraries/NangateOpenCellLibrary_PDKv1_3_v2010_12" ]]; then
    PDK_DIR="/home/standard_cell_libraries/NangateOpenCellLibrary_PDKv1_3_v2010_12"
fi

VERILOG_LIB="${PDK_DIR}/lib/Front_End/Verilog/NangateOpenCellLibrary.v"
NETLIST="netlist/transceiver_top_${SYN_MODE}.v"
SDF_FILE="sdf/transceiver_top_${SYN_MODE}.sdf"
TB_FILE="../tb/gls_tb.v"

mkdir -p logs tb

for SDF_CORNER in max min; do
    echo "=================================================================="
    echo " Pre-Layout VCS GLS (${SYN_MODE}, SDF=${SDF_CORNER}, CLK_PERIOD=${CLK_PERIOD} ns)"
    echo "=================================================================="
    SIMV="logs/simv_gls_${SYN_MODE}_${SDF_CORNER}"
    CLOG="logs/gls_compile_${SYN_MODE}_${SDF_CORNER}.log"
    SLOG="logs/gls_sim_${SYN_MODE}_${SDF_CORNER}.log"

    vcs -sverilog +v2k -timescale=1ns/1ps \
        +neg_tchk -negdelay \
        +define+CLK_PERIOD="${CLK_PERIOD}" \
        -sdf "${SDF_CORNER}:gls_tb.u_dut:${SDF_FILE}" \
        +sdfverbose \
        "${VERILOG_LIB}" "${NETLIST}" "${TB_FILE}" \
        -o "${SIMV}" \
        -l "${CLOG}"

    "./${SIMV}" -l "${SLOG}"

    if ! grep -q "GLS TB: PASS=28 FAIL=0" "${SLOG}"; then
        echo "ERROR: GLS functional check failed in ${SLOG}"
        exit 1
    fi
    if grep -E "Timing violation|\\\$setup|\\\$hold|\\\$width|\\\$recrem|\\\$recovery|\\\$removal" "${SLOG}" >/dev/null 2>&1; then
        echo "ERROR: Timing check violation detected in ${SLOG}"
        grep -E "Timing violation|\\\$setup|\\\$hold|\\\$width|\\\$recrem|\\\$recovery|\\\$removal" "${SLOG}" | head -n 20
        exit 1
    fi
    echo "PASS: ${SLOG} (28/28, 0 timing violations)"
done

cp -f "logs/gls_sim_${SYN_MODE}_max.log" "logs/gls_sim_${SYN_MODE}.log"
cp -f "logs/gls_compile_${SYN_MODE}_max.log" "logs/gls_compile_${SYN_MODE}.log"
