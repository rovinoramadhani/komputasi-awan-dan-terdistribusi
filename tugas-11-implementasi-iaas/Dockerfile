# Simulasi "VM Linux kustom" - pakai base image OS penuh, BUKAN slim/alpine,
# supaya mendekati pengalaman provisioning VM (banyak tool tersedia).
FROM ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive

# TODO 1: install tool yang dibutuhkan script otomasi kalian.
# Contoh (sesuaikan dengan skenario yang dipilih):
#   RUN apt-get update && apt-get install -y cron rsync curl && rm -rf /var/lib/apt/lists/*
# [IMPLEMENTASI KELOMPOK]
# Skenario: backup otomatis proyek klien + health check SLA (PT Rvintech Digital Indonesia).
# Tool yang dipilih:
#   - cron   : penjadwal backup & health check
#   - rsync  : sinkronisasi backup (lebih production-like dari cp)
#   - curl   : health check endpoint /health
#   - wget   : unduh Go toolchain untuk aplikasi dummy klien
#   - ca-certificates : HTTPS untuk unduhan Go
RUN apt-get update && apt-get install -y --no-install-recommends \
        ca-certificates \
        cron \
        curl \
        rsync \
        wget \
    && rm -rf /var/lib/apt/lists/*

# Sinkron Waktu Indonesia
ENV TZ=Asia/Jakarta
RUN apt-get update && apt-get install -y tzdata && \
    ln -sf /usr/share/zoneinfo/Asia/Jakarta /etc/localtime && \
    echo "Asia/Jakarta" > /etc/timezone && \
    rm -rf /var/lib/apt/lists/*

# [IMPLEMENTASI KELOMPOK] Install Go — arsitektur dideteksi otomatis
# (arm64 untuk Mac M3, amd64 untuk Linux dosen) agar image portabel.
ARG GO_VERSION=1.21.13
RUN ARCH=$(dpkg --print-architecture) && \
    wget -q "https://go.dev/dl/go${GO_VERSION}.linux-${ARCH}.tar.gz" -O /tmp/go.tgz && \
    tar -C /usr/local -xzf /tmp/go.tgz && \
    rm /tmp/go.tgz && \
    ln -sf /usr/local/go/bin/go /usr/local/bin/go
ENV PATH="/usr/local/go/bin:${PATH}"

# [IMPLEMENTASI KELOMPOK] Build aplikasi Go Fiber sederhana.
# Instance-nya disimulasikan sebagai aplikasi/landing page dua klien Rvintech,
# lengkap dengan endpoint /health untuk diuji oleh healthcheck.sh.
WORKDIR /opt/apps
COPY apps/main.go .
RUN go mod init rvintech-app && \
    go get github.com/gofiber/fiber/v2@v2.52.6 && \
    go build -o /usr/local/bin/rvintech-app . && \
    rm -f go.mod go.sum

WORKDIR /opt/provision

COPY provision.sh .
RUN chmod +x provision.sh

# [IMPLEMENTASI KELOMPOK] Salin script otomasi + jadwal cron ke dalam image.
# Dijalankan oleh provision.sh saat container start (lihat ENTRYPOINT di bawah).
COPY scripts/ /opt/provision/scripts/
RUN chmod +x /opt/provision/scripts/*.sh

# TODO 2: tentukan entrypoint yang menjalankan provision.sh saat container start
# (simulasi user-data script yang jalan otomatis saat VM cloud pertama kali menyala).
# [IMPLEMENTASI KELOMPOK] provision.sh menjadi orchestrator: seed data klien,
# pasang cron, jalankan aplikasi Go + cron daemon, lalu mode monitoring.
ENTRYPOINT ["./provision.sh"]