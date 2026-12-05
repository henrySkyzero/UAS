import os
from getpass import getpass
from urllib.parse import quote_plus
import bcrypt
from dotenv import load_dotenv
from flask import Flask
from flask_sqlalchemy import SQLAlchemy

db = SQLAlchemy()


def _build_mysql_uri() -> tuple[str, dict]:
    """Bangun SQLAlchemy URI untuk MySQL/MariaDB (phpMyAdmin) dari .env."""
    raw_url = os.getenv("DATABASE_URL", "").strip()
    if raw_url:
        if raw_url.startswith("mysql://"):
            raw_url = raw_url.replace("mysql://", "mysql+pymysql://", 1)
        return raw_url, {
            "host": "(dari DATABASE_URL)",
            "port": "-",
            "name": raw_url.rsplit("/", 1)[-1].split("?")[0],
        }

    host = os.getenv("DB_HOST", "127.0.0.1").strip()
    port = os.getenv("DB_PORT", "3306").strip()
    user = quote_plus(os.getenv("DB_USER", "root").strip())
    password = quote_plus(os.getenv("DB_PASSWORD", ""))
    db_name = os.getenv("DB_NAME", "uas").strip()

    auth = f"{user}:{password}" if password else user
    uri = f"mysql+pymysql://{auth}@{host}:{port}/{db_name}?charset=utf8mb4"
    return uri, {"host": host, "port": port, "name": db_name}


def create_app() -> Flask:
    """Create and configure the Flask application for MySQL/MariaDB phpMyAdmin."""
    load_dotenv()

    app = Flask(__name__)
    secret = os.getenv("SECRET_KEY")
    if not secret:
        if os.getenv("VERCEL"):
            raise RuntimeError("SECRET_KEY wajib diisi di Environment Variables Vercel")
        secret = "dev-secret-uas-klinik-gigi"   # hanya untuk laptop sendiri
    app.config["SECRET_KEY"] = secret
    app.config["SESSION_COOKIE_HTTPONLY"] = True
    app.config["SESSION_COOKIE_SAMESITE"] = "Lax"
    app.config["SESSION_COOKIE_SECURE"] = bool(os.getenv("VERCEL"))

    database_uri, db_info = _build_mysql_uri()
    app.config["SQLALCHEMY_DATABASE_URI"] = database_uri
    app.config["SQLALCHEMY_TRACK_MODIFICATIONS"] = False
    app.config["SQLALCHEMY_ENGINE_OPTIONS"] = {"pool_pre_ping": True}
    app.config["DB_INFO"] = db_info

    db.init_app(app)

    from app import models  # noqa: F401
    from app.routes import bp
    from app.auth import auth_bp

    app.register_blueprint(bp)
    app.register_blueprint(auth_bp)

    @app.cli.command("buat-admin")
    def buat_admin() -> None:
        """Buat akun admin pertama tanpa menyimpan password bawaan."""
        from app.models import User

        User.__table__.create(db.engine, checkfirst=True)
        if User.query.filter_by(role="admin").first():
            raise RuntimeError("Akun admin sudah ada.")

        username = input("Username admin: ").strip()
        password = getpass("Password (minimal 6 karakter): ")
        confirmation = getpass("Ulangi password: ")
        if not username or len(password) < 6:
            raise RuntimeError("Username wajib diisi dan password minimal 6 karakter.")
        if password != confirmation:
            raise RuntimeError("Password tidak sama.")

        password_hash = bcrypt.hashpw(password.encode(), bcrypt.gensalt()).decode()
        db.session.add(User(username=username, password_hash=password_hash, role="admin"))
        db.session.commit()
        print(f"Akun admin '{username}' berhasil dibuat.")

    return app
