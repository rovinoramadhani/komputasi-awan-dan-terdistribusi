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