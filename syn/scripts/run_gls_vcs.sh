#!/usr/bin/env bash
# ==============================================================================
# run_gls_vcs.sh — Synopsys VCS Gate-Level Simulation with SDF Back-Annotation
# Run from RTL-to-GDSII-Error-Detecting-Packet-Transceiver/syn/
# ==============================================================================
set -euo pipefail

SYN_MODE="${SYN_MODE:-max_freq}"
PDK_DIR="${PDK_DIR:-../../standard_cell_libraries/NangateOpenCellLibrary_PDKv1_3_v2010_12}"

VERILOG_LIB="${PDK_DIR}/lib/Front_End/Verilog/NangateOpenCellLibrary.v"
NETLIST="netlist/transceiver_top_${SYN_MODE}.v"
SDF_FILE="sdf/transceiver_top_${SYN_MODE}.sdf"
TB_FILE="../tb/gls_tb.v"

mkdir -p logs

vcs -sverilog +v2k -timescale=1ns/1ps \
    +neg_tchk -negdelay \
    -sdf "max:gls_tb.u_dut:${SDF_FILE}" \
    +sdfverbose \
    "${VERILOG_LIB}" "${NETLIST}" "${TB_FILE}" \
    -o "logs/simv_gls_${SYN_MODE}" \
    -l "logs/gls_compile_${SYN_MODE}.log"

"./logs/simv_gls_${SYN_MODE}" -l "logs/gls_sim_${SYN_MODE}.log"
