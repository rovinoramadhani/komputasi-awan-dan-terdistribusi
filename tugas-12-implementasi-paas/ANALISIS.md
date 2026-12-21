# Tugas 12 (Pekan 12) - Implementasi PaaS

**Mata Kuliah:** Komputasi Awan dan Terdistribusi

**Kelompok:** Kelompok Belum Ditentukan / Baru

| Nama                           | NIM          | Kontribusi                                                                                                                                                                                              |
|--------------------------------|--------------|---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Rovino Ramadhani               | 103072400031 | Mengimplementasikan kode Flask, melakukan pengujian lokal, mengatasi kendala port, mengonfigurasi dan melakukan deployment ke Render, serta menganalisis perbandingan PaaS, IaaS, dan kontainer kustom. |
| Assyifa Dwi Safitri            | 103072400064 | Menganalisis tanggung jawab pengembang dalam pembuatan, pengujian, dan keamanan aplikasi.                                                                                                               |
| Amirah Essary Yunsarah Sujuthi | 103072400077 | Menganalisis tanggung jawab Render dalam pengelolaan infrastruktur dan konsep Shared Responsibility.                                                                                                    |
| Erastus Liubeta Septian        | 103072400020 | Menganalisis dampak penggunaan library sistem operasi yang tidak didukung PaaS.                                                                                                                         |
## Jawaban Kelompok

1. Url render.com

   https://foodgo-paas.onrender.com

2. Perbandingan tanggung jawab PaaS

Saat pengujian Flask, port 5000 di macOS sudah digunakan aplikasi lain sehingga perlu diganti. Setelah menggunakan
Render, proses deployment terasa lebih cepat karena konfigurasi server sudah banyak ditangani platform.

Jika menggunakan IaaS, server perlu disiapkan, Python diinstal, web server diatur, dan akses jaringan dikonfigurasi
secara manual. Dengan Render, cukup menentukan repository, lokasi aplikasi, serta perintah build dan start. Aplikasi
juga bisa langsung diakses melalui domain publik dengan HTTPS yang dikelola Render.

| Aspek        | Tanggung jawab pengembang    | Tanggung jawab Render                |
|--------------|------------------------------|--------------------------------------|
| Aplikasi     | Membuat dan menguji kode     | Menjalankan aplikasi                 |
| Library      | Memilih library yang aman    | Menginstal library saat build        |
| Server       | Memastikan aplikasi berjalan | Mengelola OS dan patch keamanan      |
| HTTPS        | Memeriksa akses aplikasi     | Mengelola sertifikat HTTPS           |
| Health check | Membuat endpoint `/health`   | Memantau endpoint yang dikonfigurasi |

Pembagian ini disebut Shared Responsibility. Walaupun server dikelola Render, keamanan dan performa aplikasi tetap
menjadi tanggung jawab pengembang. Layanan gratis juga memiliki batas sumber daya sehingga penggunaan library perlu
disesuaikan.

3. Penggunaan library sistem operasi khusus

Jika library yang dibutuhkan tidak didukung PaaS, beberapa fitur bisa gagal atau aplikasi gagal dijalankan sepenuhnya.
Hal ini juga bisa terjadi pada aplikasi berbentuk binary jika masih bergantung pada library sistem tertentu.

IaaS atau kontainer kustom lebih cocok jika aplikasi membutuhkan kontrol atas OS, library, dan jaringan. Namun,
pengelolaan server juga menjadi lebih banyak, termasuk akses SSH, keamanan, dan koneksi database.

Untuk aplikasi sederhana dengan traffic rendah dan kebutuhan publikasi cepat, PaaS lebih praktis selama library dan
sumber daya yang dibutuhkan tersedia. Jika kebutuhan aplikasi semakin kompleks, IaaS atau kontainer kustom bisa
dipertimbangkan karena memberikan kebebasan konfigurasi yang lebih besar.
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
## 2. Tanggung jawab Render pada PaaS - Ditulis Oleh Erastus Liubeta Septian

Pada studi kasus FoodGo, pengembang ingin berfokus menulis kode aplikasi Python (Flask) tanpa mengelola infrastruktur server secara manual. Dengan memilih Render sebagai platform PaaS (*Platform as a Service*), sebagian besar pekerjaan operasional server berpindah dari pengembang ke penyedia platform. Rincian tanggung jawab Render pada deployment FoodGo (`https://foodgo-paas.onrender.com`) adalah sebagai berikut:

### Pengelolaan Server
Render bertanggung jawab menyediakan dan mengelola infrastruktur *compute*, jaringan, serta *routing* publik agar aplikasi dapat diakses melalui internet. Pada konfigurasi layanan FoodGo, Render menjalankan *instance* pada *region* Singapore (*Southeast Asia*) dengan spesifikasi *free tier* `0.1 CPU` dan `512 MB RAM`. Selain itu, Render mengatur *binding* port di sisi produksi serta lapisan *reverse proxy* di depan server aplikasi (`gunicorn`). Hal ini sangat berbeda dibandingkan pengujian lokal di macOS yang sempat mengalami bentrok port 5000 sehingga harus dialihkan ke port 5001, maupun pendekatan IaaS yang mengharuskan pengembang menyewa VM, membuka aturan firewall, dan memasang serta mengonfigurasi *web server*/*reverse proxy* (seperti Nginx) secara manual.

Meskipun demikian, karena menggunakan paket gratis, Render juga memberlakukan batasan layanan: *instance* akan mengalami *spin down* setelah periode tidak aktif, serta tidak menyediakan akses SSH, fitur *scaling*, *one-off jobs*, maupun *persistent disk*.

### Pengelolaan Sistem Operasi (OS) dan Runtime
Render mengelola lapisan sistem operasi dasar, isolasi lingkungan eksekusi (*container* terkelola), *patching* keamanan OS, serta penyediaan *runtime* `Python 3`. Konsekuensinya, tim FoodGo tidak perlu melakukan pembaruan paket sistem secara berkala (seperti `apt update`/`upgrade`), mengatur hak akses user OS, atau melakukan pengerasan (*hardening*) keamanan server layaknya pada IaaS. Sebagai kompromi atas kemudahan tersebut, pengembang tidak memiliki kendali langsung terhadap OS atau instalasi driver/paket sistem level rendah di luar lingkungan standar yang disediakan Render.

### Pengelolaan HTTPS / TLS
Render menangani penyediaan, terminasi, dan perpanjangan sertifikat TLS/HTTPS secara otomatis pada domain publik `https://foodgo-paas.onrender.com`. Dalam skenario IaaS, tahap ini biasanya menuntut konfigurasi manual menggunakan *reverse proxy* ditambah tools seperti Certbot/Let's Encrypt serta penjadwalan pembaruan sertifikat. Dengan Render, trafik menuju aplikasi langsung terenkripsi tanpa konfigurasi sertifikat manual oleh pengembang, sementara pengembang cukup memastikan akses aplikasi melalui HTTPS berjalan normal.

### Proses Build dan Deployment
Render mengotomatisasi alur *build* dan *start* langsung dari repository GitHub (`rovinoramadhani/komputasi-awan-dan-terdistribusi`, *branch* `main`). Berdasarkan konfigurasi yang ditetapkan pada *dashboard* Render:
- **Root Directory:** `tugas-12-implementasi-paas/app/`
- **Build Command:** `pip install -r requirements.txt` (menginstal `flask==3.0.3` dan `gunicorn==22.0.0`)
- **Start Command:** `gunicorn app:app`

Setiap proses deployment dilakukan dalam lingkungan *build* yang konsisten oleh Render sebelum aplikasi dijalankan menggunakan Gunicorn sebagai WSGI server produksi (menggantikan *development server* bawaan Flask). Walaupun otomatisasi eksekusinya ditangani platform, keberhasilan *build* tetap bergantung pada ketepatan isi `requirements.txt`, *Root Directory*, dan perintah *build/start* yang ditentukan pengembang.

### Health Check
Pada bagian pengaturan lanjutan (*Advanced*), *Health Check Path* diatur ke `/health`. Render bertanggung jawab mengirimkan permintaan HTTP secara berkala ke *endpoint* tersebut untuk memastikan *instance* aplikasi hidup dan siap menerima trafik, termasuk saat memvalidasi hasil deployment. Namun, cakupan pemeriksaan Render terbatas pada responsivitas HTTP dari *endpoint* yang dikonfigurasi. Karena implementasi `/health` di `app/app.py` hanya mengembalikan JSON `{"status": "ok", "timestamp": ...}`, status sehat dari Render hanya membuktikan proses Flask/Gunicorn masih berjalan—bukan menjamin kesehatan seluruh logika bisnis atau layanan eksternal (misalnya basis data) apabila aplikasi FoodGo dikembangkan lebih lanjut.

### Kaitan dengan Konsep Shared Responsibility
Pembagian tugas di atas mencerminkan model **Shared Responsibility** (*tanggung jawab bersama*) pada layanan *cloud* PaaS:
- **Tanggung jawab Render (*security and operation of the platform*):** mencakup infrastruktur fisik dan virtual, jaringan serta *routing* eksternal, *patching* keamanan OS, *runtime* Python, pengelolaan sertifikat HTTPS, eksekusi pipeline *build/start*, dan mekanisme pemantauan *health check*.
- **Tanggung jawab pengembang (*security and operation in the platform*):** tetap mencakup penulisan dan keamanan kode aplikasi Flask, pemilihan versi library yang aman pada `requirements.txt`, ketepatan konfigurasi deployment (*Root Directory*, perintah *build/start*, variabel lingkungan/rahasia), serta keakuratan logika pada *endpoint* `/health`.

Dengan kata lain, PaaS mengurangi beban operasional infrastruktur secara signifikan, tetapi tidak menghapus tanggung jawab pengembang atas kualitas, keamanan, dan perilaku aplikasi yang dijalankan di atas platform tersebut.
## 3. Dampak library sistem operasi yang tidak didukung - Ditulis Oleh Assyifa Dwi Safitri

Pada PaaS, sistem operasi dan lingkungan runtime dikelola penuh oleh penyedia layanan. Pengembang hanya mengunggah kode dan daftar dependensi, tetapi tidak memiliki akses root untuk memasang paket sistem operasi secara bebas (misalnya melalui `apt-get`). Selama aplikasi hanya membutuhkan library Python murni, hal ini tidak menjadi masalah. Kendala muncul ketika aplikasi bergantung pada library tingkat sistem operasi, seperti Tesseract OCR untuk pengenalan teks pada gambar (OCR), wkhtmltopdf untuk membuat PDF, `libGL` yang dibutuhkan OpenCV, atau driver khusus seperti CUDA untuk GPU.

Pada aplikasi FoodGo, dependensi yang dipakai hanya Flask 3.0.3 dan Gunicorn 22.0.0 (dapat dilihat pada file `requirements.txt`). Keduanya dipasang melalui `pip install -r requirements.txt` dan tidak membutuhkan paket sistem operasi tambahan. Karena itu, FoodGo berhasil di-deploy di Render dan dapat diakses melalui https://foodgo-paas.onrender.com tanpa perlu mengatur sistem operasi server.

Situasinya akan berbeda jika FoodGo dikembangkan lebih lanjut, misalnya dengan fitur membaca struk pesanan menggunakan Tesseract OCR atau mencetak invoice PDF dengan wkhtmltopdf. Kedua fitur itu membutuhkan program di tingkat OS. Jika tidak dapat dipasang di lingkungan PaaS, build akan gagal atau fitur tersebut error saat dijalankan. Dampaknya, pengembang harus menelusuri penyebab kegagalan, mencari library alternatif yang murni Python, atau mengubah desain fitur, sehingga waktu pengembangan bertambah.

IaaS atau kontainer custom (Tugas 11) lebih tepat dibanding PaaS ketika:
1. aplikasi membutuhkan paket atau driver OS yang tidak dapat dipasang di PaaS;
2. kelompok perlu mengontrol versi OS, kernel, atau konfigurasi jaringan secara detail;
3. aplikasi membutuhkan perangkat khusus seperti GPU.

Pada IaaS, kelompok bebas memasang library apa pun, tetapi tanggung jawab patching OS, keamanan server, dan konfigurasi web server berpindah kembali ke kelompok (sesuai konsep Shared Responsibility). Alternatif tengahnya adalah memakai kontainer Docker yang menyertakan library OS yang dibutuhkan, lalu menjalankannya di platform yang mendukung kontainer.

Dengan demikian, PaaS seperti Render cocok untuk FoodGo pada kondisinya sekarang karena dependensinya sederhana. Namun, jika kebutuhan library sistem operasi bertambah, pemeriksaan kompatibilitas sebelum deployment diperlukan, dan perpindahan ke IaaS atau kontainer custom perlu dipertimbangkan.
## 4. Perbandingan PaaS dengan IaaS dan kontainer kustom - Ditulis Oleh Rovino Ramadhani

PaaS seperti Render lebih praktis untuk aplikasi yang perlu cepat dipublikasikan. Pengembang cukup mengatur repository,
bahasa pemrograman, serta perintah build dan start. Namun, kebebasan konfigurasi server mengikuti batasan platform.

IaaS atau kontainer kustom lebih cocok ketika aplikasi membutuhkan library sistem khusus, pengaturan jaringan, atau
lingkungan yang lebih kompleks. Kontainer kustom memudahkan pengaturan dependensi dan pemindahan aplikasi ke server yang
kompatibel. Jika dibutuhkan kontrol langsung atas sistem operasi atau driver, IaaS lebih sesuai.

Konsekuensinya, penggunaan IaaS menambah pekerjaan dalam pengelolaan server, seperti konfigurasi SSH, pembaruan
keamanan, monitoring, dan backup. Jika database berada di server terpisah, latensi koneksi juga perlu diperhatikan.

Untuk aplikasi dengan trafik rendah dan kebutuhan konfigurasi sederhana, PaaS lebih efisien selama sumber daya dan
library yang tersedia mencukupi. Jika kebutuhan aplikasi semakin kompleks, IaaS atau kontainer kustom dapat
dipertimbangkan sesuai kebutuhan kontrol dan kemampuan pengelolaan server.
## Kesimpulan Kelompok

Implementasi PaaS menggunakan Render mempermudah proses deployment aplikasi Flask karena pengembang tidak perlu mengatur
sistem operasi, web server, dan HTTPS secara manual. Namun, keamanan kode, pemilihan library, dan performa aplikasi
tetap menjadi tanggung jawab pengembang sesuai konsep Shared Responsibility.

PaaS cocok untuk aplikasi yang perlu cepat dipublikasikan dengan konfigurasi sederhana. Jika aplikasi membutuhkan
library sistem khusus atau kontrol server yang lebih luas, IaaS atau kontainer kustom dapat menjadi pilihan.
Konsekuensinya, pengelolaan infrastruktur membutuhkan lebih banyak konfigurasi dan pemeliharaan.

