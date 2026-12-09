# Tugas 10 (Pekan 10) - Arsitektur Cloud yang Skalabel

**Mata Kuliah:** Komputasi Awan dan Terdistribusi

**Kelompok:** Kelompok Belum Ditentukan / Baru

| Nama                           | NIM          | Kontribusi                                                                                                                                   |
|--------------------------------|--------------|----------------------------------------------------------------------------------------------------------------------------------------------|
| Rovino Ramadhani               | 103072400031 | Implementasi teknis (Dockerfile, provision.sh, skrip otomasi), pengambilan bukti (screenshot), penyusunan jurnal, dan analisis implementasi. |
| Assyifa Dwi Safitri            | 103072400064 | Analisis model IaaS.                                                                                                                         |
| Amirah Essary Yunsarah Sujuthi | 103072400077 | Analisis perbandingan Docker Container vs VM.                                                                                                |
| Erastus Liubeta Septian        | 103072400020 | Analisis biaya AWS.                                                                                                                          |
## Jawaban Kelompok

### 1. Justifikasi Skenario sebagai Infrastructure as a Service (IaaS)

Berdasarkan hasil implementasi kelompok, skenario otomasi server Linux menggunakan Docker ini dikategorikan sebagai IaaS
karena cakupan tanggung jawab manajemennya berada di level infrastruktur dasar. Dalam *Shared Responsibility Model*,
penyedia layanan hanya bertugas menyediakan perangkat keras fisik, jaringan, dan pusat data.

Sebagai pengguna IaaS, kelompok kami memegang kendali penuh mulai dari pemilihan sistem operasi (Ubuntu 22.04),
instalasi *runtime* (Bash, Go, Cron), konfigurasi *middleware*, hingga penulisan logika aplikasi (skrip backup dan
*health check*).

Perbandingan dengan model lain:

- Pada PaaS, penyedia cloud sudah mengelola OS dan *runtime*, sehingga pengguna hanya berfokus menulis kode aplikasi.
- Pada SaaS, pengguna sama sekali tidak menyentuh konfigurasi server dan langsung memakai aplikasi yang sudah jadi.

Karena kami melakukan *provisioning* "server" dari nol (melalui `Dockerfile`), mengatur paket bawaan, dan mengeksekusi
skrip otomasi secara mandiri, skenario ini berada tepat pada level IaaS.

### 2. Analisis Perbandingan Docker Container dan Virtual Machine

Meskipun Docker digunakan untuk menyimulasikan VM pada tugas ini, terdapat perbedaan arsitektural yang mendasar pada
cara sistem bekerja.

- Isolasi Kernel: VM menjalankan OS tamu (*Guest OS*) dengan kernel yang sepenuhnya terisolasi di atas *hypervisor*.
  Sementara itu, Docker container berbagi kernel yang sama dengan *host*-nya (*namespaces* dan *cgroups*). Hal ini
  membuat container lebih ringan, tetapi isolasinya tidak sekuat VM.
- Overhead: VM membutuhkan *resource* (CPU/RAM) dan waktu *boot* yang jauh lebih besar karena harus memuat OS secara
  utuh. Container jauh lebih efisien karena hanya membawa aplikasi beserta dependensinya saja.
- Use Case: Container sangat efisien untuk arsitektur *microservices* atau *batch job* seperti skrip otomasi (cron) pada
  tugas ini. VM lebih cocok untuk isolasi keamanan yang ketat, aplikasi warisan (*legacy*), atau kebutuhan OS yang
  berbeda dari *host*.

Berikut gambaran perbandingan arsitektur keduanya:

```mermaid
flowchart TD
    subgraph Virtual Machine
        HW1[Server Fisik] --> Hyp[Hypervisor]
        Hyp --> GuestOS1[Guest OS 1 + Kernel]
        Hyp --> GuestOS2[Guest OS 2 + Kernel]
        GuestOS1 --> App1[Aplikasi A]
        GuestOS2 --> App2[Aplikasi B]
    end

    subgraph Docker Container
        HW2[Server Fisik] --> HostOS[Host OS + Kernel]
        HostOS --> DockerEngine[Docker Engine]
        DockerEngine --> Cont1[Container 1]
        DockerEngine --> Cont2[Container 2]
        Cont1 --> App3[Aplikasi A + Libs]
        Cont2 --> App4[Aplikasi B + Libs]
    end
```

Berdasarkan eksperimen kelompok, simulasi Docker ini dinilai tidak cukup merepresentasikan IaaS asli pada beberapa
kondisi:

1. Kebutuhan Kernel Custom: Container tidak bisa memuat modul kernel sendiri. Jika perusahaan butuh *tuning* kernel
   khusus atau *driver* perangkat keras tertentu, VM adalah keharusan.
2. Perbedaan OS Host: Container tidak bisa menjalankan OS yang berbeda dari *host* (misal *host* Linux menjalankan
   container Windows).
3. Isolasi Keamanan Ekstrem: Jika *workload* berasal dari pihak ketiga yang tidak saling percaya, risiko *container
   escape* lebih tinggi karena berbagi kernel, sehingga VM lebih disarankan.

### 3. Estimasi Biaya Deployment pada Cloud VM (AWS EC2)

Jika skrip otomasi yang kelompok kami buat benar-benar di-*deploy* ke VM cloud, spesifikasi yang dibutuhkan sangat
minimal. Penggunaan instance AWS EC2 t2.micro (1 vCPU, 1 GiB RAM) sudah lebih dari cukup untuk menjalankan skrip Bash
dan aplikasi Go ringan.

Berdasarkan perhitungan kelompok:

- Free Tier: AWS menyediakan batas 750 jam per bulan untuk t2.micro (Linux) selama 12 bulan pertama. Angka ini cukup
  untuk menyalakan satu server secara *non-stop* sebulan penuh.
- Biaya di Luar Free Tier: Jika batas tersebut terlampaui, tarif *on-demand* di region US East (N. Virginia) adalah
  sekitar $0.0116 per jam.
- Estimasi Bulanan (730 jam): 730 jam x $0.0116 = $8.47 per bulan (sekitar Rp135.000 tergantung kurs).

Namun, estimasi tersebut belum memperhitungkan biaya tambahan seperti alokasi storage EBS (disk) dan biaya transfer data
keluar (egress). Meskipun untuk beban kerja skrip otomasi nilainya sangat kecil, secara arsitektur cloud asli, kita juga
perlu mengonfigurasi Security Group (firewall) dan VPC yang tidak disimulasikan secara penuh pada Docker lokal ini.

## 1. Implementasi Teknis Dan Bukti - Ditulis Oleh Rovino Ramadhani

Dengan menggunakan Docker sebagai simulasi VM Linux kustom, proses provisioning otomatis berhasil dijalankan. Skrip
`provision.sh` mampu melakukan seeding direktori, mengonfigurasi cron, dan menjalankan dua aplikasi Go (sebagai
representasi aplikasi klien) secara bersamaan. Hasil pengujian lokal menunjukkan bahwa cron berhasil menjalankan backup
dan health check setiap menit secara otomatis.

![Proses build dan running container](bukti/2-docker-running.png)
![Log otomasi berjalan normal](bukti/4-snapshot-docker-normal.png)

Namun, hasil tersebut belum tentu bisa dikatakan sempurna karena pengujian masih dilakukan secara lokal menggunakan
Docker Desktop di MacBook. Perilaku container tidak sepenuhnya identik dengan VM IaaS sungguhan. Saat diinstal pada VM
asli, cron akan berjalan otomatis via systemd. Di dalam container, eksekusi cron rentan gagal karena tidak memiliki init
system mandiri, sehingga kami harus memaksanya menggunakan konfigurasi root crontab eksplisit. Ini membuktikan bahwa
container tidak bisa di-lift and shift layaknya VM utuh.

Selain itu, sifat container yang ephemeral (sementara) menjadi batasan tersendiri. Kami harus menambahkan loop tak
berujung di akhir entrypoint agar container tidak mati. Jika container dihentikan, seluruh file backup di dalamnya akan
lenyap. Pengujian selanjutnya membuktikan sistem pemantauan berjalan efektif saat service aplikasi dimatikan secara
paksa, lalu mendeteksi status WARN sebelum akhirnya kembali normal saat aplikasi dihidupkan kembali.

![Simulasi mematikan aplikasi](bukti/5-kill-aplikasi-kpwdn.png)
![Sistem mendeteksi status WARN](bukti/6-snapshot-docker-kill.png)

Terdapat beberapa hal yang perlu diperhatikan apabila skenario simulasi ini benar-benar diterapkan pada PT Rvintech
Digital Indonesia:

1. Isolasi Kernel

   Container berbagi kernel dengan host. Jika PT Rvintech Digital Indonesia membutuhkan tuning kernel khusus untuk
   performa aplikasi, atau isolasi keamanan yang sangat ketat antar-klien multi-tenant, pendekatan container ini tidak
   akan cukup dan wajib menggunakan VM sungguhan.

2. Manajemen Storage

   Karena data backup dan konfigurasi klien sangat krusial, menyimpannya di dalam container adalah kesalahan fatal.
   Sistem IaaS yang sesungguhnya harus memisahkan siklus hidup komputasi dengan penyimpanan persisten (seperti AWS EBS),
   sehingga data tetap aman meskipun server di-reboot.

3. Orkestrasi Penjadwalan

   Menjalankan cron manual di dalam container tidak disarankan untuk skala produksi. Pendekatan yang lebih tepat adalah
   menggunakan orchestrator eksternal seperti Kubernetes dengan fitur CronJob, sehingga penjadwalan dan pemantauan
   dikelola oleh sistem di luar aplikasi utama.

Dari sisi penggunaan resource dan biaya, jika PT Rvintech Digital Indonesia ingin memigrasikan skrip ini ke AWS EC2
(misal t2.micro), spesifikasi 1 vCPU dan 1 GiB RAM sudah sangat cukup. AWS memberikan free tier 750 jam per bulan selama
12 bulan pertama, namun jika melewati batas tersebut, tarif on-demand sekitar $0.0116 per jam atau sekitar $8.47 per
bulan. Biaya ini terbilang sangat murah asalkan sistem penjadwalan dikelola dengan benar dan tidak terjadi pemborosan
instance yang menganggur.
## 2. Analisis Model IaaS - Ditulis Oleh Assyifa Dwi Safitri

Infrastructure as a Service (IaaS) merupakan model layanan komputasi awan yang menyediakan sumber daya infrastruktur dasar, seperti komputasi, penyimpanan, dan jaringan, secara virtual. Pada model ini, penyedia layanan bertanggung jawab terhadap infrastruktur fisik dan lapisan virtualisasi, sedangkan pengguna memiliki kendali untuk mengelola sistem operasi, perangkat lunak pendukung, konfigurasi server, aplikasi, serta data yang dijalankan di atasnya.

Dalam studi kasus PT RvinTech Digital Indonesia, kebutuhan tersebut terlihat dari penggunaan server Linux yang dikonfigurasikan untuk menjalankan aplikasi klien sekaligus otomasi operasional. Perusahaan tidak hanya menggunakan aplikasi yang sudah tersedia, tetapi juga membutuhkan lingkungan server yang dapat disesuaikan untuk memasang runtime, mengatur layanan, menjalankan aplikasi, serta menentukan mekanisme pencadangan dan pemantauan. Karakteristik pengelolaan tersebut sesuai dengan tanggung jawab pengguna pada model IaaS.

Penerapan pembagian tanggung jawab IaaS pada skenario kelompok dapat dijelaskan sebagai berikut.

| Komponen | Tanggung jawab pada model IaaS | Penerapan pada proyek |
|---|---|---|
| Infrastruktur fisik dan virtualisasi | Penyedia cloud mengelola pusat data, server fisik, perangkat jaringan, dan lapisan virtualisasi yang menyediakan sumber daya komputasi. | Pada simulasi lokal, lapisan ini direpresentasikan oleh laptop dan Docker Desktop. Jika diterapkan pada cloud, bagian ini disediakan oleh penyedia seperti AWS. |
| Sistem operasi | Pengguna mengelola sistem operasi pada instance, termasuk pemilihan konfigurasi dan instalasi paket yang diperlukan. | Kelompok menggunakan Ubuntu 22.04 sebagai base image melalui Dockerfile, kemudian memasang paket pendukung yang dibutuhkan. |
| Runtime dan perangkat pendukung | Pengguna memasang serta mengonfigurasi perangkat lunak yang diperlukan agar aplikasi dan otomasi dapat berjalan. | Kelompok memasang Go, Cron, rsync, curl, wget, ca-certificates, dan tzdata, serta menggunakan Bash bawaan Ubuntu untuk menjalankan skrip otomasi. |
| Aplikasi dan layanan | Pengguna bertanggung jawab membangun, menjalankan, dan memelihara aplikasi yang ditempatkan pada infrastruktur. | Aplikasi Go berbasis Fiber dibangun dari `main.go` dan dijalankan untuk dua klien, yaitu Kpwdn Bank Indonesia Jawa Timur pada port 8080 dan Kopi Jotos Mojokerto pada port 8081. |
| Operasional dan pemeliharaan | Pengguna mengatur proses operasional, penjadwalan pekerjaan, pencadangan, pemantauan, dan penanganan gangguan aplikasi. | `provision.sh` menyiapkan direktori klien, memasang jadwal Cron, dan menjalankan aplikasi. `backup.sh` mencadangkan data menggunakan rsync, sedangkan `healthcheck.sh` memeriksa endpoint `/health` dan mencatat status layanan. |
| Data dan penyimpanan | Pengguna mengatur data yang disimpan, kebijakan pencadangan, retensi, serta kebutuhan penyimpanan persisten. | Data proyek ditempatkan pada `/srv/clients`, hasil pencadangan pada `/srv/backup`, dan catatan operasional pada `/var/log/rvintech`. Pada penerapan cloud sebenarnya, penyimpanan persisten perlu disiapkan secara terpisah, misalnya menggunakan volume penyimpanan seperti Amazon EBS. |

Berdasarkan implementasinya, proses pengelolaan server dimulai ketika container dijalankan dan `provision.sh` dieksekusi sebagai entrypoint. Skrip tersebut melakukan provisioning awal dengan membuat direktori untuk masing-masing klien, menyiapkan jadwal Cron, lalu menjalankan dua aplikasi Go. Dengan demikian, konfigurasi lingkungan dan layanan dilakukan oleh pengguna, bukan diserahkan kepada platform aplikasi yang telah dikelola sepenuhnya oleh penyedia.

Setelah proses inisialisasi selesaim Cron menjalankan `backup.sh` dan `healthcheck.sh` secara otomatis. Skrip pencadangan menyalin folder proyek setiap klien ke direktori backup dengan penamaan berdasarkan waktu. Skrip ini juga dirancang untuk menghapus backup lama dengan masa retensi tujuh hati dan melakukan rotasi log, tetapi kedua fungsi tersebut masih perlu diperbaiki dan diuji. Sementara itu, skrip health check mengakses endpoint `/health` pada kedua aplikasi. Jika aplikasi merespons, sistem mencatat status OK beserta waktu respons. Tetapi jika aplikasi tidak merespons, sistem mencatat status WARN. Pada pengujian, jadwal Cron dibuat setiap menit agar hasil otomasi mudah diamati. Jadwal tersebut dapat disesuaikan, misalnya menjadi harian, ketika diterapkan untuk kebutuhan operasional sebenarnya.

Hasil pengujian ketika aplikasi Kpwdn dihentikan menunjukkan bahwa sistem mencatat status WARN untuk layanan pada port 8080, sedangkan layanan Kopi Jotos pada port 8081 tetap berstatus OK. Setelah aplikasi Kpwdn dijalankan kembali secara manual, pemeriksaan berikutnya kembali menunjukkan status OK. Hasil ini memperlihatkan bahwa pengguna memiliki kendali terhadap pengoperasian dan pemantauan layanan yang berjalan di atas lingkungan server.

Meskipun demikian, perlu ditegaskan bahwa implementasi kelompok menggunakan Docker Desktop pada laptop, bukan membuat instance VM pada penyedia cloud. Oleh karena itu, Docker pada tugas ini berfungsi sebagai media simulasi untuk mempraktikkan konfigurasi sistem operasi berbasis Linux, instalasi perangkat lunak, provisioning, dan pemeliharaan layanan yang menjadi tanggung jawab pengguna IaaS. Lapisan infrastruktur cloud seperti penyediaan server fisik, hypervisor, VPC, Security Group, dan layanan penyimpanan cloud belum diuji secara langsung. Jika sistem dipindahkan ke layanan seperti Amazon EC2, penyedia cloud akan mengelola infrastruktur fisiknya, sedangkan PT Rvintech tetap bertanggung jawab mengelola sistem operasi instance, paket perangkat lunak, aplikasi, data, backup, dan pemantauan layanan.

Dengan demikian, skenario ini menggambarkan pola kerja IaaS dari sisi pengguna karena kelompok dapat menentukan dan mengelola lingkungan server sesuai kebutuhan perusahaan. Pengguna memperoleh fleksibilitas untuk memasang perangkat lunak, menjalankan beberapa aplikasi klien, serta mengatur otomasi operasional tanpa bergantung pada platform aplikasi yang seluruh pengelolaannya ditangani penyedia layanan.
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

## 4. Analisis Biaya AWS - Ditulis Oleh Erastus Liubeta Septian

### 4.1 Profil Beban Kerja

Implementasi menjalankan dua aplikasi Go ringan pada port 8080 dan 8081, dengan endpoint halaman utama, `/health`, dan `/api/hello`. Pengujian lokal menunjukkan waktu respons health check sekitar 4–9 ms. Untuk beban awal ini, instance burstable dengan 1 GiB RAM dan 1–2 vCPU diperkirakan memadai; kebutuhan sebenarnya perlu dipantau setelah deployment.

Data seed mencakup dua file per klien. Skrip backup menyalin data ke `/srv/backup/`, sedangkan health check dan rsync berjalan di host. Karena trafik saat ini lokal, estimasi egress belum memasukkan akses pengguna eksternal.

### 4.2 Estimasi Biaya Bulanan

Perkiraan berikut memakai 730 jam operasi per bulan, satu volume EBS gp3 30 GB, satu alamat IPv4 publik, dan belum memasukkan pajak, snapshot tambahan, maupun lonjakan trafik. Harga dapat berubah; cek kembali AWS Pricing Calculator sebelum deployment.

| Komponen | A: t2.micro, us-east-1 | B: t3.micro, Jakarta | C: t4g.micro, Jakarta |
|---|---:|---:|---:|
| EC2, 730 jam | $8.47 ($0.0116/jam) | $9.64 ($0.0132/jam) | $7.74 ($0.0106/jam) |
| EBS gp3, 30 GB | $2.40 ($0.08/GB-bulan) | $2.88 ($0.096/GB-bulan) | $2.88 ($0.096/GB-bulan) |
| IPv4 publik, 730 jam | $3.65 ($0.005/jam) | $3.65 ($0.005/jam) | $3.65 ($0.005/jam) |
| **Perkiraan total** | **$14.52/bulan** | **$16.17/bulan** | **$14.27/bulan** |

Perhitungan ini menganggap tarif on-demand dan tanpa diskon atau kredit. T2 tidak tersedia di region Jakarta, sehingga opsi Jakarta pada tabel memakai t3 atau t4g. T4g menggunakan ARM64; Dockerfile proyek mendeteksi arsitektur saat build, tetapi image tetap perlu diuji pada target tersebut.

**Free Tier bergantung pada tanggal pembuatan akun dan syarat pemakaian.** Kuota lama 750 jam EC2 serta 30 GB EBS selama 12 bulan berlaku bagi akun yang dibuat sebelum 15 Juli 2025 dan masih memenuhi syarat. Akun baru menggunakan skema Free Tier berbasis kredit, sehingga total $0 pada tabel tidak dapat diasumsikan. Jangan masukkan Free Tier sebagai pengurang biaya tanpa memeriksa kelayakan akun di AWS Billing. Data transfer keluar juga belum dihitung; penggunaan di atas kuota gratis yang berlaku dapat dikenai biaya.

### 4.3 Risiko Pembengkakan Biaya

1. **Backup terlalu sering:** Cron saat ini berjalan setiap menit untuk keperluan pengujian. Jika dibawa ke produksi, skrip dapat membuat hingga 1.440 direktori per klien per hari. Dengan data seed sekitar 40 KB per siklus untuk dua klien, pertambahannya sekitar 57,6 MB per hari; data proyek nyata bisa jauh lebih besar. Retensi tujuh hari dan rotasi log juga masih perlu diuji.
2. **Resource tetap ditagih:** Menghentikan EC2 menghentikan biaya komputasi, tetapi EBS dan snapshot tetap dapat menimbulkan biaya. Alamat IPv4 publik juga berbiaya sesuai pemakaian. Dua instance 24/7 akan menghabiskan dua kali jam compute dibanding satu instance.
3. **Trafik dan layanan tambahan:** Egress di atas kuota gratis serta layanan seperti NAT Gateway atau Load Balancer dapat menambah tagihan. Keduanya tidak diperlukan dalam estimasi satu instance ini.

### 4.4 Rekomendasi

- Pilih region berdasarkan kedekatan pengguna dan tarif; Jakarta dapat mengurangi latensi untuk klien Jawa Timur. Bandingkan t3.micro dengan t4g.micro dan uji kompatibilitas ARM64 sebelum memilih.
- Ubah jadwal backup menjadi harian, validasi retensi dan rotasi log, lalu simpan salinan di S3 agar backup tidak hanya berada di volume EC2.
- Pasang AWS Budgets atau alarm biaya, pantau penggunaan IPv4, dan hapus volume atau snapshot yang tidak lagi diperlukan. Setelah kebutuhan stabil, bandingkan tarif on-demand dengan opsi komitmen jangka panjang.

**Referensi harga dan kebijakan:** [AWS EC2 On-Demand](https://aws.amazon.com/ec2/pricing/on-demand/), [AWS EBS](https://aws.amazon.com/ebs/pricing/), [AWS Free Tier Terms](https://aws.amazon.com/free/terms/), dan [AWS EC2 Free Tier usage](https://docs.aws.amazon.com/AWSEC2/latest/UserGuide/ec2-free-tier-usage.html).

## Kesimpulan Kelompok

Berdasarkan hasil praktik dan analisis yang telah dilakukan, kelompok kami menyimpulkan bahwa simulasi Infrastructure as
a Service (IaaS) menggunakan Docker pada dasarnya mampu merepresentasikan alur *provisioning* server secara otomatis
(layaknya *user-data script* di cloud). Penggunaan *base image* Ubuntu 22.04 penuh memungkinkan kami mengelola sistem
operasi, menginstalasi *runtime*, dan menjalankan skrip otomasi (backup dan *health check*) secara mandiri, yang mana
hal ini menjadi pembeda utama antara model IaaS dengan PaaS atau SaaS.

Meskipun demikian, praktik ini mengungkap batasan arsitektural yang mendasar antara container dan VM sungguhan. Kendala
saat mengeksekusi *cron* di dalam container membuktikan bahwa Docker tidak bisa di-*lift and shift* secara sembarangan
seperti VM. Selain itu, sifat container yang *ephemeral* (sementara) menjadi risiko besar jika digunakan untuk menyimpan
data penting tanpa adanya *volume* eksternal atau *block storage* yang persisten.

Untuk penerapan nyata pada PT Rvintech Digital Indonesia, skenario otomasi berbasis VM (seperti AWS EC2 t2.micro dengan
biaya sekitar $8.47 per bulan di luar *free tier*) dinilai lebih aman untuk beban kerja yang bersifat *stateful*. Jika
tetap ingin menggunakan arsitektur container, kelompok kami menyarankan penggunaan *orchestrator* eksternal seperti
Kubernetes CronJob agar penjadwalan dan isolasi keamanan antar-klien dapat dikelola dengan lebih optimal.
