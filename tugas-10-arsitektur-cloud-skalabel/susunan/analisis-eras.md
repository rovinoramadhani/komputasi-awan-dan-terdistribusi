## Analisis Horizontal Scaling - Ditulis oleh Erastus Liubeta Septian

### 1. Tujuan dan Mekanisme Horizontal Scaling pada Simulasi

Pada studi kasus **TicketGo**, server tunggal mengalami kegagalan total akibat lonjakan **1 juta pengguna dalam 1 menit** (*thundering herd*). Untuk menjawab skenario tersebut, simulasi pada proyek ini menerapkan **Horizontal Scaling** (*scale-out*) dengan menjalankan beberapa container aplikasi Python identik (`app1`, `app2`, `app3`, hingga `app4`) yang masing-masing dibatasi `cpus: "0.5"` dan `memory: 256M` pada `docker-compose.yml`, lalu menempatkan **Nginx** (`nginx:alpine`, port `8080:80`) di depannya sebagai *Load Balancer*.

Pada `app/app.py`, setiap instance menjalankan `ThreadingHTTPServer` di port `8000` dengan simulasi beban kerja `time.sleep(0.05)` (50 ms per request) dan mengembalikan identitas `INSTANCE_ID`. Sementara itu, `nginx/nginx.conf` mendefinisikan blok `upstream app_backend` tanpa parameter penjadwalan khusus sehingga Nginx menggunakan algoritma bawaan **Round Robin** untuk membagi request secara bergiliran dan merata ke seluruh backend yang aktif (*Workload Distribution* dan *Resource Pooling*).

---

### 2. Bukti Distribusi Beban dari Load Test Horizontal

Pengujian dilakukan menggunakan `load_test.py` dengan mengirim `TOTAL_REQUESTS = 300` pada `CONCURRENCY = 30` (diproses per *batch* 30 *thread* secara konkuren) ke `http://localhost:8080/`. Berdasarkan tangkapan layar pada folder `bukti/` dan catatan `JURNAL.md`, distribusi request pada dua skenario Horizontal Scaling adalah sebagai berikut:

| Instance | Resource per Instance | Horizontal 3 Instance (`3.Instance_load_test.png`) | Horizontal 4 Instance (`4.Instance_load_test.png`) |
|---|---|---:|---:|
| `app1` | 0,5 CPU, 256 MB RAM | 100 request (33,33%) | 75 request (25,00%) |
| `app2` | 0,5 CPU, 256 MB RAM | 100 request (33,33%) | 75 request (25,00%) |
| `app3` | 0,5 CPU, 256 MB RAM | 100 request (33,33%) | 75 request (25,00%) |
| `app4` | 0,5 CPU, 256 MB RAM | - | 75 request (25,00%) |
| **Total Request** | - | **300 (100% sukses, 0 gagal)** | **300 (100% sukses, 0 gagal)** |

Data di atas membuktikan bahwa *load balancing* berjalan efektif: tidak ada satu pun instance yang menanggung seluruh trafik, dan ketika `app4` ditambahkan pada skenario *scale-up* manual, beban tiap instance langsung turun dari **100 request menjadi 75 request** (-25% beban per instance). Secara bersamaan, beban konkuren per *batch* pada tiap container turun dari **10 thread/instance** (pada 3 instance) menjadi **7–8 thread/instance** (pada 4 instance).

---

### 3. Analisis Performa: Efisiensi Scale-Out (3 → 4 Instance) vs Vertical Scaling (1 Instance)

Berdasarkan `bukti/1.Instance_load_test.png`, `bukti/3.Instance_load_test.png`, `bukti/4.Instance_load_test.png`, serta `susunan/jawaban-kelompok.md`, perbandingan metrik ketiga skenario uji adalah:

| Parameter | Vertical (1 Instance) | Horizontal (3 Instance) | Horizontal (4 Instance) |
|---|---:|---:|---:|
| **Total Alokasi Resource** | 2 CPU, 1024 MB RAM | 1,5 CPU, 768 MB RAM | 2 CPU, 1024 MB RAM |
| **Success Rate** | 100,00% (300/300) | 100,00% (300/300) | 100,00% (300/300) |
| **Durasi Total** | 12,13 detik | 0,70 detik | 0,65 detik |
| **Rata-rata Latensi** | 471,55 ms | 64,34 ms | 58,64 ms |
| **Throughput** | 24,74 req/detik | 429,12 req/detik | 460,67 req/detik |

Dari hasil eksperimen tersebut, terdapat tiga temuan utama terkait efektivitas Horizontal Scaling:

1. **Horizontal Scaling Lebih Unggul Bahkan dengan Total Resource Lebih Kecil**
   Pada konfigurasi **3 instance horizontal**, total resource yang dialokasikan sebenarnya **lebih kecil** (`1,5` CPU dan `768 MB` RAM) dibandingkan **1 instance vertical** (`2` CPU dan `1 GB` RAM). Namun, 3 instance horizontal mampu menekan rata-rata latensi sebesar **86,36%** (dari `471,55 ms` menjadi `64,34 ms`) dan meningkatkan *throughput* hingga **17,35 kali lipat** (dari `24,74` menjadi `429,12 req/detik`). Pada 1 instance vertical, seluruh 30 request per *batch* mengantre pada satu proses dan satu *socket* `app1:8000`, sehingga waktu respons membengkak jauh di atas waktu kerja simulasi `50 ms` (`time.sleep(0.05)`).

2. **Perbandingan Apple-to-Apple pada Resource Setara (4 Horizontal vs 1 Vertical)**
   Saat di-scale up menjadi **4 instance horizontal**, total alokasi resource menjadi **2 CPU dan 1024 MB RAM**—identik dengan skenario 1 instance vertical. Pada kapasitas total yang sama persis, Horizontal Scaling 4 instance menghasilkan rata-rata latensi **87,56% lebih rendah** (`58,64 ms` vs `471,55 ms`) dan *throughput* **18,62 kali lebih tinggi** (`460,67` vs `24,74 req/detik`). Hal ini menunjukkan bahwa untuk trafik konkuren tinggi seperti *thundering herd* TicketGo, mendistribusikan koneksi ke banyak *worker/instance* jauh lebih efektif daripada memperbesar kapasitas satu node tunggal.

3. **Efek Penambahan dari 3 ke 4 Instance (*Diminishing Returns* pada Beban Kecil)**
   Penambahan instance ke-4 memang tetap memperbaiki performa—durasi turun dari `0,70` menjadi `0,65` detik, latensi turun **8,86%** (`64,34 ms` → `58,64 ms`, sehingga selisih *overhead* di atas `50 ms` mengecil dari `14,34 ms` menjadi `8,64 ms`), dan *throughput* naik **7,35%** (`429,12` → `460,67 req/detik`). Namun, persentase lonjakan ini jauh lebih kecil dibandingkan lompatan dari 1 ke 3 instance karena pada 3 instance tiap container sudah berada di bawah titik jenuhnya untuk beban `300` request (`CONCURRENCY = 30`). Dalam konteks produksi, *scale-out* baru memberikan peningkatan linear yang besar apabila tiap instance yang ada memang sudah mendekati saturasi.

---

### 4. Keterbatasan Simulasi dan Kesiapan Menuju Arsitektur Cloud Skalabel

Mengacu pada `README.md`, `JURNAL.md`, kode sumber, serta catatan kritis dari anggota lain (Amirah, Assyifa, dan Rovino), penerapan Horizontal Scaling pada simulasi ini masih memiliki beberapa keterbatasan dibanding sistem *production* cloud:

1. **Skalabilitas Masih Manual (*Static* vs *Dynamic Scalability*)**
   Di `docker-compose.yml` dan `nginx/nginx.conf`, penambahan `app4` (maupun pengembalian ke 1 instance untuk uji vertical) dilakukan secara manual dengan menyunting file konfigurasi dan me-restart container—bahkan di `JURNAL.md` tercatat sempat menimbulkan kendala *orphan containers* saat jumlah instance dikurangi. Pada layanan cloud nyata seperti **AWS Auto Scaling Group** atau **Kubernetes HPA**, proses *scale-out* dan *scale-in* berjalan otomatis berdasarkan metrik trafik menggunakan komponen berikut:
   - **Metric Collector** (mis. Prometheus / AWS CloudWatch) untuk memantau CPU, memori, latensi, dan jumlah request/detik.
   - **Auto-Scaler & Scaling Policy** untuk mengambil keputusan kapan menambah atau mengurangi instance beserta batas `min` dan `max` instance (mencegah pemborosan biaya *pay-as-you-go* saat trafik sepi sekaligus memastikan kapasitas cukup saat puncak).
   - **Health Check & Dynamic Load Balancer** untuk memverifikasi kesiapan instance baru sebelum menerima trafik dan mengeluarkan instance yang mati secara otomatis.
   - **Scheduled Scaling** untuk menaikkan kapasitas sebelum jam penjualan tiket dibuka agar sistem tidak tertinggal oleh waktu *provisioning* (*cold start*).

2. **Keterbatasan Lingkungan Uji, Aplikasi, dan Resiliensi**
   - Pengujian `load_test.py` hanya mengirim `300` request secara lokal (tercatat dijalankan pada perangkat MacBook Pro RAM 36 GB) dengan `app/app.py` yang *stateless* (`time.sleep(0.05)` tanpa operasi database). Ini belum membuktikan ketahanan terhadap **1 juta pengguna dalam 1 menit** (~16.667 request/detik rata-rata).
   - Catatan `README.md` meminta pencatatan skenario saat **1 instance dimatikan ketika load test berjalan**, namun bukti eksekusi uji *failover* tersebut belum didokumentasikan di `JURNAL.md` maupun `bukti/`. Selain itu, pada `nginx/nginx.conf` baru terdapat 1 instance Nginx (`worker_processes 1;`) tanpa redundansi Load Balancer maupun konfigurasi *health check* aktif, sehingga Nginx masih berpotensi menjadi *Single Point of Failure* (SPOF).
   - Untuk aplikasi pemesanan tiket nyata, Horizontal Scaling harus dipadukan dengan **sinkronisasi data/stok terpusat** (database transaksional atau *distributed cache* seperti Redis agar tidak terjadi *double booking*) serta **Waiting Room** (untuk membatasi laju masuk pengguna pada detik-detik awal *thundering herd*).

---

### 5. Kesimpulan

Berdasarkan seluruh hasil pengujian dalam folder tugas ini, **Horizontal Scaling terbukti jauh lebih tangguh dan efisien dibandingkan Vertical Scaling** untuk menghadapi lonjakan trafik konkuren. Pada alokasi resource total yang sama (2 CPU dan 1024 MB RAM), 4 instance horizontal mampu mempertahankan waktu respons mendekati waktu pemrosesan dasar (`58,64 ms` terhadap simulasi `50 ms`) dan mencatat *throughput* **18,62 kali lebih tinggi** daripada 1 instance vertical. Meski demikian, agar mampu menopang skenario *thundering herd* TicketGo di lingkungan *production*, pola Horizontal Scaling ini harus dilengkapi mekanisme *auto-scaling* otomatis, *scheduled scaling*, Load Balancer yang redundan, sinkronisasi stok terpusat, serta *waiting room*.
