## Kesimpulan Kelompok

Hasil audit menunjukkan bahwa `bad_app.py` memiliki pelanggaran pada Factor II - Dependencies dan Factor III - Config.
Library `requests` belum dikunci versinya, sedangkan kredensial, endpoint, dan path log masih ditulis langsung dalam
kode. Pada Factor I - Codebase, belum ditemukan bukti pelanggaran dari kode saja.

Perbaikan melalui `fixed_app.py` dilakukan dengan memindahkan konfigurasi ke environment variable dan mengunci versi
dependency dalam `requirements.txt`. Pengujian lokal berhasil dijalankan tanpa error setelah dependency dan environment
variable disiapkan.

Penerapan prinsip Twelve-Factor App membantu menjaga konsistensi dependency dan mempermudah pemindahan aplikasi ke
lingkungan lain. File `bad_app.py` tetap dipertahankan sebagai bukti sebelum perbaikan.