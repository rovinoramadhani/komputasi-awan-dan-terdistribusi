"""
Tugas 12 - Aplikasi Flask sederhana untuk dideploy ke platform PaaS.
"""

import datetime
import os

from flask import Flask, jsonify

app = Flask(__name__)

NAMA_KELOMPOK = "Kelompok Tidak Diketahui - Rovino Ramadhani (103072400031), Assyifa Dwi Safitri(103072400064), Amirah Essary Yunsarah Sujuthi (103072400077), Erastus Liubeta Septian(103072400020)"


@app.route("/")
def index():
    # TODO 1: kembalikan response yang menampilkan NAMA_KELOMPOK dan
    # waktu server saat ini (datetime.datetime.now()).
    waktu_server = datetime.datetime.now().strftime("%Y-%m-%d %H:%M:%S")
    return f"Nama kelompok: {NAMA_KELOMPOK}<br>Waktu server: {waktu_server}"


@app.route("/health")
def health():
    # TODO 2: kembalikan JSON status sehat, mis. {"status": "ok", "timestamp": ...}
    return jsonify({
        "status": "ok",
        "timestamp": datetime.datetime.now().isoformat()
    })


if __name__ == "__main__":
    # Platform PaaS umumnya menyediakan PORT lewat environment variable.
    port = int(os.environ.get("PORT", 5000))
    app.run(host="0.0.0.0", port=port)
