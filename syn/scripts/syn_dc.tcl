# ==============================================================================
# syn_dc.tcl — Synopsys Design Compiler Synthesis Script
# Modes (via env SYN_MODE):
#   max_freq  (default) : High-speed synthesis (default CLK_PERIOD = 1.0 ns)
#   min_power           : Low-power synthesis with clock gating (default CLK_PERIOD = 10.0 ns)
# ==============================================================================

source [file join [file dirname [info script]] common_setup.tcl]

if {[info exists ::env(SYN_MODE)] && $::env(SYN_MODE) ne ""} {
    set SYN_MODE $::env(SYN_MODE)
} else {
    set SYN_MODE "max_freq"
}

if {$SYN_MODE ne "max_freq" && $SYN_MODE ne "min_power"} {
    puts "ERROR: Invalid SYN_MODE '$SYN_MODE'. Expected 'max_freq' or 'min_power'."
    exit 1
}

if {[info exists ::env(CLK_PERIOD)] && $::env(CLK_PERIOD) ne ""} {
    set CLK_PERIOD $::env(CLK_PERIOD)
} else {
    if {$SYN_MODE eq "max_freq"} {
        set CLK_PERIOD 1.0
    } else {
        set CLK_PERIOD 10.0
    }
}

set RPT_DIR [file join $SYN_DIR reports $SYN_MODE]
file mkdir $RPT_DIR

puts "=================================================================="
puts " Running Design Compiler Synthesis"
puts "   DESIGN_NAME : $DESIGN_NAME"
puts "   SYN_MODE    : $SYN_MODE"
puts "   CLK_PERIOD  : $CLK_PERIOD ns"
puts "   PDK_DIR     : $PDK_DIR"
puts "=================================================================="

# Check that library .db files exist
foreach db_path [list $LIB_SLOW_DB $LIB_HOLD_DB] {
    if {![file exists $db_path]} {
        puts "ERROR: Library file not found: $db_path"
        puts "Extract standard_cell_libraries.tar or set PDK_DIR correctly."
        exit 1
    }
}

puts "   HOLD CORNER : $OPCOND_HOLD ($LIB_HOLD_NAME)"

# Library setup
set_app_var search_path    [list . $SYN_DIR $PROJ_ROOT $NLDM_DIR]
set_app_var target_library [list $LIB_SLOW_DB]
set_app_var link_library   [list * $LIB_SLOW_DB $LIB_HOLD_DB dw_foundation.sldb]
set_min_library $LIB_SLOW_DB -min_version $LIB_HOLD_DB

define_design_lib WORK -path [file join $SYN_DIR work $SYN_MODE]

# Formality guidance file
set_svf [file join $SYN_DIR netlist ${DESIGN_NAME}_${SYN_MODE}.svf]

# Read and elaborate RTL
analyze -format verilog $RTL_FILES
elaborate $DESIGN_NAME
current_design $DESIGN_NAME
link
uniquify

# Pre-compile lint check
check_design > [file join $RPT_DIR check_design.rpt]

# Avoid CLKGATETST_X8 whose slow-corner min low pulse width (0.833 ns) exceeds
# 0.5 * 1.45 ns (0.725 ns); X1/X2/X4 and CLKGATE_X1..X8 are all <= 0.618 ns.
if {[sizeof_collection [get_lib_cells -quiet */CLKGATETST_X8]] > 0} {
    set_dont_use [get_lib_cells */CLKGATETST_X8]
}

# Multi-corner operating conditions for setup (slow) and hold (fastest available)
set_operating_conditions \
    -max $OPCOND_SLOW -max_library $LIB_SLOW_NAME \
    -min $OPCOND_HOLD -min_library $LIB_HOLD_NAME

# Apply timing and environmental constraints
source [file join $SYN_DIR scripts constraints.sdc]
set_fix_hold [get_clocks clk]

# Compile strategy
if {$SYN_MODE eq "max_freq"} {
    compile_ultra -no_autoungroup
} else {
    set_max_dynamic_power 0
    set_max_leakage_power 0
    set_clock_gating_style \
        -minimum_bitwidth 4 \
        -positive_edge_logic {integrated} \
        -control_point before
    compile_ultra -gate_clock -no_autoungroup
    compile_ultra -incremental
}

# Sanitize netlist names for Verilog / GLS / PnR / Formality
change_names -rules verilog -hierarchy

# Write outputs
write -format verilog -hierarchy -output [file join $SYN_DIR netlist ${DESIGN_NAME}_${SYN_MODE}.v]
write_sdf -version 2.1                   [file join $SYN_DIR sdf     ${DESIGN_NAME}_${SYN_MODE}.sdf]
write_sdc -nosplit                       [file join $SYN_DIR netlist ${DESIGN_NAME}_${SYN_MODE}.sdc]
write -format ddc     -hierarchy -output [file join $SYN_DIR ddc     ${DESIGN_NAME}_${SYN_MODE}.ddc]
set_svf -off

# Generate reports
report_timing -delay_type max -slack_lesser_than 100.0 -transition_time -nets -input_pins -capacitance -nosplit -max_paths 10 \
    > [file join $RPT_DIR timing_setup.rpt]
report_timing -delay_type min -slack_lesser_than 100.0 -transition_time -nets -input_pins -capacitance -nosplit -max_paths 10 \
    > [file join $RPT_DIR timing_hold.rpt]
report_qor                       > [file join $RPT_DIR qor.rpt]
report_area -hierarchy -nosplit  > [file join $RPT_DIR area.rpt]
report_power -hierarchy -nosplit > [file join $RPT_DIR power.rpt]
report_constraint -all_violators -nosplit > [file join $RPT_DIR constraints.rpt]
report_resources -nosplit        > [file join $RPT_DIR resources.rpt]

if {$SYN_MODE eq "min_power"} {
    report_clock_gating -nosplit > [file join $RPT_DIR clock_gating.rpt]
}

puts "Synthesis complete ($SYN_MODE). Reports written to $RPT_DIR"
exit
