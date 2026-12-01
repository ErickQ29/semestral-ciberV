#!/usr/bin/env bash
# Uso: check-scope.sh <target>
# Falla si <target> no esta listado exactamente en scope/scope.txt.
set -euo pipefail

TARGET="${1:?uso: check-scope.sh <target>}"
SCOPE_FILE="scope/scope.txt"

if grep -v '^[[:space:]]*#' "${SCOPE_FILE}" | grep -v '^[[:space:]]*$' | grep -Fxq -- "${TARGET}"; then
  echo "Scope OK: ${TARGET}"
  if [ -n "${GITHUB_STEP_SUMMARY:-}" ]; then
    echo "Scope check OK: \`${TARGET}\` esta en ${SCOPE_FILE}" >> "${GITHUB_STEP_SUMMARY}"
  fi
  exit 0
fi

echo "::error::FUERA DE SCOPE: ${TARGET} no esta en ${SCOPE_FILE}. Escaneo rechazado." >&2
if [ -n "${GITHUB_STEP_SUMMARY:-}" ]; then
  echo "Scope check RECHAZADO: \`${TARGET}\` no esta en ${SCOPE_FILE}" >> "${GITHUB_STEP_SUMMARY}"
fi
exit 2
