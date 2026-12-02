from datetime import date, datetime
from decimal import Decimal
from flask import Blueprint, current_app, flash, jsonify, redirect, render_template, request, url_for
from sqlalchemy import text
from sqlalchemy.exc import IntegrityError, SQLAlchemyError

from app import db
from app.models import (
    DokterGigi,
    JadwalPraktik,
    JanjiTemu,
    LayananMedis,
    Pasien,
    Pembayaran,
    Perawat,
    RekamMedis,
    ResepObat,
)

bp = Blueprint("main", __name__)


@bp.app_context_processor
def inject_db_info() -> dict:
    """Expose active MySQL/MariaDB connection info to all templates."""
    return {"db_info": current_app.config.get("DB_INFO", {})}


def _commit_with_feedback(success_msg: str) -> bool:
    """Commit active transaction and surface database constraint errors cleanly."""
    try:
        db.session.commit()
        flash(success_msg, "success")
        return True
    except IntegrityError as exc:
        db.session.rollback()
        flash(f"Gagal menyimpan karena aturan integritas/relasi data: {exc.orig}", "danger")
        return False
    except SQLAlchemyError as exc:
        db.session.rollback()
        flash(f"Terjadi kesalahan database: {exc}", "danger")
        return False


def _redirect_back(endpoint: str):
    return redirect(url_for(endpoint))


@bp.route("/")
def dashboard():
    db_error = None
    stats = {
        "pasien": 0,
        "dokter": 0,
        "janji": 0,
        "rekam": 0,
        "pembayaran": 0,
        "layanan": 0,
    }
    janji_terbaru = []
    try:
        stats = {
            "pasien": Pasien.query.count(),
            "dokter": DokterGigi.query.count(),
            "janji": JanjiTemu.query.count(),
            "rekam": RekamMedis.query.count(),
            "pembayaran": Pembayaran.query.count(),
            "layanan": LayananMedis.query.count(),
        }
        janji_terbaru = (
            JanjiTemu.query.order_by(JanjiTemu.tanggal_janji.desc(), JanjiTemu.jam_janji.desc())
            .limit(5)
            .all()
        )
    except SQLAlchemyError as exc:
        db_error = str(exc)

    return render_template(
        "dashboard.html",
        stats=stats,
        janji_terbaru=janji_terbaru,
        db_error=db_error,
    )


@bp.route("/test-db")
def test_db():
    """Endpoint verifikasi koneksi ke MySQL/MariaDB phpMyAdmin."""
    try:
        version = db.session.execute(text("SELECT VERSION()")).scalar()
        return jsonify(
            {
                "status": "terhubung",
                "database": current_app.config.get("DB_INFO", {}),
                "server_version": version,
                "ringkasan_tabel": {
                    "pasien": Pasien.query.count(),
                    "dokter_gigi": DokterGigi.query.count(),
                    "perawat": Perawat.query.count(),
                    "layanan_medis": LayananMedis.query.count(),
                    "jadwal_praktik": JadwalPraktik.query.count(),
                    "janji_temu": JanjiTemu.query.count(),
                    "rekam_medis": RekamMedis.query.count(),
                    "resep_obat": ResepObat.query.count(),
                    "pembayaran": Pembayaran.query.count(),
                },
            }
        )
    except Exception as exc:
        return jsonify({"status": "gagal", "error": str(exc)}), 500


@bp.route("/pasien")
def list_pasien():
    q = request.args.get("q", "").strip()
    query = Pasien.query
    if q:
        pattern = f"%{q}%"
        query = query.filter(
            (Pasien.nama_lengkap.ilike(pattern)) | (Pasien.nik.ilike(pattern))
        )
    daftar_pasien = query.order_by(Pasien.id_pasien.desc()).all()
    return render_template("pasien.html", daftar_pasien=daftar_pasien, q=q)


@bp.route("/pasien/tambah", methods=["POST"])
def tambah_pasien():
    pasien = Pasien(
        nama_lengkap=request.form["nama_lengkap"].strip(),
        nik=request.form["nik"].strip(),
        jenis_kelamin=request.form["jenis_kelamin"],
        tanggal_lahir=date.fromisoformat(request.form["tanggal_lahir"]),
        alamat=request.form["alamat"].strip(),
        no_telepon=request.form["no_telepon"].strip(),
        email=request.form.get("email", "").strip() or None,
        golongan_darah=request.form.get("golongan_darah", "").strip() or None,
        riwayat_alergi=request.form.get("riwayat_alergi", "").strip() or None,
    )
    db.session.add(pasien)
    _commit_with_feedback("Data pasien berhasil ditambahkan.")
    return _redirect_back("main.list_pasien")


@bp.route("/pasien/<int:id_pasien>/edit", methods=["POST"])
def edit_pasien(id_pasien: int):
    pasien = db.get_or_404(Pasien, id_pasien)
    pasien.nama_lengkap = request.form["nama_lengkap"].strip()
    pasien.nik = request.form["nik"].strip()
    pasien.jenis_kelamin = request.form["jenis_kelamin"]
    pasien.tanggal_lahir = date.fromisoformat(request.form["tanggal_lahir"])
    pasien.alamat = request.form["alamat"].strip()
    pasien.no_telepon = request.form["no_telepon"].strip()
    pasien.email = request.form.get("email", "").strip() or None
    pasien.golongan_darah = request.form.get("golongan_darah", "").strip() or None
    pasien.riwayat_alergi = request.form.get("riwayat_alergi", "").strip() or None
    _commit_with_feedback("Data pasien berhasil diperbarui.")
    return _redirect_back("main.list_pasien")


@bp.route("/pasien/<int:id_pasien>/hapus", methods=["POST"])
def hapus_pasien(id_pasien: int):
    pasien = db.get_or_404(Pasien, id_pasien)
    db.session.delete(pasien)
    _commit_with_feedback("Data pasien berhasil dihapus.")
    return _redirect_back("main.list_pasien")


@bp.route("/janji-temu")
def list_janji_temu():
    daftar_janji = JanjiTemu.query.order_by(
        JanjiTemu.tanggal_janji.desc(), JanjiTemu.jam_janji.desc()
    ).all()
    return render_template(
        "janji_temu.html",
        daftar_janji=daftar_janji,
        pasien_list=Pasien.query.order_by(Pasien.nama_lengkap).all(),
        dokter_list=DokterGigi.query.filter_by(status_aktif="aktif").all(),
        layanan_list=LayananMedis.query.filter_by(status_aktif="aktif").all(),
        jadwal_list=JadwalPraktik.query.filter_by(status="aktif").all(),
    )


@bp.route("/janji-temu/tambah", methods=["POST"])
def tambah_janji_temu():
    janji = JanjiTemu(
        id_pasien=int(request.form["id_pasien"]),
        id_dokter=int(request.form["id_dokter"]),
        id_layanan=int(request.form["id_layanan"]),
        id_jadwal=int(request.form["id_jadwal"]),
        tanggal_janji=date.fromisoformat(request.form["tanggal_janji"]),
        jam_janji=datetime.strptime(request.form["jam_janji"], "%H:%M").time(),
        keluhan=request.form.get("keluhan", "").strip() or None,
        status="terjadwal",
    )
    db.session.add(janji)
    _commit_with_feedback("Janji temu baru berhasil dibuat.")
    return _redirect_back("main.list_janji_temu")


@bp.route("/janji-temu/<int:id_janji>/status", methods=["POST"])
def update_status_janji(id_janji: int):
    janji = db.get_or_404(JanjiTemu, id_janji)
    status_baru = request.form.get("status", "terjadwal")
    if status_baru in {"terjadwal", "selesai", "batal"}:
        janji.status = status_baru
        _commit_with_feedback(f"Status janji temu #{id_janji} diubah menjadi {status_baru}.")
    else:
        flash("Status tidak valid.", "warning")
    return _redirect_back("main.list_janji_temu")


@bp.route("/rekam-medis")
def list_rekam_medis():
    daftar_rekam = RekamMedis.query.order_by(RekamMedis.tanggal_pemeriksaan.desc()).all()
    return render_template(
        "rekam_medis.html",
        daftar_rekam=daftar_rekam,
        janji_list=JanjiTemu.query.order_by(JanjiTemu.id_janji.desc()).all(),
        perawat_list=Perawat.query.filter_by(status_aktif="aktif").all(),
    )


@bp.route("/rekam-medis/tambah", methods=["POST"])
def tambah_rekam_medis():
    janji = db.get_or_404(JanjiTemu, int(request.form["id_janji"]))
    rekam = RekamMedis(
        id_janji=janji.id_janji,
        id_pasien=janji.id_pasien,
        id_dokter=janji.id_dokter,
        id_perawat=int(request.form["id_perawat"]),
        tanggal_pemeriksaan=date.fromisoformat(request.form["tanggal_pemeriksaan"]),
        diagnosis=request.form["diagnosis"].strip(),
        tindakan=request.form["tindakan"].strip(),
        catatan_dokter=request.form.get("catatan_dokter", "").strip() or None,
        kondisi_gigi=request.form.get("kondisi_gigi", "").strip() or None,
    )
    janji.status = "selesai"
    db.session.add(rekam)
    _commit_with_feedback("Rekam medis berhasil disimpan.")
    return _redirect_back("main.list_rekam_medis")


@bp.route("/resep-obat/tambah", methods=["POST"])
def tambah_resep_obat():
    resep = ResepObat(
        id_rekam=int(request.form["id_rekam"]),
        nama_obat=request.form["nama_obat"].strip(),
        dosis=request.form["dosis"].strip(),
        frekuensi=request.form["frekuensi"].strip(),
        jumlah=int(request.form.get("jumlah") or 1),
        satuan=request.form["satuan"].strip(),
        aturan_pakai=request.form.get("aturan_pakai", "").strip() or None,
        catatan=request.form.get("catatan", "").strip() or None,
    )
    db.session.add(resep)
    _commit_with_feedback("Resep obat berhasil ditambahkan.")
    return _redirect_back("main.list_rekam_medis")


@bp.route("/pembayaran")
def list_pembayaran():
    daftar_pembayaran = Pembayaran.query.order_by(Pembayaran.id_pembayaran.desc()).all()
    return render_template(
        "pembayaran.html",
        daftar_pembayaran=daftar_pembayaran,
        janji_list=JanjiTemu.query.order_by(JanjiTemu.id_janji.desc()).all(),
    )


@bp.route("/pembayaran/tambah", methods=["POST"])
def tambah_pembayaran():
    janji = db.get_or_404(JanjiTemu, int(request.form["id_janji"]))
    total_biaya = Decimal(request.form.get("total_biaya") or janji.layanan.biaya)
    diskon = Decimal(request.form.get("diskon") or "0")
    total_bayar = max(Decimal("0"), total_biaya - diskon)
    status_pembayaran = request.form.get("status_pembayaran", "lunas")
    nomor_invoice = f"INV-{datetime.now().strftime('%Y%m%d%H%M%S')}-{janji.id_janji}"

    pembayaran = Pembayaran(
        id_janji=janji.id_janji,
        id_pasien=janji.id_pasien,
        total_biaya=total_biaya,
        diskon=diskon,
        total_bayar=total_bayar,
        metode_pembayaran=request.form.get("metode_pembayaran", "tunai"),
        status_pembayaran=status_pembayaran,
        tanggal_pembayaran=datetime.now() if status_pembayaran == "lunas" else None,
        nomor_invoice=nomor_invoice,
    )
    db.session.add(pembayaran)
    _commit_with_feedback(f"Pembayaran {nomor_invoice} berhasil dicatat.")
    return _redirect_back("main.list_pembayaran")


@bp.route("/pembayaran/<int:id_pembayaran>/lunas", methods=["POST"])
def lunasi_pembayaran(id_pembayaran: int):
    pembayaran = db.get_or_404(Pembayaran, id_pembayaran)
    pembayaran.status_pembayaran = "lunas"
    pembayaran.tanggal_pembayaran = datetime.now()
    _commit_with_feedback(f"Invoice {pembayaran.nomor_invoice} ditandai lunas.")
    return _redirect_back("main.list_pembayaran")


@bp.route("/master")
def master_data():
    return render_template(
        "master_data.html",
        dokter_list=DokterGigi.query.order_by(DokterGigi.id_dokter).all(),
        perawat_list=Perawat.query.order_by(Perawat.id_perawat).all(),
        layanan_list=LayananMedis.query.order_by(LayananMedis.id_layanan).all(),
        jadwal_list=JadwalPraktik.query.order_by(JadwalPraktik.id_jadwal).all(),
    )
