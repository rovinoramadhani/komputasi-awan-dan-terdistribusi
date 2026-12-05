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