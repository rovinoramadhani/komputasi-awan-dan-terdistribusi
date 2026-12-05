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
