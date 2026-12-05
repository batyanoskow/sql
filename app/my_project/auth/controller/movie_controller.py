from flask import jsonify, request
from app.my_project.auth.service.movie_service import MovieService


def get_movies():
    dtos = MovieService.get_all_movies()
    return jsonify([dto.to_dict() for dto in dtos]), 200


def get_movie(movie_id):
    dto = MovieService.get_movie_by_id(movie_id)
    if not dto:
        return jsonify({"error": "Movie not found"}), 404
    return jsonify(dto.to_dict()), 200


def create_movie():
    data = request.json or {}
    dto = MovieService.create_movie(data)
    return jsonify(dto.to_dict()), 201


def update_movie(movie_id):
    data = request.json or {}
    dto = MovieService.update_movie(movie_id, data)
    if not dto:
        return jsonify({"error": "Movie not found"}), 404
    return jsonify(dto.to_dict()), 200


def delete_movie(movie_id):
    if not MovieService.delete_movie(movie_id):
        return jsonify({"error": "Movie not found"}), 404
    return jsonify({"message": "Movie deleted"}), 200


def get_countries_movies_m1():
    dtos = MovieService.get_countries_m1()
    return jsonify([dto.to_dict() for dto in dtos]), 200


def get_movie_genres_mm(movie_id):
    dto = MovieService.get_movie_genres_mm(movie_id)
    if not dto:
        return jsonify({"error": "Movie not found"}), 404
    return jsonify(dto.to_dict()), 200
