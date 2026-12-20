## 4. Analisis Implementasi dan Validasi Perbaikan - Ditulis Oleh Rovino Ramadhani

Perbaikan `bad_app.py` dilakukan dengan membuat `fixed_app.py` tanpa mengubah file awal. Fokus perbaikan meliputi
konfigurasi, dependency, dan pengujian aplikasi pada lingkungan lokal.

Perubahan konfigurasi yang diterapkan dapat dilihat pada tabel berikut.

| Konfigurasi       | Sebelum Perbaikan                              | Setelah Perbaikan                                  |
|-------------------|------------------------------------------------|----------------------------------------------------|
| `DATABASE_URL`    | URL dan kredensial ditulis langsung dalam kode | Dibaca dari environment variable                   |
| `PAYMENT_API_KEY` | API key disimpan dalam kode                    | Dibaca dari environment variable                   |
| `PAYMENT_API_URL` | Endpoint ditulis langsung dalam fungsi         | Dibaca dari environment variable                   |
| `LOG_PATH`        | Menggunakan path lokal macOS                   | Lokasi log ditentukan melalui environment variable |

Selain konfigurasi, dependency `requests` dikunci melalui `requirements.txt` dengan versi `2.32.5`. Virtual environment
digunakan agar dependency aplikasi terpisah dari Python sistem.

Proses validasi dilakukan melalui beberapa tahap.

1. Mengaktifkan virtual environment dan memasang dependency dari `requirements.txt`.
2. Mengatur empat environment variable melalui Terminal menggunakan nilai simulasi.
3. Menjalankan `fixed_app.py` untuk memeriksa apakah konfigurasi dapat dibaca.
4. Memastikan program selesai tanpa error dan file log dapat ditulis.

Saat pengujian awal, muncul error `ModuleNotFoundError` karena library `requests` belum terinstal. Kendala ini
diselesaikan dengan memasang dependency pada virtual environment.

Setelah perbaikan, program menampilkan pesan `Konfigurasi database siap digunakan.` Hasil ini menunjukkan bahwa aplikasi
dapat membaca konfigurasi dan menjalankan proses utama. Koneksi langsung ke database dan payment gateway belum diuji.

Dari hasil pengujian, penggunaan environment variable membuat konfigurasi lebih fleksibel untuk lingkungan yang berbeda.
Penguncian dependency juga membantu menjaga konsistensi versi library ketika aplikasi dijalankan kembali.