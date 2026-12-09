# ==============================================================================
# open_layout_gui.tcl — Open finished Milkyway layout in IC Compiler GUI
# Run from pnr/:
#   icc_shell -gui -f scripts/open_layout_gui.tcl
# Saved CEL stages you can open via File -> Open Cell:
#   02_floorplan, 03_powerplan, 04_placed, 05_cts, 06_routed, transceiver_top
# ==============================================================================

source [file join [file dirname [info script]] common_pnr_setup.tcl]

set_app_var search_path    [list . $PNR_DIR $SYN_DIR $NLDM_DIR]
set_app_var target_library [list $LIB_SLOW_DB]
set_app_var link_library   [list * $LIB_SLOW_DB $LIB_FAST_DB]

open_mw_lib $MW_DESIGN_LIB
open_mw_cel $DESIGN_NAME
gui_start
