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