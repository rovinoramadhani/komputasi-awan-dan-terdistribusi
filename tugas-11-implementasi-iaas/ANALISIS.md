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
## 3. Analisis Perbandingan Docker Container vs VM - Ditulis Oleh Amirah Essary Yunsarah Sujuthi
## 4. Analisis Biaya AWS - Ditulis Oleh Erastus Liubeta Septian
## Kesimpulan Kelompok

