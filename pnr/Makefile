# ==============================================================================
# Makefile — Part IV Placement & Routing + Post-Layout Verification
# Run from: RTL-to-GDSII-Error-Detecting-Packet-Transceiver/pnr
# ==============================================================================

SYN_MODE   ?= min_power
CORE_UTIL  ?= 0.78
CLK_PERIOD ?= 1.45

.PHONY: all pnr post_sta post_fm post_gls calibre_drc calibre_lvs gui clean

all: pnr post_sta post_fm post_gls

pnr:
	mkdir -p logs output reports calibre
	SYN_MODE=$(SYN_MODE) CORE_UTIL=$(CORE_UTIL) icc_shell -f scripts/pnr_icc.tcl | tee logs/icc_pnr.log

post_sta:
	mkdir -p logs reports
	SYN_MODE=$(SYN_MODE) pt_shell -f scripts/post_sta_corners.tcl | tee logs/post_sta.log

post_fm:
	mkdir -p logs reports
	SYN_MODE=$(SYN_MODE) fm_shell -f scripts/post_fm_verify.tcl | tee logs/post_fm.log

post_gls:
	mkdir -p logs tb
	CLK_PERIOD=$(CLK_PERIOD) bash scripts/run_post_gls_vcs.sh

calibre_drc:
	mkdir -p logs reports calibre
	bash scripts/run_calibre_drc.sh

calibre_lvs:
	mkdir -p logs reports calibre
	bash scripts/run_calibre_lvs.sh

gui:
	@if [ -x /usr/synopsys/MilkyWay/bin/AMD.64/Milkyway ]; then \
		/usr/synopsys/MilkyWay/bin/AMD.64/Milkyway & \
	else \
		SYN_MODE=$(SYN_MODE) icc_shell -gui -f scripts/open_layout_gui.tcl; \
	fi

clean:
	rm -rf mw_* output reports logs calibre csrc simv* *.log *.svf DVEfiles formality_svf tb
