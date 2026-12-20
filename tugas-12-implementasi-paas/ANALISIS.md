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

Bahas kode Flask, library, pengujian lokal, keamanan aplikasi, dan konfigurasi deployment.
## 2. Tanggung jawab Render pada PaaS - Ditulis Oleh Erastus Liubeta Septian

Bahas pengelolaan server, OS, HTTPS, proses build, dan health check. Kaitkan dengan konsep Shared Responsibility.
## 3.Dampak library sistem operasi yang tidak didukung - Ditulis Oleh Assyifa Dwi Safitri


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

