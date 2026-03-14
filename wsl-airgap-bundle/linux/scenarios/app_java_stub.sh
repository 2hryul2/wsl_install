#!/usr/bin/env bash
set -euo pipefail

LOG_DIR="/var/log/fakefarm"
mkdir -p "${LOG_DIR}"
APP_LOG="${LOG_DIR}/app.log"

(
  while true; do
    printf '%s INFO app heartbeat\n' "$(date -Iseconds)" >> "${APP_LOG}"
    tail -n 1000 "${APP_LOG}" > "${APP_LOG}.tmp" && mv "${APP_LOG}.tmp" "${APP_LOG}"
    sleep 6
  done
) &

# Mimic an app-like process name while staying lightweight.
exec -a java sleep 86400
