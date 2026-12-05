# Tugas 10 (Pekan 10) - Arsitektur Cloud yang Skalabel

**Mata Kuliah:** Komputasi Awan dan Terdistribusi

**Kelompok:** Kelompok Belum Ditentukan / Baru

| Nama                           | NIM          | Kontribusi                                                                                                                                            |
|--------------------------------|--------------|-------------------------------------------------------------------------------------------------------------------------------------------------------|
| Rovino Ramadhani               | 103072400031 | Implementasi kode program, konfigurasi Docker Compose dan Nginx, load testing, troubleshooting, dokumentasi bukti pengujian, dan analisis 4 instance. |
| Erastus Liubeta Septian        | 103072400020 | Melengkapi analisis perbandingan Horizontal dan Vertical Scaling berdasarkan hasil pengujian kelompok.                                                |
| Assyifa Dwi Safitri            | 103072400064 | Analisis skenario 3 instance, distribusi beban, dan implikasi penerapan pada TicketGo.                                                                |
| Amirah Essary Yunsarah Sujuthi | 103072400077 | Analisis skenario 1 instance dan perbandingan hasil vertical/horizontal scaling serta auto-scaling untuk TicketGo.                                    |

## Pembagian Tanggung Jawab

### Rovino Ramadhani

1. Melengkapi skeleton code dan seluruh bagian TODO pada `app/app.py`, `nginx/nginx.conf`, `docker-compose.yml`, dan `load_test.py`.
2. Mengimplementasikan Horizontal Scaling dengan tiga dan empat instance serta Vertical Scaling dengan satu instance.
3. Mengatur alokasi CPU dan RAM pada setiap skenario pengujian.
4. Mengembangkan load test dengan pengukuran distribusi request, latensi, throughput, dan success rate.
5. Melakukan pengujian terhadap ketiga skenario scaling.
6. Melakukan troubleshooting terhadap permasalahan konfigurasi Nginx, Docker Compose, dan orphan containers.
7. Mengumpulkan screenshot konfigurasi, status container, dan hasil load test sebagai bukti pengujian.
8. Menyusun analisis empat instance, termasuk penerapan pada TicketGo, keterbatasan manual scaling, serta efisiensi resource dan biaya pada lingkungan production.

### Erastus Liubeta Septian

1. Melengkapi [analisis perbandingan Horizontal dan Vertical Scaling](analisis-eras.md) berdasarkan hasil pengujian dan analisis anggota kelompok yang telah tersedia.

### Assyifa Dwi Safitri

1. Menyusun [analisis skenario 3 instance](analisis-assyifadwi.md), termasuk hasil distribusi request dengan round-robin
   dan evaluasi hasil load test.
2. Membahas keterbatasan simulasi, kebutuhan auto-scaling dan redundansi load balancer, sinkronisasi data, Waiting Room,
   serta pertimbangan biaya untuk TicketGo.

### Amirah Essary Yunsarah Sujuthi

1. Menyusun [analisis skenario 1 instance](analisis-amirah.md) dan membandingkan hasil vertical scaling dengan
   horizontal scaling pada 3 dan 4 instance.
2. Membahas interpretasi hasil load test, keterbatasan simulasi, kebutuhan auto-scaling, serta penerapan scaling pada
   TicketGo.

## Jawaban Kelompok

### 1. Bukti Distribusi Beban dari Load Test Horizontal

Pengujian dilakukan dengan mengirimkan 300 request menggunakan concurrency 30 thread melalui Nginx sebagai Load
Balancer, dengan dua konfigurasi Horizontal Scaling.

| Instance      | 3 Instance | 4 Instance |
|---------------|-----------:|-----------:|
| app1          |        100 |         75 |
| app2          |        100 |         75 |
| app3          |        100 |         75 |
| app4          |          - |         75 |
| Total request |        300 |        300 |
| Request gagal |          0 |          0 |
| Success rate  |       100% |       100% |

Hasil pengujian membuktikan bahwa Nginx berhasil menerapkan Workload Distribution menggunakan algoritma Round Robin.
Pada konfigurasi tiga instance, masing-masing menangani 33,33% dari total request, sedangkan pada konfigurasi empat
instance masing-masing menangani 25%.

Seluruh instance berhasil menerima dan memproses request secara merata tanpa terjadi kegagalan selama pengujian.

### 2. Perbandingan Horizontal Scaling dan Vertical Scaling

Perbandingan dilakukan menggunakan parameter load test yang sama dengan konfigurasi resource dan jumlah instance yang
berbeda.

| Parameter         | Horizontal 3 | Horizontal 4 |  Vertical 1 |
|-------------------|-------------:|-------------:|------------:|
| CPU per instance  |          0,5 |          0,5 |           2 |
| RAM per instance  |       256 MB |       256 MB |        1 GB |
| Total CPU         |          1,5 |            2 |           2 |
| Total RAM         |       768 MB |      1024 MB |     1024 MB |
| Total request     |          300 |          300 |         300 |
| Concurrency       |           30 |           30 |          30 |
| Request berhasil  |          300 |          300 |         300 |
| Request gagal     |            0 |            0 |           0 |
| Success rate      |         100% |         100% |        100% |
| Durasi            |   0,70 detik |   0,65 detik | 12,13 detik |
| Rata-rata latensi |     64,34 ms |     58,64 ms |   471,55 ms |
| Throughput        | 429,12 req/s | 460,67 req/s | 24,74 req/s |

Berdasarkan hasil eksperimen kelompok, terdapat beberapa temuan:

- Penambahan instance dari tiga menjadi empat meningkatkan throughput sekitar 7,35%.
- Horizontal Scaling empat instance menghasilkan latensi sekitar 87,56% lebih rendah dibandingkan Vertical Scaling.
- Dengan total alokasi CPU dan RAM yang sama, Horizontal Scaling empat instance menghasilkan throughput sekitar 18,62
  kali lebih tinggi dibandingkan Vertical Scaling.

Berdasarkan hasil tersebut, kelompok kami menilai Horizontal Scaling lebih cocok untuk menghadapi fenomena *thundering
herd* pada TicketGo karena beban dapat ditangani oleh beberapa instance secara bersamaan.

Horizontal Scaling juga berpotensi menjaga ketersediaan aplikasi apabila salah satu instance mengalami gangguan.
Sebaliknya, Vertical Scaling masih bergantung pada satu instance aplikasi.

Namun, ketahanan terhadap kegagalan instance belum diuji secara langsung. Pengujian ini juga belum membuktikan kemampuan
sistem dalam menangani satu juta pengguna dalam satu menit karena aplikasi dan jumlah request yang digunakan masih
terbatas.

### 3. Keterbatasan Simulasi Dibandingkan Auto-Scaling Cloud

Simulasi menggunakan Docker Compose belum menerapkan Dynamic Scalability karena penambahan dan pengurangan instance
masih dilakukan secara manual melalui konfigurasi `docker-compose.yml` dan `nginx.conf`.

Berbeda dengan AWS Auto Scaling Group, kapasitas instance dapat disesuaikan secara otomatis berdasarkan metrik
penggunaan resource dan kondisi trafik.

Untuk mengubah proses manual tersebut menjadi otomatis, diperlukan beberapa komponen:

1. **Metric Collector** - Mengumpulkan metrik penggunaan CPU, RAM, jumlah request, dan latensi aplikasi menggunakan
   Prometheus atau AWS CloudWatch.
2. **Auto-Scaler** - Menentukan kapan instance perlu ditambah atau dikurangi berdasarkan metrik yang dikumpulkan.
3. **Instance Provisioning** - Menjalankan atau menghentikan instance berdasarkan keputusan Auto-Scaler.
4. **Health Check** - Memastikan instance dalam kondisi normal dan siap menerima request.
5. **Dynamic Load Balancer** - Memperbarui daftar instance tujuan secara otomatis tanpa perubahan konfigurasi manual.
6. **Scaling Policy** - Menentukan batas minimum dan maksimum instance serta kondisi penambahan atau pengurangan
   instance.

Berikut gambaran alur apabila simulasi dikembangkan menjadi sistem auto-scaling:

```mermaid
flowchart TD
    A[User Traffic] --> B[Load Balancer]
    B --> C[Application Instances]
    C --> D[Metric Collector]
    B --> D
    D --> E[Auto-Scaler]
    E --> F{Evaluasi Metrik}
    F -->|Beban Tinggi| G[Tambah Instance]
    F -->|Beban Normal| H[Pertahankan Instance]
    F -->|Beban Rendah| I[Kurangi Instance]
    G --> J[Health Check]
    J -->|Instance Siap| K[Update Load Balancer]
    I --> L[Keluarkan Instance dari Load Balancer]
    L --> M[Hentikan Instance]
    K --> B
    M --> B
    H --> D
```

Auto-scaling juga membutuhkan waktu untuk menjalankan instance baru hingga siap menerima trafik. Oleh karena itu,
TicketGo dapat menggunakan Scheduled Scaling untuk meningkatkan kapasitas sebelum penjualan tiket dibuka, kemudian
menyesuaikan kapasitas secara otomatis berdasarkan trafik yang masuk.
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
## Analisis 4 Instance - Ditulis Oleh Rovino Ramadhani

Dengan menggunakan 4 instance, beban trafik yang sebelumnya ditangani oleh tiga instance dapat dibagi menjadi lebih
ringan. Ibarat terdapat 20 request yang masuk, dengan 4 instance masing-masing dapat menangani 5 request. Hasil
load test juga menunjukkan bahwa setiap instance mendapatkan jumlah request yang sama. Hal ini menjadi bukti bahwa Load
Balancer penting agar beban tidak menumpuk pada salah satu instance.

Namun, hasil tersebut belum tentu bisa dikatakan bagus karena pengujian dilakukan secara local menggunakan MacBook M3
Pro dengan RAM 36 GB. Spesifikasi tersebut belum tentu sebanding dengan server production yang kapasitas CPU dan RAM-nya
disesuaikan dengan kebutuhan aplikasi.

Load Balancer pada simulasi ini sudah bekerja sesuai kebutuhan, tetapi pada production tentu berbeda, apalagi jika
menggunakan banyak server yang berada di negara berbeda. Simulasi ini lebih menggambarkan bagaimana trafik dibagi
antar-container, mirip dengan konsep distribusi trafik antar-replika pada Kubernetes.

Terdapat beberapa hal yang perlu diperhatikan apabila konsep ini diterapkan pada TicketGo:

1. Sinkronisasi data

   Penambahan instance dapat membantu menangani trafik, tetapi perlu memperhatikan sinkronisasi data. Jangan sampai
   trafik berhasil ditangani dengan baik, tetapi terjadi masalah pada ketersediaan tiket karena data yang tidak sinkron
   antar-instance.

2. Manual Scaling

   Penambahan instance masih dilakukan secara manual melalui VS Code atau menggunakan `nano` apabila dilakukan langsung
   pada Linux Server. Cara ini kurang efektif karena trafik dapat meningkat secara tiba-tiba tanpa diprediksi oleh
   developer maupun DevOps. Di sinilah Kubernetes dengan fitur auto-scaling dapat digunakan untuk menyesuaikan jumlah
   replika berdasarkan kebutuhan.

3. Waiting Room

   Penambahan instance saja belum cukup untuk menangani kasus TicketGo. Akan lebih baik jika menggunakan Waiting Room
   seperti yang disediakan Cloudflare untuk membatasi jumlah pengguna yang masuk secara bersamaan.

   Konsepnya juga bisa dikombinasikan dengan sistem seperti aplikasi KAI, yaitu pengguna diberikan waktu tertentu untuk
   menyelesaikan pembayaran setelah melakukan pemesanan tiket.

Dari sisi penggunaan resource, ketika trafik sedang sepi, bisa saja dua instance sudah cukup untuk menangani seluruh
trafik, sedangkan dua instance lainnya menganggur. Sebaliknya, ketika trafik naik secara tiba-tiba, belum tentu 4
instance cukup untuk menangani seluruh request.

Instance yang dibuat tetapi tidak digunakan secara optimal juga dapat menjadi masalah dari sisi biaya. Apalagi jika
menggunakan layanan seperti AWS dengan sistem pay-as-you-go, perusahaan tetap berpotensi mengeluarkan biaya untuk
instance yang menganggur. Tanpa auto-scaling, perusahaan bisa mengalami pemborosan biaya server hanya untuk menangani
penjualan tiket dalam satu waktu tertentu.
## Analisis 1 Instance - Ditulis Oleh Amirah Essary Yunsarah Sujuthi

## 1. Bukti Distribusi Beban (Load Distribution Evidence)

Pengujian dilakukan dengan mengirimkan 300 request menggunakan concurrency 30 thread melalui Nginx Load Balancer.

Pada pengujian menggunakan 3 instance, hasil load test menunjukkan bahwa setiap instance menerima 100 request. Seluruh 300 request berhasil diproses tanpa kegagalan.

![Load Test 3 Instance](bukti/3.Instance_load_test.png)

Ketika jumlah instance ditambahkan menjadi 4, setiap instance menerima 75 request. Hal ini menunjukkan bahwa Nginx berhasil membagi beban secara merata ke seluruh instance yang tersedia.

![Load Test 4 Instance](bukti/4.Instance_load_test.png)

Hasil tersebut membuktikan bahwa penambahan instance dapat mengurangi jumlah request yang ditangani oleh setiap instance. Ibarat terdapat 20 request yang masuk, dengan 4 instance masing-masing dapat menangani 5 request apabila pembagiannya merata.

## 2. Perbandingan Horizontal Scaling dan Vertical Scaling

Berdasarkan hasil pengujian, diperoleh perbandingan berikut:

| Parameter | Vertical (1) | Horizontal (3) | Horizontal (4) |
|---|---:|---:|---:|
| Total request | 300 | 300 | 300 |
| Request berhasil | 300 | 300 | 300 |
| Request gagal | 0 | 0 | 0 |
| Latensi rata-rata | 471,55 ms | 64,34 ms | 58,64 ms |
| Throughput | 24,74 | 429,12 | 460,67 req/s |

Pada Vertical Scaling, seluruh request ditangani oleh satu instance meskipun telah diberikan resource sebesar 2 CPU dan RAM 1 GB. Sementara itu, Horizontal Scaling memungkinkan request dibagi ke beberapa instance sehingga beban tidak terpusat pada satu server.

Hasil pengujian menunjukkan bahwa Horizontal Scaling dengan 4 instance memiliki latensi lebih rendah dan throughput lebih tinggi dibandingkan dua skenario lainnya.

Menurut saya, Horizontal Scaling lebih sesuai untuk kasus TicketGo karena lonjakan pengguna dapat dibagi ke beberapa instance melalui Load Balancer. Namun, hasil simulasi ini belum membuktikan bahwa sistem mampu menangani satu juta pengguna dalam satu menit karena pengujian masih terbatas pada 300 request.

## 3. Keterbatasan Simulasi dan Auto-Scaling

Simulasi menggunakan Docker Compose masih memiliki keterbatasan karena penambahan instance dilakukan secara manual dengan mengubah konfigurasi `docker-compose.yml` dan `nginx.conf`.

Berbeda dengan layanan cloud seperti AWS Auto Scaling Group yang dapat menambah atau mengurangi instance berdasarkan metrik penggunaan resource, seperti CPU dan jumlah request.

Agar proses tersebut dapat berjalan otomatis, diperlukan beberapa komponen:

| Komponen | Fungsi |
|---|---|
| Metric Collector | Mengumpulkan data penggunaan CPU, memori, dan request. |
| Auto-Scaler | Menentukan kapan instance perlu ditambah atau dikurangi. |
| Health Check | Memeriksa kondisi instance. |
| Load Balancer | Membagikan trafik ke instance yang tersedia. |
| Scaling Policy | Mengatur batas dan kondisi penambahan instance. |

Pada penerapan TicketGo, penambahan instance juga perlu memperhatikan sinkronisasi data transaksi agar tidak terjadi pemesanan tiket ganda. Selain itu, Waiting Room dapat digunakan untuk mengatur antrean pengguna ketika penjualan tiket dibuka.

Penggunaan Auto Scaling juga membantu menghemat biaya karena jumlah instance dapat disesuaikan dengan kondisi trafik. Ketika trafik meningkat, instance ditambahkan, sedangkan ketika trafik menurun, instance dapat dikurangi.

Dengan demikian, simulasi ini memberikan gambaran dasar penerapan Horizontal Scaling dan Load Balancing, tetapi masih membutuhkan mekanisme otomatis dan pengelolaan data yang lebih baik untuk diterapkan pada lingkungan production.

## Kesimpulan

Berdasarkan pengujian, Nginx berhasil mendistribusikan 300 request secara merata ke 3 maupun 4 instance. Hasil eksperimen menunjukkan bahwa Horizontal Scaling memberikan performa lebih baik dibandingkan satu instance dengan resource lebih besar pada lingkungan pengujian ini.

Oleh karena itu, Horizontal Scaling yang dikombinasikan dengan Load Balancer dan Auto Scaling merupakan pendekatan yang lebih sesuai untuk menghadapi lonjakan trafik seperti pada kasus TicketGo.
## Analisis Horizontal & Vertical Scaling - Ditulis Oleh Erastus Liubeta Septian

### 1. Konteks Studi Kasus dan Lingkungan Pengujian

Pada studi kasus **TicketGo**, sistem penjualan tiket mengalami kegagalan total ketika menghadapi lonjakan **1 juta pengguna dalam 1 menit** (*thundering herd*) karena server tunggal kehabisan koneksi dan CPU mencapai 100%. Untuk mengevaluasi strategi penanganannya, simulasi Docker Compose pada folder ini membandingkan dua pendekatan skalabilitas—**Vertical Scaling** (*scale-up*) dan **Horizontal Scaling** (*scale-out*)—menggunakan parameter uji yang sama pada `load_test.py`: `TOTAL_REQUESTS = 300` dan `CONCURRENCY = 30` (dikirim per *batch* 30 *thread* ke `http://localhost:8080/`).

Aplikasi backend pada `app/app.py` menjalankan `ThreadingHTTPServer` di port `8000` dengan simulasi pemrosesan `time.sleep(0.05)` (50 ms per request) dan mengembalikan `INSTANCE_ID` masing-masing container. Di depan backend, `nginx/nginx.conf` meneruskan trafik melalui blok `upstream app_backend` menggunakan algoritma bawaan **Round Robin**. Seluruh pengujian dijalankan di lingkungan lokal (tercatat pada bukti pengujian di perangkat MacBook Pro dengan RAM 36 GB).

---

### 2. Analisis Vertical Scaling (*Scale-Up* pada 1 Instance)

Pada skenario **Vertical Scaling** (`1.Instance_setup.png`, `1.Instance_docker.png`, serta konfigurasi aktif pada `docker-compose.yml`), seluruh resource dipusatkan pada satu container aplikasi (`app1`) dengan batas **`cpus: 2`** dan **`memory: 1g`** (`1024 MB`), sementara `app2`, `app3`, dan `app4` dinonaktifkan baik di `docker-compose.yml` maupun `nginx/nginx.conf`.

Hasil `load_test.py` (`1.Instance_load_test.png`) mencatat:
- **Distribusi request:** `app1` menangani seluruh **300 request** (100% sukses, 0 gagal).
- **Durasi total:** **12,13 detik**.
- **Rata-rata latensi:** **471,55 ms**.
- **Throughput:** **24,74 req/detik**.

**Karakteristik, Keunggulan, dan Keterbatasan Vertical Scaling:**
- **Keunggulan kesederhanaan & konsistensi:** Karena hanya ada satu proses aplikasi, tidak diperlukan mekanisme pembagian trafik yang kompleks ataupun sinkronisasi *in-memory state* antar-instance.
- **Bottleneck antrean proses tunggal:** Meskipun `app1` diberi 2 CPU dan 1 GB RAM serta menggunakan `ThreadingHTTPServer`, seluruh 30 request konkuren per *batch* tetap mengantre pada satu proses dan satu *socket* (`app1:8000`). Akibatnya, rata-rata latensi melonjak hingga **471,55 ms**—lebih dari sembilan kali lipat waktu simulasi kerja `50 ms`—dan *throughput* tertahan di **24,74 req/detik**.
- **Batas keras & Single Point of Failure (SPOF):** Peningkatan kapasitas hanya bisa dilakukan sampai batas maksimum perangkat keras satu mesin (*hardware ceiling*), umumnya membutuhkan *restart* container saat batas resource diubah, dan jika `app1` mengalami gangguan, ketersediaan layanan langsung turun menjadi **0%** (*total downtime*).

---

### 3. Analisis Horizontal Scaling (*Scale-Out* pada 3 dan 4 Instance)

Pada skenario **Horizontal Scaling**, beban dibagi ke beberapa container identik yang masing-masing hanya diberi **`cpus: "0.5"`** dan **`memory: 256M`**, lalu Nginx mendistribusikan request secara bergiliran (Round Robin) ke `app1`–`app3` (skenario awal) dan `app1`–`app4` (setelah *scale-up* manual).

Hasil `load_test.py` pada folder `bukti/` (`3.Instance_load_test.png` dan `4.Instance_load_test.png`) mencatat:
- **3 Instance Horizontal** (total `1,5` CPU, `768 MB` RAM):
  - Distribusi: `app1: 100`, `app2: 100`, `app3: 100` (masing-masing **33,33%**, 0 gagal).
  - Durasi **0,70 detik**, rata-rata latensi **64,34 ms**, *throughput* **429,12 req/detik**.
- **4 Instance Horizontal** (total `2` CPU, `1024 MB` RAM):
  - Distribusi: `app1: 75`, `app2: 75`, `app3: 75`, `app4: 75` (masing-masing **25,00%**, 0 gagal).
  - Durasi **0,65 detik**, rata-rata latensi **58,64 ms**, *throughput* **460,67 req/detik**.

**Karakteristik, Keunggulan, dan Tantangan Horizontal Scaling:**
- **Pemecahan bottleneck koneksi & latensi mendekati baseline:** Dengan membagi 30 request konkuren per *batch* ke 3 instance (10 request/instance) dan 4 instance (7–8 request/instance), antrean di tiap backend berkurang drastis. Selisih latensi di atas waktu tidur simulasi `50 ms` hanya tersisa **14,34 ms** (3 instance) dan **8,64 ms** (4 instance) yang mencerminkan *overhead* reverse proxy Nginx dan pembukaan koneksi, bukan kemacetan antrean backend.
- **Efek scale-out (3 → 4 instance):** Penambahan instance ke-4 meningkatkan *throughput* sebesar **7,35%** (`429,12` → `460,67 req/detik`) dan menurunkan latensi **8,86%** (`64,34` → `58,64 ms`). Kenaikan ini jauh lebih moderat dibanding lompatan dari 1 ke 3 instance karena pada beban 300 request tiap container sudah belum jenuh (*diminishing returns* pada beban uji kecil).
- **Kompleksitas baru di sisi data dan load balancer:** Sesuai analisis Assyifa dan Rovino, membagi trafik secara Round Robin menuntut aplikasi bersifat *stateless*—data stok tiket dan sesi pengguna harus disimpan di database transaksional atau *cache* bersama (mis. Redis) agar tidak terjadi *double booking*. Selain itu, Nginx tunggal tetap berisiko menjadi SPOF apabila tidak dibuat redundan.

---

### 4. Perbandingan Langsung: Horizontal vs Vertical Scaling

| Parameter | Vertical (1 Instance) | Horizontal (3 Instance) | Horizontal (4 Instance) |
|---|---:|---:|---:|
| **Resource per Instance** | 2 CPU, 1024 MB RAM | 0,5 CPU, 256 MB RAM | 0,5 CPU, 256 MB RAM |
| **Total Resource** | 2 CPU, 1024 MB RAM | 1,5 CPU, 768 MB RAM | 2 CPU, 1024 MB RAM |
| **Distribusi 300 Request** | `app1`: 300 (100%) | 100 / instance (33,33%) | 75 / instance (25,00%) |
| **Success Rate** | 100,00% (300/300) | 100,00% (300/300) | 100,00% (300/300) |
| **Durasi Eksekusi** | 12,13 detik | 0,70 detik | 0,65 detik |
| **Rata-rata Latensi** | 471,55 ms | 64,34 ms | 58,64 ms |
| **Throughput** | 24,74 req/detik | 429,12 req/detik | 460,67 req/detik |
| **Risiko SPOF Layer Aplikasi** | Tinggi (1 instance tunggal) | Lebih rendah (3 instance) | Lebih rendah (4 instance) |

Dari tabel di atas, dapat ditarik tiga perbandingan kunci:
1. **Performa jauh lebih unggul bahkan dengan resource lebih kecil:** Konfigurasi **3 instance horizontal** (`1,5` CPU, `768 MB` RAM) menggunakan total resource lebih kecil daripada 1 instance vertical (`2` CPU, `1024 MB` RAM), tetapi menekan latensi sebesar **86,36%** dan menaikkan *throughput* **17,35 kali lipat**.
2. **Perbandingan setara (*apple-to-apple*) pada 2 CPU dan 1024 MB RAM:** Dibandingkan 1 instance vertical, **4 instance horizontal** mencatat latensi **87,56% lebih rendah** (`58,64 ms` vs `471,55 ms`) dan *throughput* **18,62 kali lebih tinggi** (`460,67` vs `24,74 req/detik`).
3. **Kesesuaian untuk TicketGo:** Untuk skenario *thundering herd* pada TicketGo, **Horizontal Scaling** jelas jauh lebih tangguh dibandingkan Vertical Scaling karena mampu melayani koneksi konkuren secara paralel, dapat diperluas melampaui batas kapasitas satu server fisik, dan meminimalkan dampak kegagalan satu instance. Sebaliknya, Vertical Scaling hanya relevan sebagai opsi cepat untuk aplikasi *stateful* sederhana dengan trafik rendah–menengah yang belum terdistribusi.

---

### 5. Keterbatasan Simulasi dan Transformasi Menuju Auto-Scaling Cloud

Meskipun simulasi membuktikan keunggulan Horizontal Scaling atas Vertical Scaling, terdapat sejumlah keterbatasan penting dibanding arsitektur cloud *production* (seperti **AWS Auto Scaling Group** atau **Kubernetes HPA**):

1. **Skalabilitas Manual vs Dynamic Scalability:** Penambahan `app4` pada `docker-compose.yml` dan `nginx/nginx.conf` masih dilakukan manual (bahkan sempat menimbulkan kendala *orphan containers* di `JURNAL.md`). Pada cloud nyata, penskalaan otomatis membutuhkan **Metric Collector** (Prometheus/CloudWatch), **Auto-Scaler & Scaling Policy** (menambah instance saat beban puncak dan menguranginya saat sepi agar hemat biaya *pay-as-you-go*), **Health Check**, **Dynamic Load Balancer**, serta **Scheduled Scaling** sebelum penjualan tiket dibuka agar tidak terkena jeda *warm-up*.
2. **Kesenjangan Skala Uji dan Uji Failover:** Pengujian lokal dengan `300` request dan `app.py` *stateless* (`time.sleep(0.05)` tanpa operasi database) belum membuktikan ketahanan terhadap **1 juta pengguna dalam 1 menit** (~16.667 req/detik rata-rata). Selain itu, skenario mematikan 1 instance saat *load test* berjalan (catatan `README.md`) belum tercatat hasilnya pada `JURNAL.md` maupun `bukti/`, dan `nginx/nginx.conf` baru menjalankan 1 proses (`worker_processes 1;`) tanpa redundansi Load Balancer.
3. **Pengendalian Lonjakan & Konsistensi Data:** Pada skala produksi TicketGo, Horizontal Scaling perlu dikombinasikan dengan **Waiting Room** (seperti Cloudflare Waiting Room dan batas waktu pembayaran ala KAI) untuk meredam puncak *thundering herd*, serta **sinkronisasi database/cache terpusat** agar distribusi Round Robin tetap menjaga integritas stok tiket.

---

### 6. Kesimpulan

Perbandingan eksperimental menunjukkan bahwa **Horizontal Scaling jauh lebih efektif dan tangguh dibandingkan Vertical Scaling** dalam menangani beban trafik konkuren tinggi: pada total alokasi resource yang sama (`2` CPU dan `1024 MB` RAM), 4 instance horizontal menurunkan latensi sebesar **87,56%** dan menghasilkan *throughput* **18,62 kali lipat** lebih tinggi dibanding 1 instance vertical. Vertical Scaling tetap lebih sederhana untuk skala kecil, namun cepat menemui bottleneck proses tunggal dan risiko SPOF. Untuk menghadapi kasus *thundering herd* TicketGo di lingkungan *production*, arsitektur **Horizontal Scaling** yang dipadukan dengan *auto-scaling*, *scheduled scaling*, Load Balancer redundan, sinkronisasi data terpusat, dan *waiting room* merupakan solusi yang paling tepat.

## Kesimpulan Kelompok

Berdasarkan hasil pengujian, penggunaan Nginx sebagai Load Balancer berhasil mendistribusikan trafik secara merata tanpa
kegagalan request. Horizontal Scaling menghasilkan latensi yang lebih rendah dan throughput yang lebih tinggi
dibandingkan Vertical Scaling pada simulasi ini.

Namun, penambahan instance secara manual masih memiliki keterbatasan dalam menghadapi perubahan trafik yang tidak dapat
diprediksi. Oleh karena itu, penerapan auto-scaling diperlukan agar kapasitas sistem dapat menyesuaikan kebutuhan trafik
secara otomatis, sekaligus menjaga ketersediaan layanan dan efisiensi penggunaan resource pada lingkungan production.
