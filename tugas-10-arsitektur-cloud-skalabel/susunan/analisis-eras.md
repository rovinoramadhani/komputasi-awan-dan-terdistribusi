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
