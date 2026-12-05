from datetime import date, datetime
from app import db


class TimestampMixin:
    """Mixin kolom audit created_at dan updated_at untuk semua tabel."""

    created_at = db.Column(db.DateTime, nullable=False, default=datetime.now)
    updated_at = db.Column(
        db.DateTime, nullable=False, default=datetime.now, onupdate=datetime.now
    )


class Pasien(TimestampMixin, db.Model):
    __tablename__ = "pasien"

    id_pasien = db.Column(db.Integer, primary_key=True)
    nama_lengkap = db.Column(db.String(100), nullable=False)
    nik = db.Column(db.String(16), unique=True, nullable=False)
    jenis_kelamin = db.Column(db.String(1), nullable=False)
    tanggal_lahir = db.Column(db.Date, nullable=False)
    alamat = db.Column(db.Text, nullable=False)
    no_telepon = db.Column(db.String(15), nullable=False)
    email = db.Column(db.String(100), nullable=True)
    golongan_darah = db.Column(db.String(3), nullable=True)
    riwayat_alergi = db.Column(db.Text, nullable=True)
    tanggal_daftar = db.Column(db.Date, nullable=False, default=date.today)

    janji_list = db.relationship("JanjiTemu", back_populates="pasien", lazy=True)
    rekam_list = db.relationship("RekamMedis", back_populates="pasien", lazy=True)
    pembayaran_list = db.relationship("Pembayaran", back_populates="pasien", lazy=True)


class DokterGigi(TimestampMixin, db.Model):
    __tablename__ = "dokter_gigi"

    id_dokter = db.Column(db.Integer, primary_key=True)
    nama_lengkap = db.Column(db.String(100), nullable=False)
    nip = db.Column(db.String(20), unique=True, nullable=False)
    str_number = db.Column(db.String(30), unique=True, nullable=False)
    spesialisasi = db.Column(db.String(50), nullable=False)
    no_telepon = db.Column(db.String(15), nullable=False)
    email = db.Column(db.String(100), nullable=True)
    status_aktif = db.Column(db.String(10), nullable=False, default="aktif")

    jadwal_list = db.relationship("JadwalPraktik", back_populates="dokter", lazy=True)
    janji_list = db.relationship("JanjiTemu", back_populates="dokter", lazy=True)
    rekam_list = db.relationship("RekamMedis", back_populates="dokter", lazy=True)


class Perawat(TimestampMixin, db.Model):
    __tablename__ = "perawat"

    id_perawat = db.Column(db.Integer, primary_key=True)
    nama_lengkap = db.Column(db.String(100), nullable=False)
    nip = db.Column(db.String(20), unique=True, nullable=False)
    sip_number = db.Column(db.String(30), unique=True, nullable=False)
    no_telepon = db.Column(db.String(15), nullable=False)
    shift = db.Column(db.String(10), nullable=False, default="pagi")
    status_aktif = db.Column(db.String(10), nullable=False, default="aktif")

    rekam_list = db.relationship("RekamMedis", back_populates="perawat", lazy=True)


class LayananMedis(TimestampMixin, db.Model):
    __tablename__ = "layanan_medis"

    id_layanan = db.Column(db.Integer, primary_key=True)
    nama_layanan = db.Column(db.String(100), nullable=False)
    deskripsi = db.Column(db.Text, nullable=True)
    kategori = db.Column(db.String(50), nullable=False)
    biaya = db.Column(db.Numeric(12, 2), nullable=False, default=0)
    estimasi_waktu_menit = db.Column(db.Integer, nullable=False, default=30)
    status_aktif = db.Column(db.String(10), nullable=False, default="aktif")

    janji_list = db.relationship("JanjiTemu", back_populates="layanan", lazy=True)


class JadwalPraktik(TimestampMixin, db.Model):
    __tablename__ = "jadwal_praktik"

    id_jadwal = db.Column(db.Integer, primary_key=True)
    id_dokter = db.Column(
        db.Integer,
        db.ForeignKey("dokter_gigi.id_dokter", onupdate="CASCADE", ondelete="RESTRICT"),
        nullable=False,
    )
    hari = db.Column(db.String(10), nullable=False)
    jam_mulai = db.Column(db.Time, nullable=False)
    jam_selesai = db.Column(db.Time, nullable=False)
    kuota_pasien = db.Column(db.Integer, nullable=False, default=10)
    status = db.Column(db.String(10), nullable=False, default="aktif")

    dokter = db.relationship("DokterGigi", back_populates="jadwal_list")
    janji_list = db.relationship("JanjiTemu", back_populates="jadwal", lazy=True)


class JanjiTemu(TimestampMixin, db.Model):
    __tablename__ = "janji_temu"

    id_janji = db.Column(db.Integer, primary_key=True)
    id_pasien = db.Column(
        db.Integer,
        db.ForeignKey("pasien.id_pasien", onupdate="CASCADE", ondelete="RESTRICT"),
        nullable=False,
    )
    id_dokter = db.Column(
        db.Integer,
        db.ForeignKey("dokter_gigi.id_dokter", onupdate="CASCADE", ondelete="RESTRICT"),
        nullable=False,
    )
    id_layanan = db.Column(
        db.Integer,
        db.ForeignKey("layanan_medis.id_layanan", onupdate="CASCADE", ondelete="RESTRICT"),
        nullable=False,
    )
    id_jadwal = db.Column(
        db.Integer,
        db.ForeignKey("jadwal_praktik.id_jadwal", onupdate="CASCADE", ondelete="RESTRICT"),
        nullable=False,
    )
    tanggal_janji = db.Column(db.Date, nullable=False)
    jam_janji = db.Column(db.Time, nullable=False)
    keluhan = db.Column(db.Text, nullable=True)
    status = db.Column(db.String(15), nullable=False, default="terjadwal")

    pasien = db.relationship("Pasien", back_populates="janji_list")
    dokter = db.relationship("DokterGigi", back_populates="janji_list")
    layanan = db.relationship("LayananMedis", back_populates="janji_list")
    jadwal = db.relationship("JadwalPraktik", back_populates="janji_list")
    rekam_list = db.relationship("RekamMedis", back_populates="janji", lazy=True)
    pembayaran_list = db.relationship("Pembayaran", back_populates="janji", lazy=True)


class RekamMedis(TimestampMixin, db.Model):
    __tablename__ = "rekam_medis"

    id_rekam = db.Column(db.Integer, primary_key=True)
    id_janji = db.Column(
        db.Integer,
        db.ForeignKey("janji_temu.id_janji", onupdate="CASCADE", ondelete="RESTRICT"),
        nullable=False,
    )
    id_pasien = db.Column(
        db.Integer,
        db.ForeignKey("pasien.id_pasien", onupdate="CASCADE", ondelete="RESTRICT"),
        nullable=False,
    )
    id_dokter = db.Column(
        db.Integer,
        db.ForeignKey("dokter_gigi.id_dokter", onupdate="CASCADE", ondelete="RESTRICT"),
        nullable=False,
    )
    id_perawat = db.Column(
        db.Integer,
        db.ForeignKey("perawat.id_perawat", onupdate="CASCADE", ondelete="RESTRICT"),
        nullable=False,
    )
    tanggal_pemeriksaan = db.Column(db.Date, nullable=False)
    diagnosis = db.Column(db.Text, nullable=False)
    tindakan = db.Column(db.Text, nullable=False)
    catatan_dokter = db.Column(db.Text, nullable=True)
    kondisi_gigi = db.Column(db.Text, nullable=True)

    janji = db.relationship("JanjiTemu", back_populates="rekam_list")
    pasien = db.relationship("Pasien", back_populates="rekam_list")
    dokter = db.relationship("DokterGigi", back_populates="rekam_list")
    perawat = db.relationship("Perawat", back_populates="rekam_list")
    resep_list = db.relationship(
        "ResepObat",
        back_populates="rekam",
        cascade="all, delete-orphan",
        lazy=True,
    )


class ResepObat(TimestampMixin, db.Model):
    __tablename__ = "resep_obat"

    id_resep = db.Column(db.Integer, primary_key=True)
    id_rekam = db.Column(
        db.Integer,
        db.ForeignKey("rekam_medis.id_rekam", onupdate="CASCADE", ondelete="CASCADE"),
        nullable=False,
    )
    nama_obat = db.Column(db.String(100), nullable=False)
    dosis = db.Column(db.String(50), nullable=False)
    frekuensi = db.Column(db.String(50), nullable=False)
    jumlah = db.Column(db.Integer, nullable=False, default=1)
    satuan = db.Column(db.String(20), nullable=False)
    aturan_pakai = db.Column(db.Text, nullable=True)
    catatan = db.Column(db.Text, nullable=True)

    rekam = db.relationship("RekamMedis", back_populates="resep_list")


class Pembayaran(TimestampMixin, db.Model):
    __tablename__ = "pembayaran"

    id_pembayaran = db.Column(db.Integer, primary_key=True)
    id_janji = db.Column(
        db.Integer,
        db.ForeignKey("janji_temu.id_janji", onupdate="CASCADE", ondelete="RESTRICT"),
        nullable=False,
    )
    id_pasien = db.Column(
        db.Integer,
        db.ForeignKey("pasien.id_pasien", onupdate="CASCADE", ondelete="RESTRICT"),
        nullable=False,
    )
    total_biaya = db.Column(db.Numeric(12, 2), nullable=False, default=0)
    diskon = db.Column(db.Numeric(12, 2), nullable=False, default=0)
    total_bayar = db.Column(db.Numeric(12, 2), nullable=False, default=0)
    metode_pembayaran = db.Column(db.String(15), nullable=False, default="tunai")
    status_pembayaran = db.Column(
        db.String(15), nullable=False, default="belum_lunas"
    )
    tanggal_pembayaran = db.Column(db.DateTime, nullable=True)
    nomor_invoice = db.Column(db.String(30), unique=True, nullable=False)

    janji = db.relationship("JanjiTemu", back_populates="pembayaran_list")
    pasien = db.relationship("Pasien", back_populates="pembayaran_list")



class User(TimestampMixin, db.Model):
    """Akun login. role: admin / dokter / perawat / pasien."""

    __tablename__ = "users"

    id_user = db.Column(db.Integer, primary_key=True)
    username = db.Column(db.String(50), unique=True, nullable=False)
    password_hash = db.Column(db.String(255), nullable=False)
    role = db.Column(db.String(10), nullable=False)
    id_dokter = db.Column(
        db.Integer,
        db.ForeignKey("dokter_gigi.id_dokter", onupdate="CASCADE", ondelete="SET NULL"),
        nullable=True,
        unique=True,
    )
    id_perawat = db.Column(
        db.Integer,
        db.ForeignKey("perawat.id_perawat", onupdate="CASCADE", ondelete="SET NULL"),
        nullable=True,
        unique=True,
    )
    id_pasien = db.Column(
        db.Integer,
        db.ForeignKey("pasien.id_pasien", onupdate="CASCADE", ondelete="SET NULL"),
        nullable=True,
        unique=True,
    )
    status_aktif = db.Column(db.String(10), nullable=False, default="aktif")
    last_login = db.Column(db.DateTime, nullable=True)

    dokter = db.relationship("DokterGigi")
    perawat = db.relationship("Perawat")
    pasien = db.relationship("Pasien")


class Konsultasi(TimestampMixin, db.Model):
    """Permintaan jadwal pasien yang dapat ditinjau dokter atau admin."""

    __tablename__ = "konsultasi"

    id_konsultasi = db.Column(db.Integer, primary_key=True)
    id_user = db.Column(
        db.Integer,
        db.ForeignKey("users.id_user", onupdate="CASCADE", ondelete="RESTRICT"),
        nullable=False,
    )
    id_dokter = db.Column(
        db.Integer,
        db.ForeignKey("dokter_gigi.id_dokter", onupdate="CASCADE", ondelete="SET NULL"),
        nullable=True,
    )
    id_layanan = db.Column(
        db.Integer,
        db.ForeignKey("layanan_medis.id_layanan", onupdate="CASCADE", ondelete="SET NULL"),
        nullable=True,
    )
    tanggal_diminta = db.Column(db.Date, nullable=True)
    jam_diminta = db.Column(db.Time, nullable=True)
    topik = db.Column(db.String(150), nullable=False)
    keluhan = db.Column(db.Text, nullable=False)
    status = db.Column(db.String(15), nullable=False, default="menunggu")
    balasan = db.Column(db.Text, nullable=True)
    dibalas_oleh = db.Column(
        db.Integer,
        db.ForeignKey("users.id_user", onupdate="CASCADE", ondelete="SET NULL"),
        nullable=True,
    )
    dibalas_pada = db.Column(db.DateTime, nullable=True)

    # Konsultasi punya 2 FK ke users, jadi foreign_keys harus ditulis jelas
    user = db.relationship("User", foreign_keys=[id_user])
    pembalas = db.relationship("User", foreign_keys=[dibalas_oleh])
    dokter = db.relationship("DokterGigi")
    layanan = db.relationship("LayananMedis")