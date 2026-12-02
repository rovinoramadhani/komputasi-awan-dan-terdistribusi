## Analisis 3 Instance - Ditulis oleh Assyifa Dwi Safitri

Dengan 3 instance, beban trafik dibagi rata ke app1, app2, dan app3. Ibarat ada 30 request yang masuk, masing-masing instance menangani 10 request. Hasil load test menunjukkan hal yang sama: dari 300 request, app1, app2, dan app3 masing-masing menangani tepat 100 request. Pembagian yang sama persis ini terjadi karena Nginx memakai algoritma round-robin secara default, yaitu menyerahkan request secara bergiliran ke setiap backend. Ini menjadi bukti bahwa Load Balancer penting agar beban tidak menumpuk pada salah satu instance.

Sebanyak 300 request berhasil diproses (success rate 100%, gagal 0) dalam waktu 0,70 detik, dengan rata-rata latensi 64,34 ms dan throughput 429,12 request/detik. Latensi tersebut hanya sedikit di atas waktu kerja simulasi pada app.py (time.sleep(0.05) atau 50 ms). Selisih sekitar 14 ms kemungkinan berasal dari proses proxy di Nginx dan pembuatan koneksi, bukan dari antrean di dalam instance.

Namun, hasil tersebut belum tentu bisa dikatakan bagus karena pengujian dilakukan secara lokal menggunakan MacBook M3 Pro dengan RAM 36 GB, dan keempat container (3 app dan 1 Nginx) berbagi satu mesin yang sama. Beban 300 request yang selesai kurang dari 1 detik juga masih sangat jauh dari kasus TicketGo, yaitu 1 juta pengguna dalam 1 menit. Simulasi ini lebih menggambarkan bagaimana trafik dibagi antar-container, mirip dengan konsep distribusi trafik antar-replika pada Kubernetes.

Terdapat beberapa hal yang perlu diperhatikan apabila konsep 3 instance ini diterapkan pada TicketGo:

1. Kapasitas tetap dan manual

Jumlah instance ditentukan di awal dan hanya bisa diubah secara manual melalui docker-compose.yml dan nginx.conf. Saat penjualan tiket dibuka, trafik bisa naik tiba-tiba tanpa bisa diprediksi, sehingga 3 instance bisa langsung kewalahan sebelum developer sempat menambah instance. Di sinilah auto-scaling, seperti pada Kubernetes atau AWS Auto Scaling Group, dibutuhkan untuk menyesuaikan jumlah instance dengan kebutuhan.

2. Nginx sebagai titik tunggal kegagalan

Instance aplikasi sudah ada tiga, tetapi Load Balancer hanya satu. Jika Nginx mati, seluruh aplikasi tidak bisa diakses meskipun ketiga instance sehat. Pada production, Load Balancer sendiri perlu dibuat redundan, misalnya dengan layanan seperti AWS ELB yang tersebar di beberapa zona.

3. Sinkronisasi data

Round-robin hanya aman jika setiap instance bisa menangani request apa pun. Untuk TicketGo, data stok tiket dan sesi pengguna harus disimpan di database atau cache bersama, bukan di memori masing-masing instance. Jika tidak, bisa terjadi tiket terjual ganda atau pengguna kehilangan sesi karena request berikutnya jatuh ke instance lain.

4. Waiting Room

Penambahan instance saja belum cukup untuk menangani kasus TicketGo. Akan lebih baik jika menggunakan Waiting Room seperti yang disediakan Cloudflare untuk membatasi jumlah pengguna yang masuk secara bersamaan.

Dari sisi biaya, ketika trafik sedang sepi, bisa saja satu instance sudah cukup untuk menangani seluruh trafik, sedangkan dua instance lainnya menganggur. Sebaliknya, ketika trafik melonjak, belum tentu 3 instance cukup. Pada layanan pay-as-you-go seperti AWS, instance yang menyala tetapi tidak dipakai secara optimal tetap menghasilkan biaya. Tanpa auto-scaling, perusahaan bisa mengalami pemborosan hanya untuk menangani penjualan tiket dalam satu waktu tertentu.