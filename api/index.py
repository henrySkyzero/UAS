import os
import sys

# Pastikan root proyek selalu ada di sys.path saat dijalankan di Vercel atau langsung
ROOT_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
if ROOT_DIR not in sys.path:
    sys.path.insert(0, ROOT_DIR)

from app import create_app

app = create_app()

if __name__ == "__main__":
    app.run(debug=True)
