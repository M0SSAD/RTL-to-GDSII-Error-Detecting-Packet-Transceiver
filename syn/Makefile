# ==============================================================================
# Makefile — Part III Synthesis, Formal Verification, Multi-Corner STA, and GLS
# Run from: RTL-to-GDSII-Error-Detecting-Packet-Transceiver/syn
# ==============================================================================

SYN_MODE       ?= max_freq
CLK_PERIOD_MAX ?= 1.45
CLK_PERIOD_PWR ?= 1.45

.PHONY: all syn_max_freq syn_min_power freq_sweep fm sta gls_questa gls_vcs clean

all: syn_max_freq syn_min_power freq_sweep fm sta

syn_max_freq:
	mkdir -p logs
	SYN_MODE=max_freq CLK_PERIOD=$(CLK_PERIOD_MAX) dc_shell -f scripts/syn_dc.tcl | tee logs/dc_max_freq.log

syn_min_power:
	mkdir -p logs
	SYN_MODE=min_power CLK_PERIOD=$(CLK_PERIOD_PWR) dc_shell -f scripts/syn_dc.tcl | tee logs/dc_min_power.log

freq_sweep:
	mkdir -p logs
	dc_shell -f scripts/find_max_freq.tcl | tee logs/dc_freq_sweep.log

fm:
	mkdir -p logs
	SYN_MODE=$(SYN_MODE) fm_shell -f scripts/fm_verify.tcl | tee logs/fm_$(SYN_MODE).log

sta:
	mkdir -p logs
	SYN_MODE=$(SYN_MODE) pt_shell -f scripts/sta_corners.tcl | tee logs/pt_sta_$(SYN_MODE).log

gls_questa:
	mkdir -p logs tb
	SYN_MODE=$(SYN_MODE) vsim -c -do scripts/run_gls.do | tee logs/gls_questa_$(SYN_MODE).log

gls_vcs:
	mkdir -p logs tb
	SYN_MODE=$(SYN_MODE) CLK_PERIOD=$(if $(CLK_PERIOD),$(CLK_PERIOD),$(if $(filter min_power,$(SYN_MODE)),$(CLK_PERIOD_PWR),$(CLK_PERIOD_MAX))) bash scripts/run_gls_vcs.sh

clean:
	rm -rf work work_gls netlist sdf ddc reports logs csrc simv* *.mr *.pvl *.syn *.svf command.log default.svf filenames.log
