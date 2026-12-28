# ==============================================================================
# post_sta_corners.tcl — Post-Layout Multi-Corner STA with SPEF in PrimeTime
# Corners (auto-included when .db exists):
#   slow      : ss0p95v125c (.spef.max)
#   worst_low : ss0p95vn40c (.spef.max)
#   typical   : tt1p1v25c   (.spef.max)
#   fast      : ff1p25v0c   (.spef.min)
#   low_temp  : ff1p25vn40c (.spef.min)
# ==============================================================================

source [file join [file dirname [info script]] common_pnr_setup.tcl]

set PNR_NETLIST [file join $PNR_DIR output ${DESIGN_NAME}_pnr.v]
set PNR_SDC     [file join $PNR_DIR output ${DESIGN_NAME}_pnr.sdc]
set BASE_SPEF   [file join $PNR_DIR output ${DESIGN_NAME}.spef]

foreach f [list $PNR_NETLIST $PNR_SDC] {
    if {![file exists $f]} {
        puts "ERROR: Required post-layout file not found: $f"
        exit 1
    }
}

set CORNERS [list \
    [list "slow"    $LIB_SLOW_DB $LIB_SLOW_NAME $OPCOND_SLOW "max"] \
]
if {[file exists $LIB_WORSTLOW_DB]} {
    lappend CORNERS [list "worst_low" $LIB_WORSTLOW_DB $LIB_WORSTLOW_NAME $OPCOND_WORSTLOW "max"]
}
lappend CORNERS [list "typical" $LIB_TYP_DB  $LIB_TYP_NAME  $OPCOND_TYP  "max"]
lappend CORNERS [list "fast"    $LIB_FAST_DB $LIB_FAST_NAME $OPCOND_FAST "min"]
if {[file exists $LIB_LOWTEMP_DB]} {
    lappend CORNERS [list "low_temp" $LIB_LOWTEMP_DB $LIB_LOWTEMP_NAME $OPCOND_LOWTEMP "min"]
}

set RPT_DIR      [file join $PNR_DIR reports]
set SUMMARY_FILE [file join $RPT_DIR post_sta_corner_summary.txt]
set sfp [open $SUMMARY_FILE w]
set hdr [format "%-11s %-14s %-14s %-14s" "Corner" "SetupWNS(ns)" "HoldWNS(ns)" "Status"]
puts $hdr
puts [string repeat "-" 55]
puts $sfp $hdr
puts $sfp [string repeat "-" 55]

foreach corner_info $CORNERS {
    set cname    [lindex $corner_info 0]
    set db_path  [lindex $corner_info 1]
    set libname  [lindex $corner_info 2]
    set opcond   [lindex $corner_info 3]
    set spef_ext [lindex $corner_info 4]

    if {![file exists $db_path]} {
        puts "ERROR: Corner library not found: $db_path"
        close $sfp
        exit 1
    }

    set spef_file "${BASE_SPEF}.${spef_ext}"
    if {![file exists $spef_file]} {
        set spef_file $BASE_SPEF
    }
    if {![file exists $spef_file]} {
        puts "ERROR: SPEF file not found: $spef_file"
        close $sfp
        exit 1
    }

    remove_design -all
    set_app_var search_path [list . $PNR_DIR $NLDM_DIR]
    set_app_var link_path   [list * $db_path]

    read_verilog $PNR_NETLIST
    current_design $DESIGN_NAME
    link_design

    set_operating_conditions $opcond -library $libname
    read_sdc $PNR_SDC
    set_propagated_clock [all_clocks]

    read_parasitics -format SPEF $spef_file
    update_timing -full

    set con_rpt [file join $RPT_DIR post_sta_${cname}_constraints.rpt]
    report_annotated_parasitics \
        > [file join $RPT_DIR post_sta_${cname}_parasitics.rpt]
    report_timing -delay_type max -slack_lesser_than 100.0 -transition_time -nets -input_pins -capacitance -nosplit -max_paths 10 \
        > [file join $RPT_DIR post_sta_${cname}_setup.rpt]
    report_timing -delay_type min -slack_lesser_than 100.0 -transition_time -nets -input_pins -capacitance -nosplit -max_paths 10 \
        > [file join $RPT_DIR post_sta_${cname}_hold.rpt]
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
puts "Post-layout multi-corner STA summary written to $SUMMARY_FILE"
exit
