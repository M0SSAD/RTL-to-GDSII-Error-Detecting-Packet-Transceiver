# ==============================================================================
# run_gls.do — QuestaSim Gate-Level Simulation with SDF Back-Annotation
# Run from RTL-to-GDSII-Error-Detecting-Packet-Transceiver/syn/:
#   vsim -c -do scripts/run_gls.do
# Optional environment variables:
#   SYN_MODE : max_freq (default) or min_power
#   PDK_DIR  : path to NangateOpenCellLibrary_PDKv1_3_v2010_12
# ==============================================================================

if {[info exists ::env(SYN_MODE)] && $::env(SYN_MODE) ne ""} {
    set SYN_MODE $::env(SYN_MODE)
} else {
    set SYN_MODE "max_freq"
}

if {[info exists ::env(PDK_DIR)] && $::env(PDK_DIR) ne ""} {
    set PDK_DIR $::env(PDK_DIR)
} else {
    set PDK_DIR "../../standard_cell_libraries/NangateOpenCellLibrary_PDKv1_3_v2010_12"
}

set VERILOG_LIB "$PDK_DIR/lib/Front_End/Verilog/NangateOpenCellLibrary.v"
set NETLIST     "netlist/transceiver_top_${SYN_MODE}.v"
set SDF_FILE    "sdf/transceiver_top_${SYN_MODE}.sdf"
set TB_FILE     "../tb/gls_tb.v"

file mkdir logs
file mkdir tb

vlib work_gls
vmap work work_gls

vlog -work work_gls $VERILOG_LIB $NETLIST $TB_FILE

vsim -c -work work_gls \
    -sdfmax /gls_tb/u_dut=$SDF_FILE \
    gls_tb \
    -wlf logs/gls_${SYN_MODE}.wlf \
    -do "log -r /*; run -all; quit -f"
