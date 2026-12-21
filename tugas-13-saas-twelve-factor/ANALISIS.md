# Tugas 13 (Pekan 13) - SaaS & Twelve-Factor App

**Mata Kuliah:** Komputasi Awan dan Terdistribusi

**Kelompok:** Kelompok Belum Ditentukan / Baru

| Nama                           | NIM          | Kontribusi                                                                                                                                                                       |
|--------------------------------|--------------|----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Rovino Ramadhani               | 103072400031 | Mengimplementasikan fixed_app.py, mengunci dependency melalui requirements.txt, mengatur environment variable, melakukan pengujian aplikasi, serta menganalisis hasil perbaikan. |
| Assyifa Dwi Safitri            | 103072400064 | Menganalisis Factor I - Codebase, termasuk pengelolaan repository Git dan hubungan antara bad_app.py dengan fixed_app.py.                                                        |
| Amirah Essary Yunsarah Sujuthi | 103072400077 | Menganalisis Factor II - Dependencies, termasuk penggunaan library requests, penguncian versi, dan isolasi virtual environment.                                                  |
| Erastus Liubeta Septian        | 103072400020 | Menganalisis Factor III - Config, termasuk kredensial, endpoint payment gateway, dan path log yang ditulis langsung dalam kode.                                                  |
## 1. Analisis Factor I - Codebase - Ditulis Oleh Assyifa Dwi Safitri

Factor I - Codebase pada Twelve-Factor App menyatakan bahwa sebuah aplikasi memiliki satu codebase yang dilacak dalam version control, sedangkan deploy-nya bisa banyak, misalnya pengembangan, pengujian, dan produksi. Semua deploy berasal dari codebase yang sama dan hanya konfigurasinya yang berbeda. Dalam proyek ini, Git digunakan untuk mencatat perubahan dalam bentuk commit, siapa yang membuatnya, dan kapan dibuat. Dengan begitu kode dapat dikembalikan ke kondisi sebelumnya dan kontribusi tiap anggota kelompok dapat ditelusuri.

Hubungan antara `bad_app.py` dan `fixed_app.py` adalah hubungan sebelum dan sesudah perbaikan pada aplikasi yang sama. Keduanya memiliki fungsi `kirim_notifikasi_pembayaran` dan `catat_log` serta alur utama yang sama. Yang berubah hanya cara aplikasi memperoleh konfigurasinya. Di `bad_app.py`, `DATABASE_URL`, `PAYMENT_API_KEY`, URL payment gateway, dan `LOG_PATH` ditulis langsung dalam kode. Di `fixed_app.py`, nilai-nilai itu dibaca dari environment variable melalui `os.environ`. `fixed_app.py` juga menambahkan `timeout` pada request dan tidak lagi mencetak `DATABASE_URL` ke Terminal. Sesuai ketentuan tugas, `bad_app.py` tidak diubah dan dipertahankan sebagai bukti kondisi awal. Keduanya disimpan dalam satu repository, di folder `app/` bersama `requirements.txt`, tanpa membuat repository terpisah untuk versi perbaikan.

Dari hasil pemeriksaan, **tidak ditemukan pelanggaran Factor I - Codebase**. Pelanggaran Codebase menyangkut cara repository dikelola, misalnya satu aplikasi yang tersebar di banyak repository atau kode yang disalin dan dimodifikasi terpisah untuk tiap lingkungan, sehingga tidak terlihat dari isi `bad_app.py`. Pelanggaran yang ditemukan ada pada Factor II (dependency `requests` belum dikunci versinya) dan Factor III (kredensial, endpoint payment gateway, dan path log ditulis langsung dalam kode).

Meski begitu, isi `bad_app.py` menunjukkan risiko dalam pengelolaan repository. Kredensial database dan API key di dalamnya ikut tersimpan di riwayat Git begitu file di-commit. Memindahkan nilai itu ke environment variable di `fixed_app.py` tidak menghapus jejaknya dari commit lama. Dalam proyek nyata, kredensial seperti itu harus dianggap bocor dan diganti (rotasi). Pada tugas ini nilainya hanya contoh simulasi. Pengelolaan repository yang sesuai adalah sebagai berikut.

1. **Satu repository untuk satu aplikasi.** Perbaikan tidak dipisahkan ke repository lain.
2. **Commit yang terpisah dan jelas.** Kondisi awal dan hasil perbaikan dicatat dalam commit berbeda dengan pesan deskriptif, misalnya `audit: tambah bad_app.py sebagai bukti before` dan `fix: tambah fixed_app.py dan requirements.txt`. Commit history ini juga menjadi bukti proses dan kontribusi kelompok.
3. **Kode yang sama untuk semua deploy.** Perbedaan antar lingkungan diatur lewat environment variable, bukan dengan menyalin atau mengubah kode, seperti yang diterapkan di `fixed_app.py`.
4. **Rahasia tidak masuk repository.** Kredensial tidak di-commit, sedangkan berkas seperti `.env` dan folder `.venv` dimasukkan ke `.gitignore`.

Menyimpan `bad_app.py` dan `fixed_app.py` berdampingan dilakukan karena kebutuhan tugas, agar kondisi sebelum dan sesudah dapat dinilai. Pada proyek nyata, versi lama cukup ditelusuri melalui riwayat commit atau tag Git, sehingga hanya ada satu file aplikasi yang aktif.

Dengan demikian, tidak ada pelanggaran Codebase pada hasil audit. Agar tetap sesuai prinsip, kelompok mempertahankan satu repository, mencatat perubahan melalui commit yang jelas, dan memakai codebase yang sama untuk semua lingkungan.
## 2. Analisis Factor II - Dependencies - Ditulis Oleh Amirah Essary Yunsarah Sujuthi

Pada file `bad_app.py`, kami menemukan penggunaan library `requests` pada fungsi `kirim_notifikasi_pembayaran()` untuk mengirimkan data pembayaran ke payment gateway melalui `requests.post()`. Namun, library tersebut belum dicantumkan dalam file dependensi dan belum ditentukan versi yang digunakan.

Permasalahan ini dapat menyebabkan aplikasi yang berjalan di laptop pengembang belum tentu dapat berjalan di perangkat lain atau server. Hal tersebut terjadi karena setiap perangkat belum tentu memiliki library `requests` dengan versi yang sama atau bahkan belum menginstalnya. Perbedaan versi juga dapat menimbulkan masalah kompatibilitas saat aplikasi dijalankan.

Saat melakukan pengujian awal pada `fixed_app.py`, kami mengalami kendala berupa `ModuleNotFoundError` karena library `requests` belum terinstal. Untuk mengatasinya, kami mencantumkan `requests==2.32.5` pada file `requirements.txt`, kemudian menginstalnya melalui perintah `pip install -r requirements.txt` di dalam virtual environment.

Penggunaan `requirements.txt` memudahkan kami mengetahui library yang dibutuhkan aplikasi beserta versinya. Dengan mengunci versi `requests`, setiap anggota kelompok dapat menggunakan versi yang sama tanpa harus menentukan atau menginstalnya secara manual satu per satu.

Kami juga menggunakan virtual environment (`.venv`) agar library yang digunakan pada proyek FoodGo terpisah dari library milik proyek lain. Dengan demikian, perubahan versi library pada proyek lain tidak memengaruhi lingkungan aplikasi FoodGo. Setelah dependensi terinstal dan konfigurasi yang diperlukan telah diatur, kami berhasil menjalankan `fixed_app.py` tanpa error.

Perbaikan ini sesuai dengan prinsip Factor II - Dependencies, yaitu setiap dependensi yang dibutuhkan aplikasi harus dicantumkan secara jelas dan diisolasi agar aplikasi tidak bergantung pada library yang sudah tersedia di perangkat pengembang.
## 3. Analisis Factor III - Config - Ditulis Oleh Erastus Liubeta Septian

Prinsip **Factor III — Config** pada *Twelve-Factor App* memisahkan kode aplikasi dari konfigurasi yang berubah antar lingkungan dengan menyimpannya di *environment variable*, bukan ditulis langsung (*hardcoded*) di dalam kode. Hasil audit `app/bad_app.py` menemukan empat pelanggaran utama yang telah diperbaiki pada `app/fixed_app.py`:

### Pelanggaran dan Perbaikan
| Konfigurasi | Temuan di `bad_app.py` | Perbaikan di `fixed_app.py` |
| :--- | :--- | :--- |
| `DATABASE_URL` | `postgresql://admin:SuperSecret123@db.internal.foodgo.com:5432/orders` (baris 14) & dicetak ke terminal (baris 36) | Dibaca via `os.environ["DATABASE_URL"]` (baris 14); kredensial tidak lagi dicetak (baris 37) |
| `PAYMENT_API_KEY` | Kunci `sk_live_4f9a8b2c1d3e4f5a6b7c8d9e0f1a2b3c` tertanam (baris 15, dipakai baris 24) | Dibaca via `os.environ["PAYMENT_API_KEY"]` (baris 15) |
| URL *payment gateway* | `https://api.paymentgateway.example.com/v1/notify` tertanam di fungsi (baris 23) | Dipisah ke `os.environ["PAYMENT_API_URL"]` (baris 16) + `timeout=10` (baris 26) |
| `LOG_PATH` | *Path* lokal `/Users/developer-a/foodgo/logs/app.log` (baris 17, dipakai baris 31) | Dibaca via `os.environ["LOG_PATH"]` (baris 17) + `encoding="utf-8"` (baris 32) |

### Alasan Pemindahan ke *Environment Variable*
- **Keamanan data sensitif:** kredensial (`DATABASE_URL`, `PAYMENT_API_KEY`) tidak masuk ke kode sumber maupun riwayat Git, serta tidak lagi tercetak di terminal atau log.
- **Rotasi kunci & fleksibilitas *endpoint*:** pergantian API key atau perubahan alamat/versi API *payment gateway* cukup dilakukan lewat variabel lingkungan tanpa mengedit kode dan membangun ulang (cukup *restart* proses karena `os.environ[...]` dibaca saat aplikasi mulai).
- **Portabilitas lintas mesin dan OS:** aplikasi tidak lagi bergantung pada direktori lokal milik satu pengguna macOS atau *host* internal tertentu.
- **Satu *codebase* untuk banyak lingkungan:** kode yang sama dapat dipakai di *development*, *staging*, dan produksi cukup dengan mengganti nilai variabel lingkungan.
- **Perilaku *fail-fast*:** `os.environ[...]` langsung menghentikan aplikasi dengan `KeyError` bila konfigurasi wajib belum disetel, sehingga kesalahan cepat terdeteksi.

### Skenario Kegagalan Konkret jika Tetap *Hardcoded*
- **Kebocoran kredensial di repository publik:** *password* database (`SuperSecret123`) dan `PAYMENT_API_KEY` berpola produksi (`sk_live_...`) langsung terekspos di riwayat Git meski dihapus pada *commit* berikutnya, sehingga rentan disalahgunakan.
- **Gagal jalan di mesin atau server lain:** *path* `/Users/developer-a/foodgo/logs/` tidak tersedia di Windows, user macOS lain, maupun server Linux, sehingga `catat_log` gagal dengan `FileNotFoundError` atau `PermissionError`; *host* `db.internal.foodgo.com` juga tidak terjangkau di laptop developer.
- **Risiko salah lingkungan pengujian:** tanpa `PAYMENT_API_URL` dan `PAYMENT_API_KEY` terpisah, pengujian lokal berisiko menembak layanan produksi alih-alih *sandbox*.

### Validasi Pengujian Lokal
Pada `bukti/1-setup-environment.png`, keempat variabel diatur melalui `export` di Terminal dengan nilai simulasi (termasuk `DATABASE_URL="postgresql://user:password@localhost:5432/orders"`, `PAYMENT_API_KEY="dummy_api_key"`, dan `LOG_PATH="$PWD/app.log"`). Saat dijalankan (`bukti/2-run-app.png`), `fixed_app.py` menampilkan `"Konfigurasi database siap digunakan."` dan menulis `"Aplikasi dimulai"` ke `app/app.log`.
Catatan batas: direktori induk `LOG_PATH` tetap harus tersedia (karena `fixed_app.py` belum memakai `os.makedirs`), dan koneksi nyata ke database maupun *payment gateway* belum diuji. Selain itu, menjalankan `fixed_app.py` sebelum mengatur *environment variable* akan memicu `KeyError` sesuai sifat *fail-fast* `os.environ[...]`.

### Kesimpulan
Memindahkan `DATABASE_URL`, `PAYMENT_API_KEY`, URL *payment gateway*, dan `LOG_PATH` ke *environment variable* membuat aplikasi lebih aman, portabel, dan sesuai dengan prinsip Factor III *Twelve-Factor App*.
Dengan pendekatan ini, risiko kebocoran kredensial dan masalah *"kerja di laptop saya, error di server"* dapat ditekan karena perubahan konfigurasi tidak lagi menuntut perubahan pada kode sumber.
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
