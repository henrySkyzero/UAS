# 🦷 Sistem Manajemen Klinik Gigi (Python Flask + phpMyAdmin)

Aplikasi web manajemen klinik gigi berbasis **Python (Flask)** yang langsung terhubung ke database **MySQL / MariaDB (phpMyAdmin)** menggunakan skema dari `uas.revisi.sql` (nama database: `uas`).

## 📁 Struktur Proyek
- `app/__init__.py` — Inisialisasi Flask & pembentuk koneksi `mysql+pymysql://` ke phpMyAdmin
- `app/models.py` — 9 model SQLAlchemy sesuai tabel pada `uas.revisi.sql`
- `app/routes.py` — Logika routing web (Dashboard, CRUD Pasien, Janji Temu, Rekam Medis & Resep, Pembayaran, Master Data) + `/test-db`
- `app/templates/` — Tampilan HTML dengan Bootstrap 5
- `run.py` — File utama untuk menjalankan server di komputer lokal
- `api/index.py` & `vercel.json` — Disiapkan jika nanti ingin deploy ke Vercel dengan MySQL cloud

## 🚀 Cara Menjalankan & Konek ke phpMyAdmin

1. **Import `uas.revisi.sql` di phpMyAdmin** ke database bernama `uas`.
2. **Buat Virtual Environment & Install Dependencies**:
   ```bash
   cd klinik_gigi_web
   python3 -m venv venv
   source venv/bin/activate      # Windows: venv\Scripts\activate
   pip install -r requirements.txt
   ```
3. **Konfigurasi `.env`**:
   ```bash
   cp .env.example .env
   ```
   Sesuaikan `DB_HOST`, `DB_PORT`, `DB_USER`, `DB_PASSWORD`, dan `DB_NAME=uas` dengan setting MariaDB/MySQL Anda.
4. **Jalankan Web Python**:
   ```bash
   python run.py
   ```
   Lalu buka `http://127.0.0.1:5000` dan `http://127.0.0.1:5000/test-db`.
