#!/usr/bin/env bash
# Uso: zap-threshold.sh <directorio-reportes> <baseline.json>
# Cuenta los tipos de alerta High de zap-full.json y zap-api.json.
# Falla si superan "high" de la linea base guardada (que no empeore).
set -euo pipefail

DIR="${1:?uso: zap-threshold.sh <directorio-reportes> <baseline.json>}"
BASELINE="${2:?uso: zap-threshold.sh <directorio-reportes> <baseline.json>}"

HIGH=0
for f in "${DIR}/zap-full.json" "${DIR}/zap-api.json"; do
  if [ ! -f "${f}" ]; then
    echo "::error::Falta el reporte ${f}" >&2
    exit 1
  fi
  N="$(jq '[.site[]?.alerts[]? | select(.riskcode == "3")] | length' "${f}")"
  echo "$(basename "${f}"): ${N} tipos de alerta High"
  HIGH=$((HIGH + N))
done

if [ ! -f "${BASELINE}" ]; then
  echo "::error::No existe ${BASELINE}. Hallazgos High: ${HIGH}. Crea la linea base con: echo '{\"high\": ${HIGH}}' > ${BASELINE}" >&2
  exit 1
fi

BASE="$(jq -r '.high' "${BASELINE}")"
if [ -n "${GITHUB_STEP_SUMMARY:-}" ]; then
  echo "ZAP active: High=${HIGH}, linea base=${BASE}" >> "${GITHUB_STEP_SUMMARY}"
fi

if [ "${HIGH}" -gt "${BASE}" ]; then
  echo "::error::Hallazgos High (${HIGH}) superan la linea base (${BASE})" >&2
  exit 1
fi
echo "Umbral OK: High=${HIGH} <= linea base ${BASE}"
