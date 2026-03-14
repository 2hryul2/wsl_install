#!/usr/bin/env bash
set -euo pipefail

LOG_DIR="/var/log/fakefarm"
mkdir -p "${LOG_DIR}"
ERR_LOG="${LOG_DIR}/err.log"

# Controlled load pattern: 2 seconds busy, 8 seconds idle.
while true; do
  end=$((SECONDS + 2))
  while [[ $SECONDS -lt $end ]]; do
    : $((3 * 7))
  done
  printf '%s WARN controlled cpu spike window\n' "$(date -Iseconds)" >> "${ERR_LOG}"
  tail -n 1000 "${ERR_LOG}" > "${ERR_LOG}.tmp" && mv "${ERR_LOG}.tmp" "${ERR_LOG}"
  sleep 8
done
