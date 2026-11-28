#!/usr/bin/env bash
# Uso: hash-reports.sh <directorio> <etiqueta>
# Genera SHA256SUMS de todo lo que haya en el directorio y lo verifica.
set -euo pipefail

DIR="${1:?uso: hash-reports.sh <directorio> <etiqueta>}"
LABEL="${2:?uso: hash-reports.sh <directorio> <etiqueta>}"

cd "${DIR}"
rm -f SHA256SUMS
find . -type f ! -name SHA256SUMS -print0 | sort -z | xargs -0 sha256sum > SHA256SUMS
sha256sum -c SHA256SUMS

if [ -n "${GITHUB_STEP_SUMMARY:-}" ]; then
  {
    echo "### SHA-256 (${LABEL})"
    echo '```'
    cat SHA256SUMS
    echo '```'
    echo "Verificacion: \`sha256sum -c SHA256SUMS\` OK"
  } >> "${GITHUB_STEP_SUMMARY}"
fi
