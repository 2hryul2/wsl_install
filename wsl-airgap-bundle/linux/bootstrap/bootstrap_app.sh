#!/usr/bin/env bash
set -euo pipefail

LOG_DIR="/var/log/fakefarm"
mkdir -p "${LOG_DIR}"
touch "${LOG_DIR}/app.log"

echo "app bootstrap complete."
