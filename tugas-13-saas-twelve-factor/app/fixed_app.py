"""
Tugas 13 - Contoh Aplikasi "Sesudah" Audit Twelve-Factor App

File bad_app.py tetap disimpan sebagai bukti "before" untuk laporan audit.

(Kode ini dibuat untuk memperbaiki pelanggaran prinsip
Twelve-Factor App tanpa mengubah tujuan utama aplikasi.)
"""

import os

import requests  # Pada bad_app.py, dipakai tapi tidak pernah dicantumkan di file dependency manapun

DATABASE_URL = os.environ["DATABASE_URL"]
PAYMENT_API_KEY = os.environ["PAYMENT_API_KEY"]
PAYMENT_API_URL = os.environ["PAYMENT_API_URL"]
LOG_PATH = os.environ["LOG_PATH"]


def kirim_notifikasi_pembayaran(user_id, jumlah):
    """Kirim notifikasi ke payment gateway eksternal (contoh saja, tidak benar-benar dipanggil)."""
    response = requests.post(
        PAYMENT_API_URL,
        headers={"Authorization": f"Bearer {PAYMENT_API_KEY}"},
        json={"user_id": user_id, "jumlah": jumlah},
        timeout=10,
    )
    return response.status_code


def catat_log(pesan):
    with open(LOG_PATH, "a", encoding="utf-8") as f:
        f.write(pesan + "\n")


if __name__ == "__main__":
    print("Konfigurasi database siap digunakan.")
    catat_log("Aplikasi dimulai")
