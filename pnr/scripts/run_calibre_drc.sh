#!/usr/bin/env bash
# ==============================================================================
# run_calibre_drc.sh — Mentor Calibre Signoff DRC on Final GDSII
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
DRC_TEMPLATE="${PDK_DIR}/tech/runset/calibre/calibreDRC.rul"
DRC_RUNSET="${PNR_DIR}/calibre/calibreDRC_run.rul"
DRC_REPORT="${PNR_DIR}/reports/calibre_drc_summary.rpt"
DRC_RESULTS="${PNR_DIR}/calibre/drc.results"

if [[ ! -f "${GDS_FILE}" ]]; then
    echo "ERROR: GDSII file not found: ${GDS_FILE}"
    exit 1
fi
if [[ ! -f "${DRC_TEMPLATE}" ]]; then
    echo "ERROR: Calibre DRC rule deck not found: ${DRC_TEMPLATE}"
    exit 1
fi

mkdir -p "${PNR_DIR}/calibre" "${PNR_DIR}/reports" "${PNR_DIR}/logs"

sed -e "s|\"PATH TO GDS FILE\"|\"${GDS_FILE}\"|g" \
    -e "s|\"TOP CELL NAME\"|\"transceiver_top\"|g" \
    -e "s|\"drc.results\"|\"${DRC_RESULTS}\"|g" \
    -e "s|\"drc_summary.report\"|\"${DRC_REPORT}\"|g" \
    "${DRC_TEMPLATE}" > "${DRC_RUNSET}"

echo "Running Calibre DRC with ${DRC_RUNSET}..."
calibre -drc -hier "${DRC_RUNSET}" | tee "${PNR_DIR}/logs/calibre_drc.log"
echo "Calibre DRC summary written to ${DRC_REPORT}"
