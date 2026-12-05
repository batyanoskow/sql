from flask import Flask
from app.my_project.auth.utils.db import db, load_config
from app.my_project.auth.route.movie_route import movie_bp


def create_app():
    app = Flask(__name__)
    cfg = load_config()
    app.config["SQLALCHEMY_DATABASE_URI"] = cfg["database"]["uri"]
    app.config["SQLALCHEMY_TRACK_MODIFICATIONS"] = False
    app.config["JSON_AS_ASCII"] = False

    db.init_app(app)
    app.register_blueprint(movie_bp)
    return app
