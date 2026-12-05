# Simulasi "VM Linux kustom" - PT Rvintech Digital Indonesia
# Base OS penuh (bukan slim/alpine) sesuai ketentuan tugas.
FROM ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive

# Tools: cron (penjadwal), rsync (backup), curl (health check), wget (unduh Go)
RUN apt-get update && apt-get install -y --no-install-recommends \
        ca-certificates \
        cron \
        curl \
        rsync \
        wget \
    && rm -rf /var/lib/apt/lists/*

# Install Go — arsitektur dideteksi otomatis (arm64 untuk Mac M3, amd64 untuk Linux dosen)
ARG GO_VERSION=1.21.13
RUN ARCH=$(dpkg --print-architecture) && \
    wget -q "https://go.dev/dl/go${GO_VERSION}.linux-${ARCH}.tar.gz" -O /tmp/go.tgz && \
    tar -C /usr/local -xzf /tmp/go.tgz && \
    rm /tmp/go.tgz && \
    ln -sf /usr/local/go/bin/go /usr/local/bin/go
ENV PATH="/usr/local/go/bin:${PATH}"

# Build aplikasi Go Fiber (disimulasikan sebagai app/landing page klien)
WORKDIR /opt/apps
COPY apps/main.go .
RUN go mod init rvintech-app && \
    go get github.com/gofiber/fiber/v2@v2.52.6 && \
    go build -o /usr/local/bin/rvintech-app . && \
    rm -f go.mod go.sum

# Siapkan script otomasi
WORKDIR /opt/provision
COPY provision.sh /opt/provision/provision.sh
COPY scripts/ /opt/provision/scripts/
COPY cron/rvintech /opt/provision/cron/rvintech
RUN chmod +x /opt/provision/provision.sh /opt/provision/scripts/*.sh

# Entrypoint: simulasi user-data script yang jalan saat VM menyala
ENTRYPOINT ["./provision.sh"]