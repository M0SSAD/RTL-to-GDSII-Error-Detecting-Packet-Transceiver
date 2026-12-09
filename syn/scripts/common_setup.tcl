# ==============================================================================
# common_setup.tcl — Shared configuration for DC, Formality, and PrimeTime
# Project: 15-Bit Fixed-Frame Hamming (15,11) Packet Transceiver
# PDK    : Nangate 45nm Open Cell Library (PDKv1_3_v2010_12)
# ==============================================================================

set DESIGN_NAME "transceiver_top"

# Resolve paths relative to this script (syn/scripts/common_setup.tcl)
set SCRIPT_DIR [file normalize [file dirname [info script]]]
set SYN_DIR    [file normalize [file join $SCRIPT_DIR ..]]
set PROJ_ROOT  [file normalize [file join $SYN_DIR ..]]

# Allow overriding PDK_DIR via environment variable; otherwise expect it extracted
# next to the repo at ../../standard_cell_libraries/NangateOpenCellLibrary_PDKv1_3_v2010_12
if {[info exists ::env(PDK_DIR)] && $::env(PDK_DIR) ne ""} {
    set PDK_DIR [file normalize $::env(PDK_DIR)]
} else {
    set PDK_DIR [file normalize [file join $PROJ_ROOT .. standard_cell_libraries NangateOpenCellLibrary_PDKv1_3_v2010_12]]
}

set NLDM_DIR    [file join $PDK_DIR lib Front_End Liberty NLDM]
set VERILOG_LIB [file join $PDK_DIR lib Front_End Verilog NangateOpenCellLibrary.v]

# Corner .db files and exact Liberty library / operating condition names
set LIB_SLOW_DB   [file join $NLDM_DIR NangateOpenCellLibrary_ss0p95v125c.db]
set LIB_SLOW_NAME "NangateOpenCellLibrary_ss0p95v125c"
set OPCOND_SLOW   "slow"

set LIB_TYP_DB    [file join $NLDM_DIR NangateOpenCellLibrary_tt1p1v25c.db]
set LIB_TYP_NAME  "NangateOpenCellLibrary_tt1p1v25c"
set OPCOND_TYP    "typical"

set LIB_FAST_DB   [file join $NLDM_DIR NangateOpenCellLibrary_ff1p25v0c.db]
set LIB_FAST_NAME "NangateOpenCellLibrary_ff1p25v0c"
set OPCOND_FAST   "fast"

# Ordered bottom-up RTL file list
set RTL_FILES [list \
    [file join $PROJ_ROOT TX parity_generator.v] \
    [file join $PROJ_ROOT TX tx_fsm.v] \
    [file join $PROJ_ROOT TX tx_top.v] \
    [file join $PROJ_ROOT RX parity_checker.v] \
    [file join $PROJ_ROOT RX rx_fsm.v] \
    [file join $PROJ_ROOT RX rx_top.v] \
    [file join $PROJ_ROOT top transceiver_top.v] \
]

# Create standard output directories under syn/
foreach dir_name {work netlist sdf ddc reports logs} {
    file mkdir [file join $SYN_DIR $dir_name]
}
