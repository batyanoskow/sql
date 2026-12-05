from flask import Blueprint
from app.my_project.auth.controller import movie_controller

movie_bp = Blueprint("movie_bp", __name__)

movie_bp.route("/movies", methods=["GET"])(movie_controller.get_movies)
movie_bp.route("/movies/<int:movie_id>", methods=["GET"])(movie_controller.get_movie)
movie_bp.route("/movies", methods=["POST"])(movie_controller.create_movie)
movie_bp.route("/movies/<int:movie_id>", methods=["PUT"])(movie_controller.update_movie)
movie_bp.route("/movies/<int:movie_id>", methods=["DELETE"])(movie_controller.delete_movie)

movie_bp.route("/countries/movies", methods=["GET"])(movie_controller.get_countries_movies_m1)
movie_bp.route("/movies/<int:movie_id>/genres", methods=["GET"])(movie_controller.get_movie_genres_mm)
