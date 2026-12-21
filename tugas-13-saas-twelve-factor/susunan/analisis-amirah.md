## 2. Analisis Factor II - Dependencies - Ditulis Oleh Amirah Essary Yunsarah Sujuthi

Pada file `bad_app.py`, kami menemukan penggunaan library `requests` pada fungsi `kirim_notifikasi_pembayaran()` untuk mengirimkan data pembayaran ke payment gateway melalui `requests.post()`. Namun, library tersebut belum dicantumkan dalam file dependensi dan belum ditentukan versi yang digunakan.

Permasalahan ini dapat menyebabkan aplikasi yang berjalan di laptop pengembang belum tentu dapat berjalan di perangkat lain atau server. Hal tersebut terjadi karena setiap perangkat belum tentu memiliki library `requests` dengan versi yang sama atau bahkan belum menginstalnya. Perbedaan versi juga dapat menimbulkan masalah kompatibilitas saat aplikasi dijalankan.

Saat melakukan pengujian awal pada `fixed_app.py`, kami mengalami kendala berupa `ModuleNotFoundError` karena library `requests` belum terinstal. Untuk mengatasinya, kami mencantumkan `requests==2.32.5` pada file `requirements.txt`, kemudian menginstalnya melalui perintah `pip install -r requirements.txt` di dalam virtual environment.

Penggunaan `requirements.txt` memudahkan kami mengetahui library yang dibutuhkan aplikasi beserta versinya. Dengan mengunci versi `requests`, setiap anggota kelompok dapat menggunakan versi yang sama tanpa harus menentukan atau menginstalnya secara manual satu per satu.

Kami juga menggunakan virtual environment (`.venv`) agar library yang digunakan pada proyek FoodGo terpisah dari library milik proyek lain. Dengan demikian, perubahan versi library pada proyek lain tidak memengaruhi lingkungan aplikasi FoodGo. Setelah dependensi terinstal dan konfigurasi yang diperlukan telah diatur, kami berhasil menjalankan `fixed_app.py` tanpa error.

Perbaikan ini sesuai dengan prinsip Factor II - Dependencies, yaitu setiap dependensi yang dibutuhkan aplikasi harus dicantumkan secara jelas dan diisolasi agar aplikasi tidak bergantung pada library yang sudah tersedia di perangkat pengembang.