#!/bin/bash
# Health check periodik aplikasi klien PT Rvintech.
# Mengecek /health tiap aplikasi Go, log ke health.log.

set -euo pipefail

LOG_FILE="/var/log/rvintech/health.log"
mkdir -p "$(dirname "$LOG_FILE")"

log() {
    echo "$(date '+%Y-%m-%d %H:%M:%S') - $1" >> "$LOG_FILE"
}

check_client() {
    local port="$1" label="$2"
    local start_ms end_ms elapsed
    start_ms=$(date +%s%3N)
    if curl -sf -m 3 "http://127.0.0.1:${port}/health" > /dev/null 2>&1; then
        end_ms=$(date +%s%3N)
        elapsed=$((end_ms - start_ms))
        log "OK   ${label} (port ${port}) - ${elapsed}ms"
    else
        log "WARN ${label} (port ${port}) - TIDAK MERESPONS"
    fi
}

check_client 8080 "Kpwdn Bank Indonesia Jawa Timur"
check_client 8081 "Kopi Jotos Mojokerto"