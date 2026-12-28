#!/usr/bin/env bash
# ==============================================================================
# run_post_gls_vcs.sh — Post-Layout At-Speed GLS (BOTH max and min SDF corners)
# Uses Synopsys VCS H-2013.06 (32-bit linux) if present on the VM.
# Run from: RTL-to-GDSII-Error-Detecting-Packet-Transceiver/pnr/
# ==============================================================================
set -euo pipefail

if [[ -d "/usr/synopsys/H-2013.06/bin" ]]; then
    export VCS_HOME="/usr/synopsys/H-2013.06"
    export PATH="${VCS_HOME}/bin:${PATH}"
fi

CLK_PERIOD="${CLK_PERIOD:-1.45}"
PDK_DIR="${PDK_DIR:-../../standard_cell_libraries/NangateOpenCellLibrary_PDKv1_3_v2010_12}"
if [[ ! -d "${PDK_DIR}" && -d "/home/standard_cell_libraries/NangateOpenCellLibrary_PDKv1_3_v2010_12" ]]; then
    PDK_DIR="/home/standard_cell_libraries/NangateOpenCellLibrary_PDKv1_3_v2010_12"
fi

VERILOG_LIB="${PDK_DIR}/lib/Front_End/Verilog/NangateOpenCellLibrary.v"
NETLIST="output/transceiver_top_pnr.v"
SDF_FILE="output/transceiver_top_pnr.sdf"
TB_FILE="../tb/gls_tb.v"

mkdir -p logs tb

for SDF_CORNER in max min; do
    echo "=================================================================="
    echo " Post-Layout VCS GLS (SDF=${SDF_CORNER}, CLK_PERIOD=${CLK_PERIOD} ns)"
    echo "=================================================================="
    SIMV="logs/simv_post_gls_${SDF_CORNER}"
    CLOG="logs/post_gls_compile_${SDF_CORNER}.log"
    SLOG="logs/post_gls_sim_${SDF_CORNER}.log"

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
        echo "ERROR: Post-layout GLS functional check failed in ${SLOG}"
        exit 1
    fi
    if grep -E "Timing violation|\\\$setup|\\\$hold|\\\$width|\\\$recrem|\\\$recovery|\\\$removal" "${SLOG}" >/dev/null 2>&1; then
        echo "ERROR: Post-layout timing check violation detected in ${SLOG}"
        grep -E "Timing violation|\\\$setup|\\\$hold|\\\$width|\\\$recrem|\\\$recovery|\\\$removal" "${SLOG}" | head -n 20
        exit 1
    fi
    echo "PASS: ${SLOG} (28/28, 0 timing violations)"
done

cp -f "logs/post_gls_sim_max.log" "logs/post_gls_sim.log"
cp -f "logs/post_gls_compile_max.log" "logs/post_gls_compile.log"
