# Jurnal Proses — Tugas 13

# Jurnal Proses - Tugas 13

## Proses audit

- Pada pemeriksaan awal, ditemukan konfigurasi `DATABASE_URL` dan `PAYMENT_API_KEY` yang ditulis langsung dalam kode.
  Library `requests` juga belum memiliki versi dependency yang terkunci. Setelah diskusi ulang, ditemukan URL payment
  gateway yang hardcoded serta `LOG_PATH` yang masih menggunakan path lokal macOS. Pada Factor I, belum ditemukan bukti
  pelanggaran Codebase dari kode saja.

## Proses perbaikan

- Kendala saat membuat `fixed_app.py` adalah menyesuaikan konfigurasi agar seluruh nilainya dapat dibaca melalui
  environment variable. Saat pengujian, muncul error `ModuleNotFoundError` karena library `requests` belum terinstal.
  Kendala diatasi dengan memasang dependency dari `requirements.txt` pada virtual environment. Setelah environment
  variable diatur melalui Terminal, aplikasi berhasil dijalankan tanpa error.

## Log Penggunaan AI (Level 2)

> Wajib diisi sesuai kebijakan Level 2 di [`../RUBRIK-UMUM.md`](../RUBRIK-UMUM.md). Tulis "Tidak memakai AI" pada baris
> pertama jika memang tidak dipakai. Hanya untuk brainstorming ide/outline — bukan untuk kode/analisis/teks akhir.

| Tanggal | Tool AI | Prompt yang diberikan | Ringkasan saran/ide AI | Bagaimana diolah jadi tulisan/kode sendiri |
|---------|---------|-----------------------|------------------------|--------------------------------------------|
| ...     | ...     | ...                   | ...                    | ...                                        |
