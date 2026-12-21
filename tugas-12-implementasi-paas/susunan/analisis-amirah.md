## 1. Tanggung jawab pengembang pada PaaS - Ditulis Oleh Amirah Essary Yunsarah Sujuthi

Pada implementasi FoodGo menggunakan Render, kami bertanggung jawab dalam menyiapkan aplikasi hingga dapat diakses secara publik. Beberapa hal yang kami kerjakan meliputi pengembangan kode Flask, pengelolaan library, pengujian lokal, keamanan aplikasi, dan konfigurasi deployment.

### a. Pengembangan Kode Flask
Kami melengkapi kode aplikasi pada file `app.py` menggunakan framework Flask. Pada aplikasi tersebut, kami membuat dua endpoint, yaitu `/` untuk menampilkan identitas anggota kelompok dan waktu server, serta `/health` untuk mengembalikan status `ok` dan `timestamp` dalam format JSON. Endpoint `/health` juga kami gunakan pada konfigurasi Health Check Path di Render agar kondisi aplikasi dapat diperiksa secara berkala. Apabila terdapat kesalahan pada fungsi atau respons yang dihasilkan, perbaikannya tetap menjadi tanggung jawab kami sebagai pengembang.

### b. Pengelolaan Library dan Dependensi
Kami mencantumkan `Flask==3.0.3` dan `Gunicorn==22.0.0` pada file `requirements.txt`. Flask digunakan untuk membangun aplikasi web, sedangkan Gunicorn digunakan untuk menjalankan aplikasi pada lingkungan produksi. Penentuan versi library membantu menjaga konsistensi dependensi yang digunakan saat pengujian lokal dan deployment. Meskipun Render menginstal dependensi secara otomatis, kami tetap perlu memastikan seluruh library yang dibutuhkan telah dicantumkan dan sesuai dengan kebutuhan aplikasi.

### c. Pengujian Lokal
Sebelum melakukan deployment, kami menjalankan aplikasi secara lokal menggunakan virtual environment (`venv`). Saat pengujian di macOS, kami mengalami kendala karena port `5000` telah digunakan oleh aplikasi lain. Kendala tersebut kami atasi dengan menjalankan perintah `PORT=5001 python3 app.py`.

Setelah mengganti port, aplikasi berhasil diakses melalui `http://127.0.0.1:5001` dan menampilkan identitas anggota kelompok beserta waktu server. Penggunaan environment variable `PORT` memudahkan kami menyesuaikan port tanpa harus mengubah kode program.

### d. Keamanan Aplikasi
Pada pengujian lokal, aplikasi dijalankan dengan kondisi `Debug mode: off`. Kami juga menerima peringatan pada terminal bahwa server bawaan Flask hanya ditujukan untuk pengembangan. Oleh karena itu, kami menggunakan Gunicorn untuk menjalankan aplikasi saat deployment di Render.

Aplikasi yang kami buat belum menggunakan database maupun API key sehingga belum memerlukan penyimpanan kredensial. Apabila nantinya dibutuhkan, kami dapat memanfaatkan fitur Environment Variables pada Render untuk menghindari penyimpanan informasi sensitif secara langsung di dalam kode program. Keamanan kode dan dependensi tetap menjadi tanggung jawab kami meskipun Render telah menyediakan HTTPS.

### e. Konfigurasi Deployment
Kami menghubungkan repository GitHub dengan layanan Web Service pada Render menggunakan branch `main`, runtime Python 3, dan region Singapore. Kami memilih paket Free karena sumber daya yang tersedia sudah mencukupi untuk menjalankan aplikasi sederhana yang kami buat.

Adapun konfigurasi yang kami gunakan adalah sebagai berikut.
| Komponen | Konfigurasi |
|---|---|
| Root Directory | `tugas-12-implementasi-paas/app/` |
| Build Command | `pip install -r requirements.txt` |
| Start Command | `gunicorn app:app` |
| Health Check Path | `/health` |

Root Directory kami sesuaikan dengan lokasi file aplikasi di dalam repository agar Render dapat menemukan `app.py` dan `requirements.txt`. Kami juga menentukan perintah instalasi dependensi dan perintah untuk menjalankan aplikasi. Setelah proses deployment selesai, aplikasi berstatus `Live` dan berhasil kami akses melalui [https://foodgo-paas.onrender.com](https://foodgo-paas.onrender.com).

Dibandingkan dengan IaaS pada Tugas 11, penggunaan Render mempermudah proses deployment karena kami tidak perlu mengatur sistem operasi server, melakukan patching keamanan, maupun memasang sertifikat HTTPS secara manual. Dalam penerapan *Shared Responsibility*, kami bertanggung jawab atas aplikasi yang dikembangkan, sedangkan Render menangani infrastruktur yang digunakan untuk menjalankan aplikasi tersebut.