import yaml
from flask_sqlalchemy import SQLAlchemy

db = SQLAlchemy()


def load_config():
    with open("app/config/app.yml", "r", encoding="utf-8") as f:
        return yaml.safe_load(f)
