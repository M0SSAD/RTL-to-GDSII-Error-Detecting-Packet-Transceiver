# ==============================================================================
# post_fm_verify.tcl — Post-Layout Formality Verification (RTL vs PnR Netlist)
# NOTE: Ensure VM network interface (eth0) is connected before running Formality.
# ==============================================================================

source [file join [file dirname [info script]] common_pnr_setup.tcl]

set RPT_DIR     [file join $PNR_DIR reports]
set PNR_NETLIST [file join $PNR_DIR output ${DESIGN_NAME}_pnr.v]

if {![file exists $PNR_NETLIST]} {
    puts "ERROR: Post-layout netlist not found: $PNR_NETLIST"
    exit 1
}

set synopsys_auto_setup true
if {[file exists $SYN_SVF]} {
    set_svf $SYN_SVF
}

# Reference design (golden RTL)
read_verilog -container r -libname WORK $RTL_FILES
set_top r:/WORK/$DESIGN_NAME

# Implementation design (post-layout routed netlist + Nangate 45nm .db)
read_db -technology_library [list $LIB_SLOW_DB]
read_verilog -container i -libname WORK $PNR_NETLIST
set_top i:/WORK/$DESIGN_NAME

# Match and verify
match
report_matched_points   > [file join $RPT_DIR post_fm_matched.rpt]
report_unmatched_points > [file join $RPT_DIR post_fm_unmatched.rpt]

set status [verify]
report_status         > [file join $RPT_DIR post_fm_status.rpt]
report_passing_points > [file join $RPT_DIR post_fm_passing_points.rpt]
report_failing_points > [file join $RPT_DIR post_fm_failing_points.rpt]

if {$status} {
    puts "POST-LAYOUT FORMALITY VERIFICATION SUCCEEDED"
} else {
    puts "POST-LAYOUT FORMALITY VERIFICATION FAILED - check $RPT_DIR/post_fm_failing_points.rpt"
    exit 1
}

exit
