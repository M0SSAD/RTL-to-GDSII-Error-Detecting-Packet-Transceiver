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

# Resolve PDK_DIR: env override -> sibling standard_cell_libraries -> /home/standard_cell_libraries
set LOCAL_PDK_DIR [file normalize [file join $PROJ_ROOT .. standard_cell_libraries NangateOpenCellLibrary_PDKv1_3_v2010_12]]
set VM_PDK_DIR    "/home/standard_cell_libraries/NangateOpenCellLibrary_PDKv1_3_v2010_12"

if {[info exists ::env(PDK_DIR)] && $::env(PDK_DIR) ne ""} {
    set PDK_DIR [file normalize $::env(PDK_DIR)]
} elseif {[file exists $LOCAL_PDK_DIR]} {
    set PDK_DIR $LOCAL_PDK_DIR
} else {
    set PDK_DIR $VM_PDK_DIR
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

set LIB_WORSTLOW_DB   [file join $NLDM_DIR NangateOpenCellLibrary_ss0p95vn40c.db]
set LIB_WORSTLOW_NAME "NangateOpenCellLibrary_ss0p95vn40c"
set OPCOND_WORSTLOW   "worst_low"

set LIB_LOWTEMP_DB   [file join $NLDM_DIR NangateOpenCellLibrary_ff1p25vn40c.db]
set LIB_LOWTEMP_NAME "NangateOpenCellLibrary_ff1p25vn40c"
set OPCOND_LOWTEMP   "low_temp"

# Fastest available corner for DC/ICC hold fixing (prefer -40C low_temp if present)
if {[file exists $LIB_LOWTEMP_DB]} {
    set LIB_HOLD_DB   $LIB_LOWTEMP_DB
    set LIB_HOLD_NAME $LIB_LOWTEMP_NAME
    set OPCOND_HOLD   $OPCOND_LOWTEMP
} else {
    set LIB_HOLD_DB   $LIB_FAST_DB
    set LIB_HOLD_NAME $LIB_FAST_NAME
    set OPCOND_HOLD   $OPCOND_FAST
}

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
