# Tugas 12 (Pekan 12) - Implementasi PaaS

**Mata Kuliah:** Komputasi Awan dan Terdistribusi

**Kelompok:** Kelompok Belum Ditentukan / Baru

| Nama                           | NIM          | Kontribusi                                                                                                                                                                                              |
|--------------------------------|--------------|---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Rovino Ramadhani               | 103072400031 | Mengimplementasikan kode Flask, melakukan pengujian lokal, mengatasi kendala port, mengonfigurasi dan melakukan deployment ke Render, serta menganalisis perbandingan PaaS, IaaS, dan kontainer kustom. |
| Assyifa Dwi Safitri            | 103072400064 | Menganalisis tanggung jawab pengembang dalam pembuatan, pengujian, dan keamanan aplikasi.                                                                                                               |
| Amirah Essary Yunsarah Sujuthi | 103072400077 | Menganalisis tanggung jawab Render dalam pengelolaan infrastruktur dan konsep Shared Responsibility.                                                                                                    |
| Erastus Liubeta Septian        | 103072400020 | Menganalisis dampak penggunaan library sistem operasi yang tidak didukung PaaS.                                                                                                                         |
## 1. Analisis Factor I - Codebase - Ditulis Oleh Assyifa Dwi Safitri

Bahas penggunaan Git, pengelolaan satu codebase, serta hubungan antara bad_app.py dan fixed_app.py. Jelaskan apakah
ditemukan pelanggaran Codebase dan bagaimana pengelolaan repository yang sesuai.
## 2. Analisis Factor II - Dependencies - Ditulis Oleh Amirah Essary Yunsarah Sujuthi

Bahas penggunaan library requests pada bad_app.py, masalah dependency yang belum dikunci versinya, serta manfaat
requirements.txt dan virtual environment.
## 3. Analisis Factor III - Config - Ditulis Oleh Erastus Liubeta Septian

Bahas pelanggaran konfigurasi pada DATABASE_URL, PAYMENT_API_KEY, URL payment gateway, dan LOG_PATH. Jelaskan alasan
konfigurasi tersebut perlu dipindahkan ke environment variable.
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
## Kesimpulan Kelompok

Hasil audit menunjukkan bahwa `bad_app.py` memiliki pelanggaran pada Factor II - Dependencies dan Factor III - Config.
Library `requests` belum dikunci versinya, sedangkan kredensial, endpoint, dan path log masih ditulis langsung dalam
kode. Pada Factor I - Codebase, belum ditemukan bukti pelanggaran dari kode saja.

Perbaikan melalui `fixed_app.py` dilakukan dengan memindahkan konfigurasi ke environment variable dan mengunci versi
dependency dalam `requirements.txt`. Pengujian lokal berhasil dijalankan tanpa error setelah dependency dan environment
variable disiapkan.

Penerapan prinsip Twelve-Factor App membantu menjaga konsistensi dependency dan mempermudah pemindahan aplikasi ke
lingkungan lain. File `bad_app.py` tetap dipertahankan sebagai bukti sebelum perbaikan.
