# Jurnal Proses - Tugas 12

## Platform PaaS dipilih

- Nama platform & alasan: Render dipilih karena menyediakan layanan PaaS gratis, mendukung Python dan Flask, serta
  mempermudah deployment melalui GitHub. Render juga menyediakan HTTPS otomatis tanpa perlu mengatur web server secara
  manual.

## Pengujian lokal dan kendala

Saat pengujian lokal di macOS, aplikasi Flask gagal berjalan karena port 5000 sudah digunakan aplikasi lain. Kendala
tersebut diatasi dengan mengganti port menjadi 5001.

![Pengujian aplikasi Flask secara lokal](bukti/1-run-local.png)

## Konfigurasi deployment di Render

![Pengujian aplikasi Flask secara lokal](bukti/3.1-konfigurasi-render-com.png)

Root Directory diatur ke `tugas-12-implementasi-paas/app` dan Start Command menggunakan `gunicorn app:app`. Belum ada
error build/start di Render yang tercatat.

## Link aplikasi aktif

- https://foodgo-paas.onrender.com

## Log Penggunaan AI (Level 2)

> Wajib diisi sesuai kebijakan Level 2 di [`../RUBRIK-UMUM.md`](../RUBRIK-UMUM.md). Tulis "Tidak memakai AI" pada baris
> pertama jika memang tidak dipakai. Hanya untuk brainstorming ide/outline — bukan untuk kode/analisis/teks akhir.

| Tanggal    | Tool AI | Prompt yang diberikan               | Ringkasan saran/ide AI                                                                                         | Bagaimana diolah jadi tulisan/kode sendiri                                         |
|------------|---------|-------------------------------------|----------------------------------------------------------------------------------------------------------------|------------------------------------------------------------------------------------|
| 20/12/2026 | ChatGPT | gimana caranya deploy ke render.com | Mengarahkan ke [dokumentasi resmi Render](https://render.com/docs/deploy-flask) untuk proses deployment Flask. | Panduan Render diterapkan sesuai struktur repository dan kebutuhan aplikasi Flask. |