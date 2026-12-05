# Tugas 10 (Pekan 10) - Arsitektur Cloud yang Skalabel

**Mata Kuliah:** Komputasi Awan dan Terdistribusi

**Kelompok:** Kelompok Belum Ditentukan / Baru

| Nama                           | NIM          | Kontribusi                                                                                                                                            |
|--------------------------------|--------------|-------------------------------------------------------------------------------------------------------------------------------------------------------|
| Rovino Ramadhani               | 103072400031 | Implementasi kode program, konfigurasi Docker Compose dan Nginx, load testing, troubleshooting, dokumentasi bukti pengujian, dan analisis 4 instance. |
| Erastus Liubeta Septian        | 103072400020 | Melengkapi analisis perbandingan Horizontal dan Vertical Scaling berdasarkan hasil pengujian kelompok.                                                |
| Assyifa Dwi Safitri            | 103072400064 | Analisis skenario 3 instance, distribusi beban, dan implikasi penerapan pada TicketGo.                                                                |
| Amirah Essary Yunsarah Sujuthi | 103072400077 | Analisis skenario 1 instance dan perbandingan hasil vertical/horizontal scaling serta auto-scaling untuk TicketGo.                                    |

## Pembagian Tanggung Jawab

### Rovino Ramadhani

1. Melengkapi skeleton code dan seluruh bagian TODO pada `app/app.py`, `nginx/nginx.conf`, `docker-compose.yml`, dan `load_test.py`.
2. Mengimplementasikan Horizontal Scaling dengan tiga dan empat instance serta Vertical Scaling dengan satu instance.
3. Mengatur alokasi CPU dan RAM pada setiap skenario pengujian.
4. Mengembangkan load test dengan pengukuran distribusi request, latensi, throughput, dan success rate.
5. Melakukan pengujian terhadap ketiga skenario scaling.
6. Melakukan troubleshooting terhadap permasalahan konfigurasi Nginx, Docker Compose, dan orphan containers.
7. Mengumpulkan screenshot konfigurasi, status container, dan hasil load test sebagai bukti pengujian.
8. Menyusun analisis empat instance, termasuk penerapan pada TicketGo, keterbatasan manual scaling, serta efisiensi resource dan biaya pada lingkungan production.

### Erastus Liubeta Septian

1. Melengkapi [analisis perbandingan Horizontal dan Vertical Scaling](analisis-eras.md) berdasarkan hasil pengujian dan analisis anggota kelompok yang telah tersedia.

### Assyifa Dwi Safitri

1. Menyusun [analisis skenario 3 instance](analisis-assyifadwi.md), termasuk hasil distribusi request dengan round-robin
   dan evaluasi hasil load test.
2. Membahas keterbatasan simulasi, kebutuhan auto-scaling dan redundansi load balancer, sinkronisasi data, Waiting Room,
   serta pertimbangan biaya untuk TicketGo.

### Amirah Essary Yunsarah Sujuthi

1. Menyusun [analisis skenario 1 instance](analisis-amirah.md) dan membandingkan hasil vertical scaling dengan
   horizontal scaling pada 3 dan 4 instance.
2. Membahas interpretasi hasil load test, keterbatasan simulasi, kebutuhan auto-scaling, serta penerapan scaling pada
   TicketGo.
