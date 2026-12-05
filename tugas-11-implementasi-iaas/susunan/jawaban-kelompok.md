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
