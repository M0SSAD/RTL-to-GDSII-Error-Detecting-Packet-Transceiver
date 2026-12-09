# ==============================================================================
# sta_corners.tcl — Multi-Corner Static Timing Analysis in Synopsys PrimeTime
# Corners:
#   slow    : NangateOpenCellLibrary_ss0p95v125c.db (0.95V, 125C)
#   typical : NangateOpenCellLibrary_tt1p1v25c.db   (1.10V,  25C)
#   fast    : NangateOpenCellLibrary_ff1p25v0c.db   (1.25V,   0C)
# ==============================================================================

source [file join [file dirname [info script]] common_setup.tcl]

if {[info exists ::env(SYN_MODE)] && $::env(SYN_MODE) ne ""} {
    set SYN_MODE $::env(SYN_MODE)
} else {
    set SYN_MODE "max_freq"
}

set RPT_DIR [file join $SYN_DIR reports $SYN_MODE]
file mkdir $RPT_DIR

set NETLIST  [file join $SYN_DIR netlist ${DESIGN_NAME}_${SYN_MODE}.v]
set SDC_FILE [file join $SYN_DIR netlist ${DESIGN_NAME}_${SYN_MODE}.sdc]

if {![file exists $NETLIST]} {
    puts "ERROR: Netlist not found: $NETLIST"
    exit 1
}
if {![file exists $SDC_FILE]} {
    puts "ERROR: SDC file not found: $SDC_FILE"
    exit 1
}

set CORNERS [list \
    [list "slow"    $LIB_SLOW_DB $LIB_SLOW_NAME $OPCOND_SLOW] \
    [list "typical" $LIB_TYP_DB  $LIB_TYP_NAME  $OPCOND_TYP] \
    [list "fast"    $LIB_FAST_DB $LIB_FAST_NAME $OPCOND_FAST] \
]

set SUMMARY_FILE [file join $RPT_DIR sta_corner_summary.txt]
set sfp [open $SUMMARY_FILE w]
set hdr [format "%-10s %-14s %-14s %-14s" "Corner" "SetupWNS(ns)" "HoldWNS(ns)" "Violations"]
puts $hdr
puts [string repeat "-" 54]
puts $sfp $hdr
puts $sfp [string repeat "-" 54]

foreach corner_info $CORNERS {
    set cname   [lindex $corner_info 0]
    set db_path [lindex $corner_info 1]
    set libname [lindex $corner_info 2]
    set opcond  [lindex $corner_info 3]

    if {![file exists $db_path]} {
        puts "ERROR: Corner library not found: $db_path"
        close $sfp
        exit 1
    }

    remove_design -all
    set_app_var search_path [list . $SYN_DIR $NLDM_DIR]
    set_app_var link_path   [list * $db_path]

    read_verilog $NETLIST
    current_design $DESIGN_NAME
    link_design

    set_operating_conditions $opcond -library $libname
    read_sdc $SDC_FILE
    update_timing -full

    report_timing -delay_type max -transition_time -nets -input_pins -capacitance -nosplit -max_paths 10 \
        > [file join $RPT_DIR sta_${cname}_setup.rpt]
    report_timing -delay_type min -transition_time -nets -input_pins -capacitance -nosplit -max_paths 10 \
        > [file join $RPT_DIR sta_${cname}_hold.rpt]
    report_constraint -all_violators -nosplit \
        > [file join $RPT_DIR sta_${cname}_constraints.rpt]

    set setup_path [get_timing_paths -delay_type max -nworst 1]
    set hold_path  [get_timing_paths -delay_type min -nworst 1]
    set setup_wns  [get_attribute $setup_path slack]
    set hold_wns   [get_attribute $hold_path  slack]

    set viols "PASS"
    if {($setup_wns ne "" && $setup_wns < 0.0) || ($hold_wns ne "" && $hold_wns < 0.0)} {
        set viols "VIOLATION"
    }

    set line [format "%-10s %-14.4f %-14.4f %-14s" $cname $setup_wns $hold_wns $viols]
    puts $line
    puts $sfp $line
}

close $sfp
puts "Multi-corner STA summary written to $SUMMARY_FILE"
exit
