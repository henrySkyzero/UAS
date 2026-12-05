# 🦷 Sistem Manajemen Klinik Gigi (Python Flask + phpMyAdmin)

Aplikasi web manajemen klinik gigi berbasis **Python (Flask)** yang terhubung ke database **MySQL / MariaDB (phpMyAdmin)** menggunakan skema `uas.sql` (nama database: `uas`).

## 📁 Struktur Proyek
- `app/__init__.py` — Inisialisasi Flask & pembentuk koneksi `mysql+pymysql://` ke phpMyAdmin
- `app/models.py` — model SQLAlchemy sesuai tabel pada `uas.sql`
- `app/routes.py` — Logika routing web (Dashboard, CRUD Pasien, Janji Temu, Rekam Medis & Resep, Pembayaran, Master Data) + `/test-db`
- `app/templates/` — Tampilan HTML dengan Bootstrap 5
- `run.py` — File utama untuk menjalankan server di komputer lokal
- `api/index.py` & `vercel.json` — Disiapkan jika nanti ingin deploy ke Vercel dengan MySQL cloud

## 🚀 Cara Menjalankan & Konek ke phpMyAdmin

1. **Instalasi baru:** buat database bernama `uas`, lalu import seluruh `uas.sql` di phpMyAdmin.
2. **Buat Virtual Environment & Install Dependencies**:
   ```bash
   cd klinik_gigi_web
   python3 -m venv venv
   source venv/bin/activate      # Windows: venv\Scripts\activate
   pip install -r requirements.txt
   ```
   Build UI Mantine satu kali setelah checkout atau setelah mengubah frontend:
   ```bash
   npm install
   npm run build
   ```
3. **Konfigurasi `.env`**:
   ```bash
   cp .env.example .env
   ```
   Sesuaikan `DB_HOST`, `DB_PORT`, `DB_USER`, `DB_PASSWORD`, dan `DB_NAME=uas` dengan setting MariaDB/MySQL Anda.
4. **Perbarui database yang sudah ada tanpa menghapus data:** di phpMyAdmin pilih database `uas`, buka tab **SQL**, lalu jalankan hanya blok mulai dari komentar `Pemutakhiran aman untuk database uas yang sudah digunakan` sampai akhir `uas.sql`. Blok ini membuat atau memperbarui tabel akun/permintaan dan menambahkan akun demo bila belum ada. Jangan import ulang seluruh dump ke database aktif; bagian awal berisi pembuatan tabel dan data contoh.
5. **Buat akun admin pertama**:
   ```bash
   flask --app run.py buat-admin
   ```
   Perintah ini meminta username dan password di terminal. Tidak ada akun/password bawaan.
6. **Jalankan Web Python**:
   ```bash
   python run.py
   ```
   Buka `http://127.0.0.1:5000`; semua halaman klinik memerlukan login. Pasien dapat mendaftar sendiri, mengirim permintaan jadwal, dan melihat balasan. Dokter hanya meninjau permintaan yang ditujukan kepadanya. Perawat diarahkan ke rekam medis, sedangkan admin memiliki akses seluruh manajemen klinik.

### Akun demo lokal

Impor seluruh `uas.sql` pada instalasi baru, atau jalankan blok pemutakhiran di
langkah 4 pada database lama. Akun demo berikut akan tersedia tanpa perlu
menambah akun secara manual di phpMyAdmin:

| Peran | Username |
|---|---|
| Admin | `admin.demo` |
| Pasien | `pasien.ahmad` |
| Dokter | `dokter.andi` |
| Perawat | `perawat.rina` |

Password untuk semua akun demo: `KlinikDemo123!`. Akun ini hanya untuk
pengembangan lokal; ganti password atau hapus akun demo sebelum aplikasi
dipublikasikan.

Jika Flask juga berjalan di Docker pada network yang sama dengan MariaDB,
gunakan nama service database sebagai `DB_HOST` (contohnya `db`), bukan
`127.0.0.1`. phpMyAdmin adalah antarmuka pengelola database; Flask harus
terhubung langsung ke service MySQL/MariaDB.

Login, pendaftaran, dan formulir pengajuan jadwal memakai komponen Mantine yang dibangun lokal ke `app/static/generated/`. Jalankan `npm run build` sebelum deploy agar bundle frontend terbaru ikut dipakai.
