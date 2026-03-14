#!/usr/bin/env bash
set -euo pipefail

LOG_DIR="/var/log/fakefarm"
mkdir -p "${LOG_DIR}"
touch "${LOG_DIR}/web-access.log" "${LOG_DIR}/web-error.log"

echo "web bootstrap complete."
