#!/usr/bin/env bash
# ==============================================================================
# run_calibre_lvs.sh — Mentor Calibre Signoff LVS (GDSII vs LVS Verilog/SPICE)
# Run from: RTL-to-GDSII-Error-Detecting-Packet-Transceiver/pnr/
# ==============================================================================
set -euo pipefail

PDK_DIR="${PDK_DIR:-../../standard_cell_libraries/NangateOpenCellLibrary_PDKv1_3_v2010_12}"
if [[ ! -d "${PDK_DIR}" && -d "/home/standard_cell_libraries/NangateOpenCellLibrary_PDKv1_3_v2010_12" ]]; then
    PDK_DIR="/home/standard_cell_libraries/NangateOpenCellLibrary_PDKv1_3_v2010_12"
fi

PDK_DIR="$(cd "${PDK_DIR}" && pwd)"
PNR_DIR="$(pwd)"
GDS_FILE="${PNR_DIR}/output/transceiver_top.gds"
LVS_VERILOG="${PNR_DIR}/output/transceiver_top_lvs.v"
STDCELL_SPI="${PDK_DIR}/lib/Back_End/spice/NangateOpenCellLibrary.spi"
STDCELL_V="${PDK_DIR}/lib/Front_End/Verilog/NangateOpenCellLibrary.v"
SPICE_OUT="${PNR_DIR}/calibre/transceiver_top.spi"
LVS_TEMPLATE="${PDK_DIR}/tech/runset/calibre/calibreLVS.rul"
LVS_RUNSET="${PNR_DIR}/calibre/calibreLVS_run.rul"
LVS_REPORT="${PNR_DIR}/reports/calibre_lvs.rpt"
LAYER_INC="${PDK_DIR}/tech/runset/calibre/layer.inc"

for f in "${GDS_FILE}" "${LVS_VERILOG}" "${STDCELL_SPI}" "${STDCELL_V}" "${LVS_TEMPLATE}"; do
    if [[ ! -f "${f}" ]]; then
        echo "ERROR: Required file not found: ${f}"
        exit 1
    fi
done

mkdir -p "${PNR_DIR}/calibre" "${PNR_DIR}/reports" "${PNR_DIR}/logs"

echo "Converting PG Verilog netlist to SPICE via v2lvs..."
v2lvs -v "${LVS_VERILOG}" \
      -l "${STDCELL_V}" \
      -s "${STDCELL_SPI}" \
      -s1 VDD -s0 VSS \
      -o "${SPICE_OUT}" \
      | tee "${PNR_DIR}/logs/v2lvs.log"

sed -e "s|\"TOP_CELL_NAME\"|\"transceiver_top\"|g" \
    -e "s|\"PATH_TO_GDS\"|\"${GDS_FILE}\"|g" \
    -e "s|\"PATH_TO_SPICE\"|\"${SPICE_OUT}\"|g" \
    -e "s|LVS REPORT lvs.rep|LVS REPORT \"${LVS_REPORT}\"|g" \
    -e "s|MASK SVDB DIRECTORY svdb QUERY|MASK SVDB DIRECTORY \"${PNR_DIR}/calibre/svdb\" QUERY|g" \
    -e "s|ERC RESULTS DATABASE \"erc.rep\" ASCII|ERC RESULTS DATABASE \"${PNR_DIR}/calibre/erc.rep\" ASCII|g" \
    -e "s|ERC SUMMARY REPORT \"erc_sum.rep\"|ERC SUMMARY REPORT \"${PNR_DIR}/calibre/erc_sum.rep\"|g" \
    -e "s|MASK RESULTS DATABASE maskdb|MASK RESULTS DATABASE \"${PNR_DIR}/calibre/maskdb\"|g" \
    -e "s|/home/standard_cell_libraries/NangateOpenCellLibrary_PDKv1_3_v2010_12/tech/runset/calibre/layer.inc|${LAYER_INC}|g" \
    "${LVS_TEMPLATE}" > "${LVS_RUNSET}"

echo "Running Calibre LVS with ${LVS_RUNSET}..."
calibre -lvs -hier "${LVS_RUNSET}" | tee "${PNR_DIR}/logs/calibre_lvs.log"
echo "Calibre LVS report written to ${LVS_REPORT}"
