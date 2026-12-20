# Laporan Audit Twelve-Factor App - `bad_app.py`

**Kelompok:** Kelompok Belum Ditentukan / Baru

| Nama                           | NIM          |
|--------------------------------|--------------|
| Rovino Ramadhani               | 103072400031 |
| Assyifa Dwi Safitri            | 103072400064 |
| Amirah Essary Yunsarah Sujuthi | 103072400077 |
| Erastus Liubeta Septian        | 103072400020 |

## Factor I - Codebase

**Temuan:** Belum ada bukti pelanggaran Codebase dari isi `bad_app.py`. File `bad_app.py` dan `fixed_app.py` merupakan
versi sebelum dan sesudah perbaikan aplikasi yang sama. Pengelolaan codebase tetap perlu diperiksa melalui Git.

**Perbaikan:** Simpan kedua file dalam repository yang sama. Pertahankan `bad_app.py` sebagai bukti sebelum audit dan
gunakan `fixed_app.py` sebagai hasil perbaikan.

## Factor II - Dependencies

**Temuan:** Library `requests` digunakan untuk mengirim notifikasi pembayaran, tetapi versinya belum dikunci dalam file
dependency.

**Perbaikan:** Menambahkan `requirements.txt` dengan isi berikut.

```text
requests==2.32.5
```

Virtual environment digunakan untuk mengisolasi dependency, sedangkan versi yang dikunci membantu menjaga konsistensi
instalasi.

## Factor III - Config

**Temuan 1:** `DATABASE_URL` dan `PAYMENT_API_KEY` ditulis langsung dalam kode. URL payment gateway juga ditulis
langsung di dalam fungsi `kirim_notifikasi_pembayaran`.

**Perbaikan 1:** Konfigurasi dipindahkan ke environment variable `DATABASE_URL`, `PAYMENT_API_KEY`, dan
`PAYMENT_API_URL`. Aplikasi membaca nilainya melalui `os.environ`.

**Temuan 2:** `LOG_PATH` menggunakan path lokal macOS yang menunjuk ke direktori milik developer tertentu. Path tersebut
berpotensi gagal ketika aplikasi dijalankan di lingkungan lain.

**Perbaikan 2:** Menggunakan environment variable `LOG_PATH` agar lokasi file log dapat disesuaikan dengan lingkungan
tempat aplikasi dijalankan.

![Pengaturan environment variable](bukti/1-setup-environment.png)

Pengaturan environment variable dilakukan melalui Terminal menggunakan nilai simulasi.

![Hasil menjalankan fixed_app.py](bukti/2-run-app.png)

`fixed_app.py` berhasil dijalankan tanpa error setelah environment variable disiapkan. Pengujian ini belum mencakup
koneksi langsung ke database atau payment gateway.

## Ringkasan Perubahan di `fixed_app.py`

1. Membaca konfigurasi database melalui `DATABASE_URL`.
2. Membaca API key melalui `PAYMENT_API_KEY`.
3. Membaca endpoint payment gateway melalui `PAYMENT_API_URL`.
4. Membaca lokasi log melalui `LOG_PATH`.
5. Menghindari pencetakan kredensial database ke Terminal.
6. Menambahkan batas waktu request ke payment gateway.
7. Mengunci versi `requests` melalui `requirements.txt`.
