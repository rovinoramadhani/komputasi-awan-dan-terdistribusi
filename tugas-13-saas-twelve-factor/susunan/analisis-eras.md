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