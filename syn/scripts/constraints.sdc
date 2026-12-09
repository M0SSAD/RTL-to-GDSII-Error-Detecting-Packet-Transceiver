# ==============================================================================
# constraints.sdc — Timing and environmental constraints (DC + PrimeTime)
# Library units (Nangate 45nm NLDM): time_unit = 1ns, capacitive_load_unit = 1fF
# ==============================================================================

if {![info exists CLK_PERIOD]} {
    if {[info exists ::env(CLK_PERIOD)] && $::env(CLK_PERIOD) ne ""} {
        set CLK_PERIOD $::env(CLK_PERIOD)
    } else {
        set CLK_PERIOD 2.0
    }
}

# Primary clock definition (50% duty cycle)
create_clock -name clk -period $CLK_PERIOD [get_ports clk]

# Clock uncertainty (jitter + skew margin) and transition
set_clock_uncertainty -setup 0.15 [get_clocks clk]
set_clock_uncertainty -hold  0.05 [get_clocks clk]
set_clock_transition  0.10 [get_clocks clk]

# Keep reset as an asynchronous control port (do not time recovery as synchronous path)
set_false_path -from [get_ports rst_n]

# Prevent DC from buffering clock/reset networks before CTS
if {[info exists synopsys_program_name] && $synopsys_program_name eq "dc_shell"} {
    set_dont_touch_network [get_ports {clk rst_n}]
}

# I/O delay budget: 20% of clock period
set IO_DELAY [expr {0.20 * $CLK_PERIOD}]
set DATA_INPUTS [remove_from_collection [all_inputs] [get_ports {clk rst_n}]]

set_input_delay  $IO_DELAY -clock clk $DATA_INPUTS
set_output_delay $IO_DELAY -clock clk [all_outputs]

# Driving cell and output load (Nangate 45nm load unit is 1fF -> 20 = 20 fF)
set_driving_cell -lib_cell BUF_X2 -pin Z $DATA_INPUTS
set_load 20 [all_outputs]

# Design rule constraints
set_max_fanout     16   [current_design]
set_max_transition 0.30 [current_design]
