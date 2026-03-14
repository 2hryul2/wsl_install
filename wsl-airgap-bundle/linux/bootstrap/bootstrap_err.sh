#!/usr/bin/env bash
set -euo pipefail

LOG_DIR="/var/log/fakefarm"
mkdir -p "${LOG_DIR}"
touch "${LOG_DIR}/err.log"

echo "err bootstrap complete."
