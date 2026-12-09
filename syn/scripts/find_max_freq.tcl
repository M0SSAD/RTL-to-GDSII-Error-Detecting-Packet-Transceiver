# ==============================================================================
# find_max_freq.tcl — Automated Clock Period Sweep in Design Compiler
# Sweeps candidate clock periods to find achievable f_max under slow corner.
# Output: syn/reports/max_freq_sweep.txt
# ==============================================================================

source [file join [file dirname [info script]] common_setup.tcl]

foreach db_path [list $LIB_SLOW_DB $LIB_FAST_DB] {
    if {![file exists $db_path]} {
        puts "ERROR: Library file not found: $db_path"
        exit 1
    }
}

set_app_var search_path    [list . $SYN_DIR $PROJ_ROOT $NLDM_DIR]
set_app_var target_library [list $LIB_SLOW_DB]
set_app_var link_library   [list * $LIB_SLOW_DB $LIB_FAST_DB dw_foundation.sldb]
set_min_library $LIB_SLOW_DB -min_version $LIB_FAST_DB

define_design_lib WORK -path [file join $SYN_DIR work sweep]

set PERIOD_LIST {1.50 1.45 1.40 1.35 1.30 1.25 1.20}
set SWEEP_RPT   [file join $SYN_DIR reports max_freq_sweep.txt]
set fp [open $SWEEP_RPT w]

set header [format "%-10s %-12s %-12s %-12s %-12s %-14s" \
    "Period(ns)" "Target(MHz)" "SetupWNS(ns)" "EffPeriod" "Fmax(MHz)" "Area(um^2)"]
puts $header
puts [string repeat "-" 76]
puts $fp $header
puts $fp [string repeat "-" 76]

foreach p $PERIOD_LIST {
    remove_design -all
    analyze -format verilog $RTL_FILES
    elaborate $DESIGN_NAME
    current_design $DESIGN_NAME
    link
    uniquify

    set_operating_conditions \
        -max $OPCOND_SLOW -max_library $LIB_SLOW_NAME \
        -min $OPCOND_FAST -min_library $LIB_FAST_NAME

    set CLK_PERIOD $p
    source [file join $SYN_DIR scripts constraints.sdc]
    set_fix_hold [get_clocks clk]

    compile_ultra -no_autoungroup

    set max_path [get_timing_paths -delay_type max -nworst 1]
    set wns [get_attribute $max_path slack]
    if {$wns eq "" || $wns eq "INFINITY"} {
        set wns 0.0
    }
    set eff_period [expr {$p - $wns}]
    set fmax_mhz   [expr {1000.0 / $eff_period}]
    set target_mhz [expr {1000.0 / $p}]
    set total_area 0.0; foreach_in_collection c [get_cells -hierarchical -filter "is_hierarchical == false"] { set a [get_attribute $c area]; if {$a ne ""} { set total_area [expr {$total_area + $a}] } }

    set line [format "%-10.3f %-12.2f %-12.4f %-12.4f %-12.2f %-14.2f" \
        $p $target_mhz $wns $eff_period $fmax_mhz $total_area]
    puts $line
    puts $fp $line
}

close $fp
puts "Frequency sweep summary written to $SWEEP_RPT"
exit
