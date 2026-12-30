# ==============================================================================
# Top-Level Makefile — Full RTL-to-GDSII Flow (Parts I–IV + Bonus)
# Project: 15-Bit Fixed-Frame Hamming (15,11) Error-Detecting Packet Transceiver
# Run from: RTL-to-GDSII-Error-Detecting-Packet-Transceiver/
# ==============================================================================

CLK_PERIOD_MAX ?= 1.45
CLK_PERIOD_PWR ?= 1.45
SYN_MODE       ?= min_power
CORE_UTIL      ?= 0.78
SIM_WORK       ?= work

RTL_SRCS = \
	TX/parity_generator.v \
	TX/tx_fsm.v \
	TX/tx_top.v \
	RX/parity_checker.v \
	RX/rx_fsm.v \
	RX/rx_top.v \
	top/transceiver_top.v

TB_SRCS = \
	tb/tx_tb.v \
	tb/rx_tb.v \
	tb/top_tb.v \
	tb/gls_tb.v

.PHONY: all help dirs sim_rtl verify_matlab \
        freq_sweep syn_max_freq syn_min_power syn_fm syn_sta syn_gls syn \
        pnr post_sta post_fm post_gls pnr_gui pnr_all \
        summary clean_sim clean_syn clean_pnr clean

all: dirs sim_rtl verify_matlab syn pnr_all summary

help:
	@echo "=========================================================================="
	@echo " Hamming (15,11) Packet Transceiver — Unified RTL-to-GDSII Makefile"
	@echo "=========================================================================="
	@echo " Targets:"
	@echo "   all           : Run full flow (dirs -> RTL sim -> MATLAB -> Syn -> PnR -> summary)"
	@echo "   dirs          : Create work, syn, and pnr output/report/log directories"
	@echo "   sim_rtl       : Compile RTL & run tx_tb, rx_tb, top_tb, gls_tb (QuestaSim)"
	@echo "   verify_matlab : Run MATLAB golden model & automated RTL comparison"
	@echo "   freq_sweep    : Sweep DC clock periods to determine f_max"
	@echo "   syn_max_freq  : Run DC synthesis for max frequency (CLK_PERIOD_MAX=$(CLK_PERIOD_MAX))"
	@echo "   syn_min_power : Run DC low-power synthesis w/ clock gating (CLK_PERIOD_PWR=$(CLK_PERIOD_PWR))"
	@echo "   syn_fm        : Run Formality equivalence check on synthesized netlists"
	@echo "   syn_sta       : Run PrimeTime pre-layout 5-corner STA"
	@echo "   syn_gls       : Run VCS gate-level simulation with pre-layout SDF"
	@echo "   syn           : Run complete Part III synthesis + verification flow"
	@echo "   pnr           : Run IC Compiler PnR, RC extraction (SPEF), and GDSII export"
	@echo "   post_sta      : Run PrimeTime post-layout 5-corner STA with extracted SPEF"
	@echo "   post_fm       : Run Formality RTL vs post-layout PnR netlist check"
	@echo "   post_gls      : Run VCS post-layout GLS with post-route SDF"
	@echo "   pnr_gui       : Open finished Milkyway layout in IC Compiler GUI"
	@echo "   pnr_all       : Run complete Part IV PnR + post-layout verification flow"
	@echo "   summary       : Print consolidated MATLAB, Synthesis, and PnR PPA summary"
	@echo "   clean         : Remove all generated simulation, synthesis, and PnR outputs"
	@echo "=========================================================================="

dirs:
	mkdir -p $(SIM_WORK)
	mkdir -p syn/work syn/netlist syn/sdf syn/ddc syn/reports syn/logs
	mkdir -p pnr/output pnr/reports pnr/logs

# ------------------------------------------------------------------------------
# Part I & II: RTL Simulation + Automated MATLAB Golden Reference Verification
# ------------------------------------------------------------------------------
sim_rtl: dirs
	vlib $(SIM_WORK) || true
	vlog -work $(SIM_WORK) $(RTL_SRCS) $(TB_SRCS)
	vsim -c -work $(SIM_WORK) tx_tb  -do "run -all; quit -f"
	vsim -c -work $(SIM_WORK) rx_tb  -do "run -all; quit -f"
	vsim -c -work $(SIM_WORK) top_tb -do "run -all; quit -f"
	vsim -c -work $(SIM_WORK) gls_tb -do "run -all; quit -f"

verify_matlab:
	matlab -batch "run('matlab/hamming_golden_model.m')" || matlab -nodisplay -nosplash -r "run('matlab/hamming_golden_model.m'); exit"
	@echo "=== MATLAB vs RTL Comparison ==="
	@cat matlab/comparison_report.txt
	@grep -q "0 MISMATCH" matlab/comparison_report.txt

# ------------------------------------------------------------------------------
# Part III: Synthesis, Formality, Multi-Corner STA & Pre-Layout GLS
# ------------------------------------------------------------------------------
freq_sweep: dirs
	$(MAKE) -C syn freq_sweep

syn_max_freq: dirs
	$(MAKE) -C syn syn_max_freq CLK_PERIOD_MAX=$(CLK_PERIOD_MAX)

syn_min_power: dirs
	$(MAKE) -C syn syn_min_power CLK_PERIOD_PWR=$(CLK_PERIOD_PWR)

syn_fm:
	$(MAKE) -C syn fm SYN_MODE=max_freq
	$(MAKE) -C syn fm SYN_MODE=min_power

syn_sta:
	$(MAKE) -C syn sta SYN_MODE=max_freq
	$(MAKE) -C syn sta SYN_MODE=min_power

syn_gls:
	$(MAKE) -C syn gls_vcs SYN_MODE=max_freq CLK_PERIOD=$(CLK_PERIOD_MAX)
	$(MAKE) -C syn gls_vcs SYN_MODE=min_power CLK_PERIOD=$(CLK_PERIOD_PWR)

syn: freq_sweep syn_max_freq syn_min_power syn_fm syn_sta syn_gls

# ------------------------------------------------------------------------------
# Part IV: Placement & Routing, RC Extraction, Signoff DRC/LVS & Post-Layout
# ------------------------------------------------------------------------------
pnr: dirs
	$(MAKE) -C pnr pnr SYN_MODE=$(SYN_MODE) CORE_UTIL=$(CORE_UTIL)

post_sta:
	$(MAKE) -C pnr post_sta SYN_MODE=$(SYN_MODE)

post_fm:
	$(MAKE) -C pnr post_fm SYN_MODE=$(SYN_MODE)

post_gls:
	$(MAKE) -C pnr post_gls SYN_MODE=$(SYN_MODE) CLK_PERIOD=$(CLK_PERIOD_PWR)

pnr_gui:
	$(MAKE) -C pnr gui SYN_MODE=$(SYN_MODE)

pnr_all: pnr post_sta post_fm post_gls

# ------------------------------------------------------------------------------
# Consolidated Report Summary & Cleanup
# ------------------------------------------------------------------------------
summary:
	@echo "=== 1. MATLAB Golden Model Comparison ==="
	@cat matlab/comparison_report.txt
	@echo "=== 2. Synthesis Clock Frequency Sweep ==="
	@cat syn/reports/max_freq_sweep.txt
	@echo "=== 3. Pre-Layout STA (min_power) ==="
	@cat syn/reports/min_power/sta_corner_summary.txt
	@echo "=== 4. Pre-Layout Formality (min_power) ==="
	@cat syn/reports/min_power/fm_status.rpt
	@echo "=== 5. Post-Layout Utilization & Signoff ==="
	@grep -E "Std cell utilization|Chip area|Site array" pnr/reports/placement_utilization_pre_filler.rpt || true
	@cat pnr/reports/clock_tree.rpt
	@cat pnr/reports/post_sta_corner_summary.txt
	@cat pnr/reports/constraints.rpt
	@cat pnr/reports/post_fm_status.rpt
	@grep "GLS TB:" pnr/logs/post_gls_sim_max.log pnr/logs/post_gls_sim_min.log || true
	@tail -n 10 pnr/reports/icc_verify_lvs.rpt pnr/reports/icc_verify_drc_nodensity.rpt

clean_sim:
	rm -rf $(SIM_WORK) transcript tb/*.vcd

clean_syn:
	$(MAKE) -C syn clean

clean_pnr:
	$(MAKE) -C pnr clean

clean: clean_sim clean_syn clean_pnr
