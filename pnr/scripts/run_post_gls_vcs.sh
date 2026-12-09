#!/usr/bin/env bash
# ==============================================================================
# run_post_gls_vcs.sh — Post-Layout Gate-Level Simulation with Post-Route SDF
# Uses Synopsys VCS H-2013.06 (32-bit linux) if present on the VM.
# Run from: RTL-to-GDSII-Error-Detecting-Packet-Transceiver/pnr/
# ==============================================================================
set -euo pipefail

if [[ -d "/usr/synopsys/H-2013.06/bin" ]]; then
    export VCS_HOME="/usr/synopsys/H-2013.06"
    export PATH="${VCS_HOME}/bin:${PATH}"
fi

PDK_DIR="${PDK_DIR:-../../standard_cell_libraries/NangateOpenCellLibrary_PDKv1_3_v2010_12}"
if [[ ! -d "${PDK_DIR}" && -d "/home/standard_cell_libraries/NangateOpenCellLibrary_PDKv1_3_v2010_12" ]]; then
    PDK_DIR="/home/standard_cell_libraries/NangateOpenCellLibrary_PDKv1_3_v2010_12"
fi

VERILOG_LIB="${PDK_DIR}/lib/Front_End/Verilog/NangateOpenCellLibrary.v"
NETLIST="output/transceiver_top_pnr.v"
SDF_FILE="output/transceiver_top_pnr.sdf"
TB_FILE="../tb/gls_tb.v"

mkdir -p logs tb

vcs -sverilog +v2k -timescale=1ns/1ps \
    +neg_tchk -negdelay \
    -sdf "max:gls_tb.u_dut:${SDF_FILE}" \
    +sdfverbose \
    "${VERILOG_LIB}" "${NETLIST}" "${TB_FILE}" \
    -o "logs/simv_post_gls" \
    -l "logs/post_gls_compile.log"

"./logs/simv_post_gls" -l "logs/post_gls_sim.log"
