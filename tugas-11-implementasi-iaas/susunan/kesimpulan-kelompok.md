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