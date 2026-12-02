import os
from urllib.parse import quote_plus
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
    app.config["SECRET_KEY"] = os.getenv("SECRET_KEY", "dev-secret-uas-klinik-gigi")

    database_uri, db_info = _build_mysql_uri()
    app.config["SQLALCHEMY_DATABASE_URI"] = database_uri
    app.config["SQLALCHEMY_TRACK_MODIFICATIONS"] = False
    app.config["SQLALCHEMY_ENGINE_OPTIONS"] = {"pool_pre_ping": True}
    app.config["DB_INFO"] = db_info

    db.init_app(app)

    from app import models  # noqa: F401
    from app.routes import bp

    app.register_blueprint(bp)

    return app
