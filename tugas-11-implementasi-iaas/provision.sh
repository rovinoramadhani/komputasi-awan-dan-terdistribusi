#!/bin/bash
# Tugas 11 - Script Otomasi Perusahaan
#
# Pilih SATU skenario di bawah (atau buat versi kalian sendiri, jelaskan di README.md):
#   1. Backup otomatis terjadwal
#   2. Log rotation & cleanup
#   3. Health check periodik
#
# Skeleton ini memberi kerangka umum. Isi TODO sesuai skenario pilihan kelompok.

set -euo pipefail

LOG_FILE="/opt/provision/provision.log"

log() {
    echo "$(date '+%Y-%m-%d %H:%M:%S') - $1" | tee -a "$LOG_FILE"
}

log "Provisioning dimulai - simulasi VM baru menyala"

# TODO 1: implementasikan skenario otomasi yang kalian pilih di sini.
# [IMPLEMENTASI KELOMPOK - PT Rvintech Digital Indonesia]
# Skenario yang dipilih: VERSI SENDIRI (kombinasi Backup + Health Check)
# Logika backup ada di scripts/backup.sh, logika health check di scripts/healthcheck.sh.

# Setup direktori
mkdir -p /var/log/rvintech /srv/clients /srv/backup

# 1. Seed data klien (simulasi folder proyek)
seed_client() {
    local id="$1" label="$2"
    local dir="/srv/clients/${id}"
    if [ ! -d "$dir" ]; then
        mkdir -p "${dir}/public" "${dir}/docs"
        echo "<h1>${label}</h1>" > "${dir}/public/index.html"
        echo "Kontrak ${label}" > "${dir}/docs/kontrak.txt"
        log "Seed klien baru: ${id}"
    fi
}
seed_client "kpwdn-bank-jatim" "Kpwdn Bank Indonesia Jawa Timur"
seed_client "kopi-jotos"       "Kopi Jotos Mojokerto"

# 2. Pasang jadwal cron
# [IMPLEMENTASI KELOMPOK] Menggunakan crontab root karena lebih stabil di Docker
(crontab -l 2>/dev/null || true; echo "* * * * * /bin/bash /opt/provision/scripts/backup.sh >> /var/log/rvintech/cron.log 2>&1") | crontab -
(crontab -l 2>/dev/null || true; echo "* * * * * /bin/bash /opt/provision/scripts/healthcheck.sh >> /var/log/rvintech/cron.log 2>&1") | crontab -
log "Cron jobs terpasang di crontab root"

# 3. Jalankan aplikasi Go (satu instance per klien)
start_app() {
    local port="$1" label="$2"
    /usr/local/bin/rvintech-app "$port" "$label" >> "/var/log/rvintech/app-${port}.log" 2>&1 &
    log "Aplikasi '${label}' dijalankan di port ${port} (PID $!)"
}
start_app 8080 "Kpwdn Bank Indonesia Jawa Timur"
start_app 8081 "Kopi Jotos Mojokerto"

# 4. Jalankan cron daemon
# [FIX DOCKER] Gunakan 'service cron start' agar environment PATH terbaca
service cron start
log "Cron daemon aktif"

log "TODO: implementasikan skenario otomasi yang dipilih kelompok -> SELESAI."

log "Provisioning selesai"

# Jaga container tetap hidup agar bisa diamati (hapus baris ini jika skenario
# kalian memang dimaksudkan untuk exit setelah selesai, mis. one-shot backup).
# [IMPLEMENTASI KELOMPOK] Kami ganti 'tail -f /dev/null' dengan loop snapshot
# agar bukti otomasi bisa langsung dilihat di layar tanpa perlu masuk container.
while true; do
    echo ""
    echo "=== $(date '+%Y-%m-%d %H:%M:%S') SNAPSHOT ==="
    echo "--- backup.log (3 terakhir) ---"
    tail -n 3 "/var/log/rvintech/backup.log" 2>/dev/null || echo "  (belum ada)"
    echo "--- health.log (3 terakhir) ---"
    tail -n 3 "/var/log/rvintech/health.log" 2>/dev/null || echo "  (belum ada)"
    echo "--- isi /srv/backup/ ---"
    if [ -d /srv/backup ] && [ -n "$(ls -A /srv/backup 2>/dev/null)" ]; then
        find /srv/backup -mindepth 1 -maxdepth 2 -type d | sort | tail -n 10
    else
        echo "  (belum ada backup)"
    fi
    sleep 60
done