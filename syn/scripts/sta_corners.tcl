# ==============================================================================
# sta_corners.tcl — Multi-Corner Static Timing Analysis in Synopsys PrimeTime
# Corners (auto-included when .db exists):
#   slow      : NangateOpenCellLibrary_ss0p95v125c.db  (0.95V,  125C)
#   worst_low : NangateOpenCellLibrary_ss0p95vn40c.db  (0.95V,  -40C)
#   typical   : NangateOpenCellLibrary_tt1p1v25c.db    (1.10V,   25C)
#   fast      : NangateOpenCellLibrary_ff1p25v0c.db    (1.25V,    0C)
#   low_temp  : NangateOpenCellLibrary_ff1p25vn40c.db  (1.25V,  -40C)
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
]
if {[file exists $LIB_WORSTLOW_DB]} {
    lappend CORNERS [list "worst_low" $LIB_WORSTLOW_DB $LIB_WORSTLOW_NAME $OPCOND_WORSTLOW]
}
lappend CORNERS [list "typical" $LIB_TYP_DB  $LIB_TYP_NAME  $OPCOND_TYP]
lappend CORNERS [list "fast"    $LIB_FAST_DB $LIB_FAST_NAME $OPCOND_FAST]
if {[file exists $LIB_LOWTEMP_DB]} {
    lappend CORNERS [list "low_temp" $LIB_LOWTEMP_DB $LIB_LOWTEMP_NAME $OPCOND_LOWTEMP]
}

set SUMMARY_FILE [file join $RPT_DIR sta_corner_summary.txt]
set sfp [open $SUMMARY_FILE w]
set hdr [format "%-11s %-14s %-14s %-14s" "Corner" "SetupWNS(ns)" "HoldWNS(ns)" "Status"]
puts $hdr
puts [string repeat "-" 55]
puts $sfp $hdr
puts $sfp [string repeat "-" 55]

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

    set con_rpt [file join $RPT_DIR sta_${cname}_constraints.rpt]
    report_timing -delay_type max -slack_lesser_than 100.0 -transition_time -nets -input_pins -capacitance -nosplit -max_paths 10 \
        > [file join $RPT_DIR sta_${cname}_setup.rpt]
    report_timing -delay_type min -slack_lesser_than 100.0 -transition_time -nets -input_pins -capacitance -nosplit -max_paths 10 \
        > [file join $RPT_DIR sta_${cname}_hold.rpt]
    report_constraint -all_violators -nosplit > $con_rpt

    set setup_path [get_timing_paths -delay_type max -nworst 1]
    set hold_path  [get_timing_paths -delay_type min -nworst 1]
    set setup_wns  [get_attribute $setup_path slack]
    set hold_wns   [get_attribute $hold_path  slack]

    set has_constraint_viol 0
    if {[file exists $con_rpt]} {
        set cfp [open $con_rpt r]
        set cdata [read $cfp]
        close $cfp
        if {[string match "*VIOLATED*" $cdata]} {
            set has_constraint_viol 1
        }
    }

    set viols "PASS"
    if {($setup_wns ne "" && $setup_wns < 0.0) || ($hold_wns ne "" && $hold_wns < 0.0)} {
        set viols "VIOLATION"
    } elseif {$has_constraint_viol} {
        set viols "DRC_VIOL"
    }

    set line [format "%-11s %-14.4f %-14.4f %-14s" $cname $setup_wns $hold_wns $viols]
    puts $line
    puts $sfp $line
}

close $sfp
puts "Multi-corner STA summary written to $SUMMARY_FILE"
exit
