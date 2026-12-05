#!/bin/bash
# Backup harian folder proyek klien PT Rvintech + rotasi log internal.
# Dijadwalkan cron via /etc/cron.d/rvintech

set -euo pipefail

CLIENTS_DIR="/srv/clients"
BACKUP_DIR="/srv/backup"
LOG_FILE="/var/log/rvintech/backup.log"
RETENTION_DAYS=7

mkdir -p "$BACKUP_DIR" "$(dirname "$LOG_FILE")"

log() {
    echo "$(date '+%Y-%m-%d %H:%M:%S') - $1" >> "$LOG_FILE"
}

# Rotasi log internal jika sudah > RETENTION_DAYS hari
rotate_log() {
    local f="$1"
    if [ -f "$f" ] && [ -n "$(find "$f" -mtime +${RETENTION_DAYS} 2>/dev/null)" ]; then
        gzip -c "$f" > "${f}.$(date +%Y%m%d).gz" && : > "$f"
        log "[ROTATE] ${f} diarsipkan"
    fi
}

# Backup tiap klien
for client_path in "${CLIENTS_DIR}"/*/; do
    [ -d "$client_path" ] || continue
    client=$(basename "$client_path")
    ts=$(date +%Y%m%d-%H%M%S)
    dest="${BACKUP_DIR}/${client}/${ts}"

    mkdir -p "$dest"
    if rsync -a "${client_path}" "${dest}/" 2>/dev/null; then
        files=$(find "$dest" -type f | wc -l | tr -d ' ')
        size=$(du -sh "$dest" | awk '{print $1}')
        log "[BACKUP] ${client} -> ${dest} (${files} file, ${size})"
    else
        log "[BACKUP] GAGAL untuk ${client}"
    fi

    # Prune backup lebih tua dari RETENTION_DAYS
    find "${BACKUP_DIR}/${client}" -mindepth 1 -maxdepth 1 -type d \
        -name '2*' -mtime +${RETENTION_DAYS} 2>/dev/null | while read -r old; do
        rm -rf "$old"
        log "[PRUNE ] hapus backup lama: ${old}"
    done
done

rotate_log "$LOG_FILE"
rotate_log "/var/log/rvintech/health.log"