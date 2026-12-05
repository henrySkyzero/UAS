from datetime import datetime
from functools import wraps
from urllib.parse import urlsplit

import bcrypt
from flask import (Blueprint, abort, flash, redirect, render_template,
                   request, session, url_for)
from sqlalchemy.exc import IntegrityError

from app import db
from app.models import DokterGigi, Pasien, Perawat, User

auth_bp = Blueprint("auth", __name__)


def login_required(view):
    @wraps(view)
    def wrapped(*args, **kwargs):
        if "id_user" not in session:
            return redirect(url_for("auth.login", next=request.full_path.removesuffix("?")))
        return view(*args, **kwargs)
    return wrapped


def role_required(*roles):
    def decorator(view):
        @wraps(view)
        def wrapped(*args, **kwargs):
            if "id_user" not in session:
                return redirect(url_for("auth.login", next=request.full_path.removesuffix("?")))
            if session.get("role") not in roles:
                abort(403)
            return view(*args, **kwargs)
        return wrapped
    return decorator


def _safe_next_url(target):
    if not target:
        return None
    parsed = urlsplit(target)
    if parsed.scheme or parsed.netloc or not parsed.path.startswith("/"):
        return None
    if parsed.path.startswith("//"):
        return None
    return target


@auth_bp.route("/login", methods=["GET", "POST"])
def login():
    if request.method == "POST":
        username = request.form.get("username", "").strip()
        password = request.form.get("password", "")
        user = User.query.filter_by(
            username=username,
            status_aktif="aktif",
        ).first() if username and password else None

        valid_password = False
        if user:
            try:
                valid_password = bcrypt.checkpw(
                    password.encode(), user.password_hash.encode()
                )
            except ValueError:
                valid_password = False

        if valid_password:
            if user.role not in {"admin", "dokter", "perawat", "pasien"}:
                flash("Role akun tidak dikenal. Hubungi admin klinik.", "danger")
                return render_template("login.html")
            if user.role == "dokter" and not user.id_dokter:
                flash("Akun dokter belum terhubung ke data dokter. Hubungi admin klinik.", "danger")
                return render_template("login.html")
            if user.role == "perawat" and not user.id_perawat:
                flash("Akun perawat belum terhubung ke data perawat. Hubungi admin klinik.", "danger")
                return render_template("login.html")

            user.last_login = datetime.now()
            db.session.commit()
            session.clear()
            session["id_user"] = user.id_user
            session["username"] = user.username
            session["role"] = user.role
            if user.role == "pasien":
                return redirect(url_for("main.permintaan_jadwal"))
            if user.role == "dokter":
                return redirect(url_for("main.review_permintaan"))
            if user.role == "perawat":
                return redirect(url_for("main.list_rekam_medis"))
            if user.role == "admin":
                return redirect(_safe_next_url(request.args.get("next")) or url_for("main.dashboard"))

        flash("Username atau password salah", "danger")

    return render_template("login.html")


@auth_bp.route("/daftar", methods=["GET", "POST"])
def daftar():
    if request.method == "POST":
        username = request.form.get("username", "").strip()
        password = request.form.get("password", "")
        confirmation = request.form.get("password_confirmation", "")

        if not username:
            flash("Username wajib diisi.", "danger")
        elif len(password) < 8:
            flash("Password minimal 6 karakter.", "danger")
        elif password != confirmation:
            flash("Konfirmasi password tidak sama.", "danger")
        else:
            password_hash = bcrypt.hashpw(password.encode(), bcrypt.gensalt()).decode()
            db.session.add(User(username=username, password_hash=password_hash, role="pasien"))
            try:
                db.session.commit()
                flash("Akun berhasil dibuat. Silakan login untuk meminta jadwal.", "success")
                return redirect(url_for("auth.login"))
            except IntegrityError:
                db.session.rollback()
                flash("Username sudah dipakai. Silakan pilih username lain.", "danger")

    return render_template("daftar.html")


@auth_bp.route("/logout", methods=["GET", "POST"])
def logout():
    session.clear()
    return redirect(url_for("auth.login"))


@auth_bp.route("/dashboard")
@login_required
def dashboard():
    return redirect(url_for("main.dashboard"))


@auth_bp.route("/tambah-user", methods=["GET", "POST"])
@role_required("admin")
def tambah_user():
    if request.method == "POST":
        username = request.form.get("username", "").strip()
        password = request.form.get("password", "")
        role = request.form.get("role", "")
        id_ref = request.form.get("id_ref", "").strip()
        ref = int(id_ref) if id_ref.isdigit() else None

        if not username or len(password) < 6:
            flash("Username wajib diisi dan password minimal 6 karakter.", "danger")
        elif role not in {"admin", "dokter", "perawat", "pasien"}:
            flash("Role user tidak valid.", "danger")
        elif role == "dokter" and (ref is None or db.session.get(DokterGigi, ref) is None):
            flash("Pilih ID dokter yang terdaftar untuk akun dokter.", "danger")
        elif role == "perawat" and (ref is None or db.session.get(Perawat, ref) is None):
            flash("Pilih ID perawat yang terdaftar untuk akun perawat.", "danger")
        elif role == "pasien" and ref is not None and db.session.get(Pasien, ref) is None:
            flash("ID pasien tidak ditemukan.", "danger")
        else:
            password_hash = bcrypt.hashpw(password.encode(), bcrypt.gensalt()).decode()
            user = User(
                username=username,
                password_hash=password_hash,
                role=role,
                id_dokter=ref if role == "dokter" else None,
                id_perawat=ref if role == "perawat" else None,
                id_pasien=ref if role == "pasien" else None,
            )
            db.session.add(user)
            try:
                db.session.commit()
                flash("User berhasil ditambahkan", "success")
            except IntegrityError:
                db.session.rollback()
                flash("Gagal: username sudah dipakai atau ID tidak valid", "danger")

    return render_template("tambah_user.html")