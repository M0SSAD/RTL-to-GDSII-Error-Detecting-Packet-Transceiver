# ==============================================================================
# pnr_icc.tcl — Synopsys IC Compiler Placement & Routing Flow (Part IV)
# Stages:
#   01_imported -> 02_floorplan -> 03_powerplan -> 04_placed -> 05_cts -> 06_routed
# Outputs:
#   output/transceiver_top_{pnr,lvs}.v, .sdf, .sdc, .spef, .def, .gds
#   reports/*.rpt
# ==============================================================================

source [file join [file dirname [info script]] common_pnr_setup.tcl]

puts "=================================================================="
puts " Running IC Compiler Placement & Routing"
puts "   DESIGN_NAME : $DESIGN_NAME"
puts "   SYN_MODE    : $SYN_MODE"
puts "   CORE_UTIL   : $CORE_UTIL"
puts "   PDK_DIR     : $PDK_DIR"
puts "   SYN_NETLIST : $SYN_NETLIST"
puts "=================================================================="

# Verify required inputs exist before starting
foreach req_file [list $LIB_SLOW_DB $LIB_HOLD_DB $TECH_FILE $MW_REF_LIB $TLUP_MAX $TLUP_MIN $TLUP_MAP $GDS_MAP $SYN_NETLIST $SYN_SDC] {
    if {![file exists $req_file]} {
        puts "ERROR: Required file/directory not found: $req_file"
        exit 1
    }
}

puts "   HOLD CORNER : $OPCOND_HOLD ($LIB_HOLD_NAME)"

# Remove stale lock file on reference Milkyway library if writable, and clean old design lib
catch {file delete -force [file join $MW_REF_LIB .lock]}
if {[file exists $MW_DESIGN_LIB]} {
    file delete -force $MW_DESIGN_LIB
}

# Library setup
set_app_var search_path    [list . $PNR_DIR $SYN_DIR $NLDM_DIR]
set_app_var target_library [list $LIB_SLOW_DB]
set_app_var link_library   [list * $LIB_SLOW_DB $LIB_HOLD_DB]
set_min_library $LIB_SLOW_DB -min_version $LIB_HOLD_DB

# Create & open Milkyway design library
create_mw_lib \
    -technology $TECH_FILE \
    -mw_reference_library [list $MW_REF_LIB] \
    $MW_DESIGN_LIB
open_mw_lib $MW_DESIGN_LIB

# Load TLU+ parasitic RC models
set_tlu_plus_files \
    -max_tluplus  $TLUP_MAX \
    -min_tluplus  $TLUP_MIN \
    -tech2itf_map $TLUP_MAP
check_tlu_plus_files > [file join $PNR_DIR reports check_tluplus.rpt]

# ------------------------------------------------------------------------------
# 1. Design Import & Constraints
# ------------------------------------------------------------------------------
import_designs $SYN_NETLIST -format verilog -top $DESIGN_NAME -cel $DESIGN_NAME
read_sdc $SYN_SDC

# Avoid CLKGATETST_X8 whose slow-corner min low pulse width (0.833 ns) exceeds
# 0.5 * 1.45 ns (0.725 ns); X1/X2/X4 and CLKGATE_X1..X8 are all <= 0.618 ns.
if {[sizeof_collection [get_lib_cells -quiet */CLKGATETST_X8]] > 0} {
    set_dont_use [get_lib_cells */CLKGATETST_X8]
}

set_operating_conditions \
    -max $OPCOND_SLOW -max_library $LIB_SLOW_NAME \
    -min $OPCOND_HOLD -min_library $LIB_HOLD_NAME

derive_pg_connection -power_net VDD -power_pin VDD -ground_net VSS -ground_pin VSS -create_ports top
derive_pg_connection -power_net VDD -ground_net VSS -tie

save_mw_cel -as 01_imported

# ------------------------------------------------------------------------------
# 2. Floorplan (Minimize Area & Maximize Utilization)
# ------------------------------------------------------------------------------
create_floorplan \
    -control_type aspect_ratio \
    -core_aspect_ratio 1.0 \
    -core_utilization $CORE_UTIL \
    -left_io2core   2.0 \
    -bottom_io2core 2.0 \
    -right_io2core  2.0 \
    -top_io2core    2.0 \
    -start_first_row

save_mw_cel -as 02_floorplan

# ------------------------------------------------------------------------------
# 3. Power Planning (Rings, Centered Straps, Standard-Cell Rails)
# ------------------------------------------------------------------------------
derive_pg_connection -power_net VDD -power_pin VDD -ground_net VSS -ground_pin VSS
derive_pg_connection -power_net VDD -ground_net VSS -tie

set_preroute_drc_strategy -min_layer metal1 -max_layer metal4

create_rectangular_rings \
    -nets {VDD VSS} \
    -left_segment_layer   metal4 -left_segment_width   0.25 \
    -right_segment_layer  metal4 -right_segment_width  0.25 \
    -bottom_segment_layer metal3 -bottom_segment_width 0.25 \
    -top_segment_layer    metal3 -top_segment_width    0.25 \
    -left_offset   0.40 \
    -right_offset  0.40 \
    -bottom_offset 0.40 \
    -top_offset    0.40

# Compute core horizontal midpoint dynamically for centered VDD/VSS strap pair
set core_bbox [get_attribute [get_core_areas] bbox]
if {[llength $core_bbox] == 1} {
    set core_bbox [lindex $core_bbox 0]
}
set llx [lindex [lindex $core_bbox 0] 0]
set urx [lindex [lindex $core_bbox 1] 0]
set mid_x [expr {($llx + $urx) / 2.0 - 0.35}]

create_power_straps \
    -direction vertical \
    -nets {VDD VSS} \
    -layer metal4 \
    -width 0.25 \
    -configure groups_and_step \
    -num_groups 1 \
    -step 10.0 \
    -start_at $mid_x \
    -extend_low_ends to_first_target \
    -extend_high_ends to_first_target

preroute_standard_cells \
    -nets {VDD VSS} \
    -connect horizontal \
    -fill_empty_rows \
    -port_filter_mode off \
    -cell_master_filter_mode off \
    -cell_instance_filter_mode off \
    -voltage_area_filter_mode off

save_mw_cel -as 03_powerplan

# ------------------------------------------------------------------------------
# 4. Placement & Pre-CTS Optimization
# ------------------------------------------------------------------------------
set_ignored_layers -max_routing_layer metal6
set_fix_hold [all_clocks]
# Add +25 ps setup & +35 ps hold guardband over signoff SDC (0.15 / 0.05 ns) during opt
set_clock_uncertainty -setup 0.175 [get_clocks clk]
set_clock_uncertainty -hold  0.085 [get_clocks clk]

place_opt -effort high -congestion

derive_pg_connection -power_net VDD -power_pin VDD -ground_net VSS -ground_pin VSS
derive_pg_connection -power_net VDD -ground_net VSS -tie
save_mw_cel -as 04_placed

# ------------------------------------------------------------------------------
# 5. Clock Tree Synthesis (CTS) & Hold Fixing
# ------------------------------------------------------------------------------
set_clock_tree_options -target_skew 0.03 -max_fanout 12 -max_transition 0.20
set_clock_tree_references -references {CLKBUF_X1 CLKBUF_X2 CLKBUF_X3}

clock_opt -fix_hold_all_clocks -no_clock_route
set_propagated_clock [all_clocks]

derive_pg_connection -power_net VDD -power_pin VDD -ground_net VSS -ground_pin VSS
derive_pg_connection -power_net VDD -ground_net VSS -tie
save_mw_cel -as 05_cts

# ------------------------------------------------------------------------------
# 6. Routing, Post-Route Optimization & Filler Cell Insertion
# ------------------------------------------------------------------------------
route_zrt_group -all_clock_nets
route_zrt_auto
route_opt -incremental
psynopt -only_hold_time -congestion
catch {focal_opt -hold_endpoints all}
catch {focal_opt -setup_endpoints all}
route_zrt_detail -incremental true

report_placement_utilization -verbose > [file join $PNR_DIR reports placement_utilization_pre_filler.rpt]

insert_stdcell_filler \
    -cell_without_metal {FILLCELL_X32 FILLCELL_X16 FILLCELL_X8 FILLCELL_X4 FILLCELL_X2 FILLCELL_X1} \
    -connect_to_power VDD \
    -connect_to_ground VSS

derive_pg_connection -power_net VDD -power_pin VDD -ground_net VSS -ground_pin VSS
derive_pg_connection -power_net VDD -ground_net VSS -tie

route_zrt_detail -incremental true

# Restore signoff setup/hold uncertainty before exporting SDF/SDC and final reports
set_clock_uncertainty -setup 0.15 [get_clocks clk]
set_clock_uncertainty -hold  0.05 [get_clocks clk]

save_mw_cel -as 06_routed
save_mw_cel

# ------------------------------------------------------------------------------
# 7. In-Tool Physical Verification (Route / DRC / LVS / PG)
# ------------------------------------------------------------------------------
verify_zrt_route              > [file join $PNR_DIR reports icc_verify_zrt_route.rpt]
verify_drc                    > [file join $PNR_DIR reports icc_verify_drc.rpt]
verify_drc -ignore_density    > [file join $PNR_DIR reports icc_verify_drc_nodensity.rpt]
verify_lvs -ignore_floating_port > [file join $PNR_DIR reports icc_verify_lvs.rpt]
verify_pg_nets                > [file join $PNR_DIR reports icc_verify_pg_nets.rpt]

# ------------------------------------------------------------------------------
# 8. RC Extraction (SPEF) & Signoff Exports (Netlist, SDF, SDC, DEF, GDSII)
# ------------------------------------------------------------------------------
extract_rc -coupling_cap
set SPEF_OUT [file join $PNR_DIR output ${DESIGN_NAME}.spef]
write_parasitics -format SPEF -output $SPEF_OUT
if {[file exists "${SPEF_OUT}.max"] && ![file exists $SPEF_OUT]} {
    file copy -force "${SPEF_OUT}.max" $SPEF_OUT
}

write_verilog -no_physical_only_cells -no_pg_pin_only_cells [file join $PNR_DIR output ${DESIGN_NAME}_pnr.v]
write_verilog -pg -no_physical_only_cells                    [file join $PNR_DIR output ${DESIGN_NAME}_lvs.v]
write_sdf                                                    [file join $PNR_DIR output ${DESIGN_NAME}_pnr.sdf]
write_sdc -nosplit                                           [file join $PNR_DIR output ${DESIGN_NAME}_pnr.sdc]
write_def -output                                            [file join $PNR_DIR output ${DESIGN_NAME}.def]

set_write_stream_options \
    -map_layer $GDS_MAP \
    -child_depth 99 \
    -output_filling fill \
    -output_outdated_fill \
    -output_pin {text geometry} \
    -keep_data_type
write_stream -format gds -lib_name $MW_DESIGN_LIB -cells [list $DESIGN_NAME] [file join $PNR_DIR output ${DESIGN_NAME}.gds]

# ------------------------------------------------------------------------------
# 9. Post-Layout PPA & Clock Reports
# ------------------------------------------------------------------------------
report_placement_utilization -verbose          > [file join $PNR_DIR reports placement_utilization.rpt]
report_qor                                     > [file join $PNR_DIR reports qor.rpt]
report_area -physical -hierarchy -nosplit      > [file join $PNR_DIR reports area.rpt]
report_power -hierarchy -nosplit               > [file join $PNR_DIR reports power.rpt]
report_timing -delay_type max -slack_lesser_than 100.0 -transition_time -nets -input_pins -capacitance -nosplit -max_paths 10 \
                                               > [file join $PNR_DIR reports timing_setup.rpt]
report_timing -delay_type min -slack_lesser_than 100.0 -transition_time -nets -input_pins -capacitance -nosplit -max_paths 10 \
                                               > [file join $PNR_DIR reports timing_hold.rpt]
report_clock_tree -summary                     > [file join $PNR_DIR reports clock_tree.rpt]
report_clock_timing -type skew                 > [file join $PNR_DIR reports clock_skew.rpt]
report_constraint -all_violators -nosplit      > [file join $PNR_DIR reports constraints.rpt]

puts "PnR complete! Outputs in [file join $PNR_DIR output], reports in [file join $PNR_DIR reports]"
exit
