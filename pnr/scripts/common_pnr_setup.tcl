# ==============================================================================
# common_pnr_setup.tcl — Shared configuration for Part IV PnR & Signoff
# Project: 15-Bit Fixed-Frame Hamming (15,11) Packet Transceiver
# PDK    : Nangate 45nm Open Cell Library (PDKv1_3_v2010_12)
# ==============================================================================

set DESIGN_NAME "transceiver_top"

# Resolve paths relative to this script (pnr/scripts/common_pnr_setup.tcl)
set SCRIPT_DIR [file normalize [file dirname [info script]]]
set PNR_DIR    [file normalize [file join $SCRIPT_DIR ..]]
set PROJ_ROOT  [file normalize [file join $PNR_DIR ..]]
set SYN_DIR    [file join $PROJ_ROOT syn]

# Synthesized netlist mode from Part III: min_power (default) or max_freq
if {[info exists ::env(SYN_MODE)] && $::env(SYN_MODE) ne ""} {
    set SYN_MODE $::env(SYN_MODE)
} else {
    set SYN_MODE "min_power"
}

# Target floorplan core utilization (default 0.78 -> ~78%-83% achieved pre-filler utilization)
if {[info exists ::env(CORE_UTIL)] && $::env(CORE_UTIL) ne ""} {
    set CORE_UTIL $::env(CORE_UTIL)
} else {
    set CORE_UTIL "0.78"
}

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

# Front-end Liberty (.db) & gate-level Verilog
set NLDM_DIR      [file join $PDK_DIR lib Front_End Liberty NLDM]
set VERILOG_LIB   [file join $PDK_DIR lib Front_End Verilog NangateOpenCellLibrary.v]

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

# Fastest available corner for ICC hold fixing (prefer -40C low_temp if present)
if {[file exists $LIB_LOWTEMP_DB]} {
    set LIB_HOLD_DB   $LIB_LOWTEMP_DB
    set LIB_HOLD_NAME $LIB_LOWTEMP_NAME
    set OPCOND_HOLD   $OPCOND_LOWTEMP
} else {
    set LIB_HOLD_DB   $LIB_FAST_DB
    set LIB_HOLD_NAME $LIB_FAST_NAME
    set OPCOND_HOLD   $OPCOND_FAST
}

# Back-end physical PDK files (Milkyway, TLU+, GDS streamout, SPICE, Calibre)
set TECH_FILE         [file join $PDK_DIR tech techfile milkyway FreePDK45_10m.tf]
set MW_REF_LIB        [file join $PDK_DIR lib Back_End mdb]
set TLUP_MAX          [file join $PDK_DIR tech rcxt FreePDK45_10m_Cmax.tlup]
set TLUP_MIN          [file join $PDK_DIR tech rcxt FreePDK45_10m_Cmin.tlup]
set TLUP_MAP          [file join $PDK_DIR tech rcxt FreePDK45_10m.map]
set GDS_MAP           [file join $PDK_DIR tech strmout FreePDK45_10m_gdsout.map]
set STDCELL_SPI       [file join $PDK_DIR lib Back_End spice NangateOpenCellLibrary.spi]
set STDCELL_GDS       [file join $PDK_DIR lib Back_End gds NangateOpenCellLibrary.gds]
set CALIBRE_DRC_RUL   [file join $PDK_DIR tech runset calibre calibreDRC.rul]
set CALIBRE_LVS_RUL   [file join $PDK_DIR tech runset calibre calibreLVS.rul]
set CALIBRE_LAYER_INC [file join $PDK_DIR tech runset calibre layer.inc]

# Part III synthesis inputs
set SYN_NETLIST [file join $SYN_DIR netlist ${DESIGN_NAME}_${SYN_MODE}.v]
set SYN_SDC     [file join $SYN_DIR netlist ${DESIGN_NAME}_${SYN_MODE}.sdc]
set SYN_SVF     [file join $SYN_DIR netlist ${DESIGN_NAME}_${SYN_MODE}.svf]

# Ordered RTL files (for post-layout Formality RTL vs PnR netlist check)
set RTL_FILES [list \
    [file join $PROJ_ROOT TX parity_generator.v] \
    [file join $PROJ_ROOT TX tx_fsm.v] \
    [file join $PROJ_ROOT TX tx_top.v] \
    [file join $PROJ_ROOT RX parity_checker.v] \
    [file join $PROJ_ROOT RX rx_fsm.v] \
    [file join $PROJ_ROOT RX rx_top.v] \
    [file join $PROJ_ROOT top transceiver_top.v] \
]

# Design Milkyway library path
set MW_DESIGN_LIB [file join $PNR_DIR mw_${DESIGN_NAME}]

# Create standard output directories under pnr/
foreach dir_name {output reports logs calibre} {
    file mkdir [file join $PNR_DIR $dir_name]
}
