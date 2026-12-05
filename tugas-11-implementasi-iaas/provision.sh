#!/bin/bash
# Tugas 11 - Script Otomasi Perusahaan
#
# Pilih SATU skenario di bawah (atau buat versi kalian sendiri, jelaskan di README.md):
#   1. Backup otomatis terjadwal
#   2. Log rotation & cleanup
#   3. Health check periodik
#
# Skeleton ini memberi kerangka umum. Isi TODO sesuai skenario pilihan kelompok.
#
# [IMPLEMENTASI KELOMPOK - PT Rvintech Digital Indonesia]
# Skenario yang dipilih: VERSI SENDIRI (kombinasi #1 dan #3)
#   - Backup otomatis folder proyek klien + retensi 7 hari
#   - Health check periodik aplikasi klien (dengan aplikasi Go Fiber sungguhan)
#   - Bonus: log rotation internal untuk backup.log & health.log
# Provision.sh ini berperan sebagai "user-data script" yang meng-orkestrasi
# komponen-komponen di atas, sesuai TODO 1 & TODO 2.

set -euo pipefail

LOG_DIR="/var/log/rvintech"
LOG_FILE="${LOG_DIR}/provision.log"
CLIENTS_DIR="/srv/clients"
BACKUP_DIR="/srv/backup"

mkdir -p "$LOG_DIR" "$CLIENTS_DIR" "$BACKUP_DIR"

log() {
    echo "$(date '+%Y-%m-%d %H:%M:%S') - $1" | tee -a "$LOG_FILE"
}

log "Provisioning dimulai - simulasi VM baru menyala"

# TODO 1: implementasikan skenario otomasi yang kalian pilih di sini.
# [IMPLEMENTASI KELOMPOK] Skenario #1 (Backup) + #3 (Health Check) dijalankan
# lewat cron, bukan loop langsung, agar perilakunya menyerupai VM produksi.
# Logika backup ada di scripts/backup.sh, logika health check di scripts/healthcheck.sh.

# [IMPLEMENTASI KELOMPOK] 1. Seed data klien (idempotent)
# Di produksi, folder ini berisi kode & aset proyek klien sesungguhnya.
seed_client() {
    local id="$1" label="$2"
    local dir="${CLIENTS_DIR}/${id}"
    if [ ! -d "$dir" ]; then
        mkdir -p "${dir}/public" "${dir}/docs"
        cat > "${dir}/public/index.html" <<EOF
<!DOCTYPE html>
<html><head><title>${label}</title></head>
<body><h1>${label}</h1><p>Aplikasi dikelola oleh PT Rvintech Digital Indonesia.</p></body></html>
EOF
        echo "Kontrak & dokumen proyek ${label}" > "${dir}/docs/kontrak.txt"
        echo "Konfigurasi aplikasi ${label}" > "${dir}/config.txt"
        log "Seed klien baru: ${id} (${label})"
    fi
}

seed_client "kpwdn-bank-jatim" "Kpwdn Bank Indonesia Jawa Timur"
seed_client "kopi-jotos"       "Kopi Jotos Mojokerto"

# [IMPLEMENTASI KELOMPOK] 2. Pasang jadwal cron
install -m 644 /opt/provision/cron/rvintech /etc/cron.d/rvintech
log "Cron jobs terpasang di /etc/cron.d/rvintech"

# [IMPLEMENTASI KELOMPOK] 3. Jalankan aplikasi Go (satu instance per klien)
start_app() {
    local port="$1" label="$2"
    /usr/local/bin/rvintech-app "$port" "$label" >> "${LOG_DIR}/app-${port}.log" 2>&1 &
    log "Aplikasi '${label}' dijalankan di port ${port} (PID $!)"
}

start_app 8080 "Kpwdn Bank Indonesia Jawa Timur"
start_app 8081 "Kopi Jotos Mojokerto"

# [IMPLEMENTASI KELOMPOK] 4. Jalankan cron daemon
cron
log "Cron daemon aktif"

# [IMPLEMENTASI KELOMPOK] 5. Info demo
cat <<'INFO'

============================================================
 DEMO TIPS
============================================================
Otomasi yang berjalan:
  - backup.sh       tiap 1 menit -> /srv/backup/<klien>/<ts>/
  - healthcheck.sh  tiap 1 menit -> /var/log/rvintech/health.log
  - retensi backup  7 hari (prune otomatis)
  - rotasi log internal (backup.log, health.log)
============================================================
INFO

log "Provisioning selesai"

# Jaga container tetap hidup agar bisa diamati (hapus baris ini jika skenario
# kalian memang dimaksudkan untuk exit setelah selesai, mis. one-shot backup).
#
# [IMPLEMENTASI KELOMPOK] Skenario kita berbasis cron (daemon), jadi container
# harus tetap hidup. Alih-alih `tail -f /dev/null` pasif, kita pakai loop
# snapshot tiap 60 detik agar proses otomasi bisa diamati langsung di stdout.
while true; do
    echo ""
    echo "=== $(date '+%Y-%m-%d %H:%M:%S') SNAPSHOT ==="
    echo "--- backup.log (3 terakhir) ---"
    tail -n 3 "${LOG_DIR}/backup.log" 2>/dev/null || echo "  (belum ada)"
    echo "--- health.log (3 terakhir) ---"
    tail -n 3 "${LOG_DIR}/health.log" 2>/dev/null || echo "  (belum ada)"
    echo "--- isi /srv/backup/ ---"
    if [ -d /srv/backup ] && [ -n "$(ls -A /srv/backup 2>/dev/null)" ]; then
        find /srv/backup -mindepth 1 -maxdepth 2 -type d | sort | tail -n 10
    else
        echo "  (belum ada backup)"
    fi
    sleep 60
done