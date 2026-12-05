## 3. Analisis Perbandingan Docker Container vs VM - Ditulis Oleh Amirah Essary Yunsarah Sujuthi

Apabila sistem otomasi PT Rvintech Digital Indonesia diterapkan pada layanan cloud, salah satu layanan yang dapat digunakan adalah Amazon Elastic Compute Cloud (AWS EC2). AWS EC2 menyediakan server virtual yang memungkinkan perusahaan menentukan spesifikasi komputasi, sistem operasi, penyimpanan, dan konfigurasi jaringan sesuai kebutuhan.

Berdasarkan implementasi proyek, sistem menjalankan dua aplikasi berbasis Go Fiber, yaitu Kpwdn Bank Indonesia Jawa Timur pada port 8080 dan Kopi Jotos Mojokerto pada port 8081. Selain itu, server menjalankan proses otomasi menggunakan Cron untuk penjadwalan, Rsync untuk pencadangan data, serta Curl untuk melakukan pemeriksaan kesehatan layanan.

### a. Spesifikasi Server yang Dibutuhkan

Berdasarkan kebutuhan aplikasi dan proses otomasi tersebut, terdapat dua alternatif spesifikasi EC2 yang dapat dipertimbangkan:

| Komponen | EC2 t2.micro | EC2 t3.small |
|---|---|---|
| vCPU | 1 | 2 |
| RAM | 1 GB | 2 GB |
| Sistem Operasi | Ubuntu Server 22.04 | Ubuntu Server 22.04 |
| Penyimpanan | EBS gp3 20 GB | EBS gp3 20 GB |
| Region | Singapore | Singapore |
| Metode Pembayaran | On-Demand | On-Demand |

EC2 tipe t2.micro dapat digunakan untuk menjalankan sistem dengan beban kerja ringan karena kebutuhan proyek relatif sederhana, yaitu menjalankan dua aplikasi Go Fiber beserta proses otomasi backup dan health check. Namun, RAM sebesar 1 GB memiliki keterbatasan apabila kedua aplikasi dan proses otomasi berjalan secara bersamaan.

Sementara itu, EC2 tipe t3.small memiliki 2 vCPU dan RAM 2 GB sehingga memberikan kapasitas sumber daya yang lebih memadai untuk menjalankan kedua aplikasi serta proses otomasi. Dengan demikian, t2.micro dapat digunakan untuk pengujian dengan beban rendah, sedangkan t3.small lebih sesuai untuk kebutuhan operasional yang membutuhkan sumber daya lebih stabil.

### b. Estimasi Biaya Free Tier dan Berbayar

Estimasi biaya dihitung berdasarkan penggunaan server selama 730 jam per bulan, dengan asumsi menggunakan region Asia Pacific (Singapore), penyimpanan EBS gp3 sebesar 20 GB, dan satu alamat Public IPv4.

| Komponen | EC2 t2.micro | EC2 t3.small |
|---|---:|---:|
| Biaya EC2 per jam | $0,0146 | $0,0264 |
| Biaya EC2 per bulan | $10,66 | $19,27 |
| EBS gp3 20 GB | $1,92 | $1,92 |
| Public IPv4 | $3,65 | $3,65 |
| **Total per bulan** | **$16,23** | **$24,84** |

Berdasarkan perhitungan tersebut, penggunaan EC2 t2.micro membutuhkan biaya sekitar $16,23 per bulan, sedangkan EC2 t3.small membutuhkan biaya sekitar $24,84 per bulan apabila seluruh manfaat gratis telah berakhir.

Ketentuan AWS Free Tier berbeda berdasarkan waktu pembuatan akun. Pada program lama, akun yang dibuat sebelum 15 Juli 2025 dapat memperoleh penggunaan EC2 t2.micro hingga 750 jam per bulan selama 12 bulan pertama, sesuai ketentuan dan batas penggunaan yang berlaku.

Sementara itu, sejak 15 Juli 2025, AWS menerapkan program Free Tier baru yang memberikan kredit awal sebesar $100 dan kesempatan memperoleh tambahan kredit hingga $100. Program Free Plan berlaku maksimal enam bulan atau sampai kredit habis. Pada program terbaru, t3.small termasuk dalam pilihan instance yang memenuhi syarat, sedangkan t2.micro tidak lagi termasuk dalam daftar instance yang memenuhi syarat.

Perbedaan ketentuan tersebut dapat dilihat pada tabel berikut:

| Kondisi Akun AWS | Instance yang Memenuhi Free Tier | Ketentuan |
|---|---|---|
| Dibuat sebelum 15 Juli 2025 | t2.micro | Hingga 750 jam/bulan selama 12 bulan |
| Dibuat pada atau setelah 15 Juli 2025 | t3.small | Menggunakan kredit Free Tier selama maksimal 6 bulan atau sampai kredit habis |
| Setelah manfaat gratis berakhir | Sesuai instance yang digunakan | Menggunakan tarif On-Demand |

Selain biaya komputasi dan penyimpanan, perusahaan juga perlu memperhatikan biaya transfer data keluar, snapshot, serta layanan pemantauan apabila digunakan. Oleh karena itu, penggunaan sumber daya cloud perlu dipantau agar biaya operasional tetap terkendali.

### c. Analisis Pemilihan Infrastruktur

Berdasarkan perbandingan spesifikasi dan estimasi biaya tersebut, EC2 tipe t2.micro merupakan pilihan yang lebih ekonomis untuk menjalankan sistem otomasi dengan beban kerja ringan. Kapasitas 1 vCPU dan RAM 1 GB dapat digunakan untuk pengujian aplikasi Go Fiber serta proses penjadwalan backup dan health check.

Namun, sistem PT Rvintech Digital Indonesia menjalankan dua aplikasi klien secara bersamaan. Selain itu, terdapat proses pencadangan data menggunakan Rsync dan pemeriksaan kesehatan layanan menggunakan Curl yang dijadwalkan melalui Cron. Kondisi tersebut membutuhkan ketersediaan sumber daya yang cukup agar proses aplikasi dan otomasi tidak saling mengganggu.

EC2 tipe t3.small memiliki 2 vCPU dan RAM 2 GB sehingga lebih sesuai apabila kedua aplikasi dan proses otomasi dijalankan secara bersamaan. Kapasitas tersebut memberikan ruang sumber daya yang lebih besar dibandingkan t2.micro, meskipun biaya bulanannya juga lebih tinggi.

Selain spesifikasi server, kapasitas penyimpanan juga perlu diperhatikan. Pada implementasi proyek, direktori data klien ditempatkan pada `/srv/clients`, hasil pencadangan disimpan pada `/srv/backup`, sedangkan catatan operasional ditempatkan pada `/var/log/rvintech`. Proses backup dijadwalkan setiap satu menit dengan masa retensi tujuh hari. Oleh karena itu, kebutuhan penyimpanan perlu disesuaikan dengan ukuran data masing-masing klien dan jumlah backup yang dihasilkan.

Apabila sistem diterapkan pada lingkungan cloud, Amazon EBS dapat digunakan sebagai penyimpanan persisten untuk instance EC2. Perusahaan juga dapat mempertimbangkan Amazon S3 sebagai penyimpanan backup terpisah agar data pencadangan tidak hanya bergantung pada penyimpanan server utama.

Dengan mempertimbangkan kebutuhan dua aplikasi Go Fiber, proses otomasi, dan pengelolaan data backup, EC2 t3.small lebih direkomendasikan untuk operasional yang membutuhkan kapasitas sumber daya lebih memadai. Sementara itu, EC2 t2.micro tetap dapat digunakan untuk simulasi dan pengujian dengan beban kerja rendah.

Perlu diperhatikan bahwa implementasi proyek kelompok saat ini menggunakan Docker Desktop pada laptop sebagai simulasi lingkungan VM Linux, bukan deployment langsung ke AWS EC2. Oleh karena itu, estimasi biaya tersebut merupakan gambaran apabila sistem benar-benar diterapkan pada infrastruktur cloud. Dengan demikian, pemilihan instance perlu disesuaikan dengan kebutuhan sistem, kapasitas penyimpanan, dan anggaran operasional perusahaan.
