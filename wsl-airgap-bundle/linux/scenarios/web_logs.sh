#!/usr/bin/env bash
set -euo pipefail

LOG_DIR="/var/log/fakefarm"
mkdir -p "${LOG_DIR}"
ACCESS_LOG="${LOG_DIR}/web-access.log"
ERROR_LOG="${LOG_DIR}/web-error.log"

while true; do
  printf '%s GET /index.html 200\n' "$(date -Iseconds)" >> "${ACCESS_LOG}"
  printf '%s upstream timeout warn\n' "$(date -Iseconds)" >> "${ERROR_LOG}"
  tail -n 1000 "${ACCESS_LOG}" > "${ACCESS_LOG}.tmp" && mv "${ACCESS_LOG}.tmp" "${ACCESS_LOG}"
  tail -n 1000 "${ERROR_LOG}" > "${ERROR_LOG}.tmp" && mv "${ERROR_LOG}.tmp" "${ERROR_LOG}"
  sleep 5
done
