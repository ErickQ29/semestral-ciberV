#!/usr/bin/env bash
# Uso: mobsf-threshold.sh <reporte.json> <baseline.json>
# Falla si los hallazgos High superan los de la linea base (no regresion).
set -euo pipefail

REPORT="${1:?uso: mobsf-threshold.sh <reporte.json> <baseline.json>}"
BASELINE="${2:?uso: mobsf-threshold.sh <reporte.json> <baseline.json>}"

HIGH="$(jq '.appsec.high | length' "${REPORT}" 2>/dev/null || echo "")"
if [ -z "${HIGH}" ] || [ "${HIGH}" = "null" ]; then
  echo "::error::No encontre .appsec.high en ${REPORT}. Revisa la estructura del JSON de MobSF y ajusta este script."
  exit 1
fi
echo "Hallazgos High en este escaneo: ${HIGH}"

if [ ! -f "${BASELINE}" ]; then
  echo "::error::No existe ${BASELINE}. Crea la linea base con: echo '{\"high\": ${HIGH}}' > ${BASELINE}"
  exit 1
fi

BASE="$(jq '.high' "${BASELINE}")"
echo "Linea base High: ${BASE}"

if [ -n "${GITHUB_STEP_SUMMARY:-}" ]; then
  echo "MobSF: High=${HIGH}, baseline=${BASE}" >> "${GITHUB_STEP_SUMMARY}"
fi

if [ "${HIGH}" -gt "${BASE}" ]; then
  echo "::error::Regresion: ${HIGH} High > baseline ${BASE}"
  exit 1
fi
echo "Umbral OK"
