import os
import sys

BASE_DIR = os.path.dirname(os.path.abspath(__file__))
if BASE_DIR not in sys.path:
    sys.path.insert(0, BASE_DIR)

from app.my_project import create_app
from app.my_project.auth.utils.db import load_config

app = create_app()

if __name__ == "__main__":
    cfg = load_config()["server"]
    app.run(host=cfg["host"], port=cfg["port"], debug=cfg["debug"])