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