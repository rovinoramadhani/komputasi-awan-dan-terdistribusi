# Jurnal Proses — Tugas 11

## Pemilihan skenario otomasi

- **Skenario dipilih & alasan:** Kami memilih skenario versi sendiri yang menggabungkan *Backup otomatis* dan *Health
  Check periodik*. Hal ini didasari oleh studi kasus PT Rvintech Digital Indonesia yang memiliki proyek dari berbagai
  klien (contoh: Kpwdn Bank Indonesia Jawa Timur dan Kopi Jotos Mojokerto). Skenario ini mensimulasikan bagaimana
  *server* Linux kustom dapat mengurus *backup* harian secara mandiri dan memantau *uptime* aplikasi klien tanpa perlu
  intervensi manual dari tim IT.

## Kendala saat build/run

Selama proses pengerjaan pada tanggal 5 Desember, terdapat beberapa kendala teknis yang cukup menyita waktu:

1. **File 0 Byte:** Saat *build* awal, file `cron/rvintech` dan skrip sempat masuk ke dalam *image* dengan ukuran 0 byte
   karena masalah konflik Git di lokal. Hal ini membuat otomasi sama sekali tidak berjalan.
2. **Docker Cache:** Setelah file diperbaiki, Docker masih menggunakan *cache* lama sehingga perubahan tidak terbaca.
   Kami harus menggunakan *flag* `--no-cache` saat melakukan `docker build` untuk memastikan sistem membangun ulang dari
   nol.
3. **Cron Daemon di Docker:** Kendala terbesar adalah *cron* bawaan Ubuntu 22.04 di dalam Docker seringkali gagal
   mengeksekusi skrip di folder `/etc/cron.d/` karena masalah *environment variable* (`PATH`). Solusinya, kami mengubah
   pendekatan dengan menyuntikkan jadwal langsung ke *root crontab* (`crontab -`) melalui `provision.sh`.
4. **Proses Mematikan Container:** Saat skrip `provision.sh` selesai dijalankan, container langsung mati (karena PID 1
   selesai). Kami harus menambahkan *infinite loop* (`while true; sleep 60`) di akhir skrip agar container tetap hidup
   dan log *snapshot* bisa terus diamati.

## Bukti otomasi berjalan

Berikut adalah dokumentasi visual langkah demi langkah dari praktik yang telah dilakukan, tersimpan di folder `bukti/`:

**1. Proses Build Image**
Proses *build* dilakukan dari nol menggunakan `--no-cache` untuk memastikan tidak ada sisa *cache* dari percobaan
sebelumnya. Gambar ini menunjukkan Ubuntu 22.04 mulai mengunduh dan menginstal paket-paket yang dibutuhkan seperti cron
dan rsync.
![Setup Docker](bukti/1-setup.png)

**2. Inisialisasi Container**
Saat container pertama kali dijalankan, skrip `provision.sh` langsung bekerja. Log menunjukkan proses *seeding*
direktori untuk klien Kpwdn dan Kopi Jotos, pemasangan jadwal cron ke *root crontab*, serta dua aplikasi Go (di port
8080 dan 8081) yang berhasil menyala.
![Docker Running](bukti/2-docker-running.png)

**3. Memastikan Container Berjalan**
Kami mengecek status container menggunakan perintah `docker ps` untuk memastikan simulasi VM ini benar-benar berjalan di
*background* dengan status `Up`.
![Docker PS](bukti/3-docker-ps.png)

**4. Otomasi Berjalan Normal**
Setelah menunggu sekitar satu menit, log *snapshot* di terminal mulai terisi. Terlihat skrip `backup.sh` berhasil
mencadangkan data klien ke direktori `/srv/backup/`, dan skrip `healthcheck.sh` mencatat status `OK` untuk kedua
aplikasi.
![Snapshot Normal](bukti/4-snapshot-docker-normal.png)

**5. Simulasi Service Down (Mematikan Aplikasi)**
Untuk menguji keandalan *health check*, kami membuka terminal baru dan mematikan paksa aplikasi Kpwdn (port 8080)
menggunakan perintah `pkill`.
![Kill Aplikasi](bukti/5-kill-aplikasi-kpwdn.png)

**6. Sistem Mendeteksi Kegagalan**
Satu menit setelah aplikasi dimatikan, *snapshot* log menampilkan peringatan. Status Kpwdn berubah menjadi
`WARN ... TIDAK MERESPONS`, sementara Kopi Jotos tetap `OK`. Ini membuktikan pemantauan bekerja dengan baik.
![Snapshot Kill](bukti/6-snapshot-docker-kill.png)

**7. Pemulihan Service (Recovery)**
Kami menyalakan kembali aplikasi Kpwdn di *background* menggunakan flag `-d` (`detached`). Pada *snapshot* berikutnya,
sistem kembali mendeteksi status `OK`, menandakan sistem berhasil pulih secara mandiri.
![Docker Run Kpwdn](bukti/7-docker-run-kpwdn.png)

## Log Penggunaan AI (Level 2)

> Wajib diisi sesuai kebijakan Level 2 di [`../RUBRIK-UMUM.md`](../RUBRIK-UMUM.md). Tulis "Tidak memakai AI" pada baris
> pertama jika memang tidak dipakai. Hanya untuk brainstorming ide/outline — bukan untuk kode/analisis/teks akhir.

| Tanggal    | Tool AI  | Prompt yang diberikan                                                                                                         | Ringkasan saran/ide AI                                                                                                                                              | Bagaimana diolah jadi tulisan/kode sendiri                                                                                                                                           |
|------------|----------|-------------------------------------------------------------------------------------------------------------------------------|---------------------------------------------------------------------------------------------------------------------------------------------------------------------|--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| 05-12-2026 | DeepSeek | Minta ide skenario otomasi yang relevan untuk PT Rvintech Digital Indonesia yang mengelola banyak proyek klien secara manual. | AI memberikan *outline* ide berupa skenario *auto-provisioning* tenant, manajemen *user*, atau *backup* terjadwal.                                                  | Memilih ide *backup* dan *health check* karena paling sesuai dengan batasan tugas. Struktur folder dan logika skrip ditulis sepenuhnya secara mandiri berdasarkan pemahaman praktik. |
| 05-12-2026 | DeepSeek | Minta saran *outline* pembagian materi agar penulisan `JURNAL.md` tidak tumpang tindih dengan `ANALISIS.md`.                  | AI menyarankan pembagian porsi: Jurnal fokus pada kronologi praktik (*step-by-step*), sedangkan Analisis fokus pada evaluasi kritis (opini) dan perbandingan teori. | Menyusun kerangka jurnal berdasarkan alur praktik yang sebenarnya (termasuk kendala *build* dan *cron*). Untuk analisis, menggunakan gaya esai reflektif sesuai instruksi dosen.     |
| 05-12-2026 | DeepSeek | Minta referensi konsep untuk menjawab soal estimasi biaya AWS EC2 t2.micro jika dipakai untuk deploy skrip otomasi.           | AI memberikan gambaran umum mengenai harga *on-demand* EC2, batas *free tier*, serta komponen biaya tambahan seperti EBS (storage) dan *data transfer*.             | Melakukan pengecekan ulang terkait tarif *on-demand* di AWS, lalu menuliskannya secara mandiri di `jawaban-kelompok.md` beserta estimasi per bulannya dengan perhitungan sendiri.    |
