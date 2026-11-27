from flask import Blueprint, jsonify, request
from app.movies.service import MovieService

movie_bp = Blueprint('movie_bp', __name__)

@movie_bp.route('/movies', methods=['GET'])
def get_movies():
    movies = MovieService.get_movies()
    return jsonify(movies), 200

@movie_bp.route('/movies/<int:movie_id>', methods=['GET'])
def get_movie(movie_id):
    movie = MovieService.get_movie(movie_id)
    if not movie:
        return jsonify({"error": "Movie not found"}), 404
    return jsonify(movie), 200

@movie_bp.route('/movies', methods=['POST'])
def add_movie():
    data = request.json
    new_movie = MovieService.create_movie(data)
    return jsonify(new_movie), 201

@movie_bp.route('/movies/<int:movie_id>', methods=['PUT'])
def update_movie(movie_id):
    data = request.json
    updated_movie = MovieService.update_movie(movie_id, data)
    if not updated_movie:
        return jsonify({"error": "Movie not found"}), 404
    return jsonify(updated_movie), 200

@movie_bp.route('/movies/<int:movie_id>', methods=['DELETE'])
def delete_movie(movie_id):
    success = MovieService.delete_movie(movie_id)
    if not success:
        return jsonify({"error": "Movie not found"}), 404
    return jsonify({"message": "Movie deleted successfully"}), 200

@movie_bp.route('/movies/delbylet/<string:letter>', methods=['DELETE'])
def delete_movie_by_letter(letter):
    success = MovieService.delete_movie_by_letter(letter)
    if not success:
        return jsonify({"error": "No movies found starting with that letter"}), 404
    return jsonify({"message": "Movie deleted successfully"}), 200


@movie_bp.route('/countries/movies', methods=['GET'])
def get_all_countries_movies():
    return jsonify(MovieService.get_countries_with_movies()), 200

@movie_bp.route('/countries/<int:country_id>/movies', methods=['GET'])
def get_country_movies(country_id):
    result = MovieService.get_movies_by_country(country_id)
    if not result:
        return jsonify({"error": "Country not found"}), 404
    return jsonify(result), 200

@movie_bp.route('/movies/<int:movie_id>/genres', methods=['GET'])
def get_movie_genres(movie_id):
    result = MovieService.get_genres_by_movie(movie_id)
    if not result:
        return jsonify({"error": "Movie not found"}), 404
    return jsonify(result), 200

@movie_bp.route('/genres/<int:genre_id>/movies', methods=['GET'])
def get_genre_movies(genre_id):
    result = MovieService.get_movies_by_genre(genre_id)
    if not result:
        return jsonify({"error": "Genre not found"}), 404
    return jsonify(result), 200

@movie_bp.route('/sp/genre', methods=['POST'])
def sp_add_genre():
    data = request.json
    try:
        MovieService.add_genre_sp(data.get('name'))
        return jsonify({"message": "Genre inserted via stored procedure"}), 201
    except Exception as e:
        return jsonify({"error": str(e)}), 400


@movie_bp.route('/sp/link-genre', methods=['POST'])
def sp_link_movie_genre():
    data = request.json
    try:
        MovieService.link_movie_genre_sp(data.get('movie_title'), data.get('genre_name'))
        return jsonify({"message": "Movie and genre linked via M:M procedure"}), 201
    except Exception as e:
        return jsonify({"error": str(e)}), 400


@movie_bp.route('/sp/noname-countries', methods=['POST'])
def sp_insert_noname():
    data = request.json or {}
    start_num = data.get('start_num', 1)
    try:
        MovieService.insert_noname_countries_sp(start_num)
        return jsonify({"message": f"10 countries inserted starting from Noname{start_num}"}), 201
    except Exception as e:
        return jsonify({"error": str(e)}), 400


@movie_bp.route('/sp/year-stat/<string:stat_type>', methods=['GET'])
def sp_year_stat(stat_type):
    try:
        result = MovieService.get_movie_year_stat_sp(stat_type)
        return jsonify(result), 200
    except Exception as e:
        return jsonify({"error": str(e)}), 400


@movie_bp.route('/sp/split-movies', methods=['POST'])
def sp_split_movies():
    try:
        result = MovieService.split_movies_cursor_sp()
        return jsonify({"message": "Tables created and populated via cursor", "tables": result}), 201
    except Exception as e:
        return jsonify({"error": str(e)}), 400
    
@movie_bp.route('/sp/genre', methods=['POST'])
def sp_add_genre():
    data = request.json
    try:
        MovieService.add_genre_sp(data.get('name'))
        return jsonify({"message": "Genre inserted via stored procedure"}), 201
    except Exception as e:
        return jsonify({"error": str(e)}), 400


@movie_bp.route('/sp/link-genre', methods=['POST'])
def sp_link_movie_genre():
    data = request.json
    try:
        MovieService.link_movie_genre_sp(data.get('movie_title'), data.get('genre_name'))
        return jsonify({"message": "Movie and genre linked via M:M procedure"}), 201
    except Exception as e:
        return jsonify({"error": str(e)}), 400


@movie_bp.route('/sp/noname-countries', methods=['POST'])
def sp_insert_noname():
    data = request.json or {}
    start_num = data.get('start_num', 1)
    try:
        MovieService.insert_noname_countries_sp(start_num)
        return jsonify({"message": f"10 countries inserted starting from Noname{start_num}"}), 201
    except Exception as e:
        return jsonify({"error": str(e)}), 400


@movie_bp.route('/sp/year-stat/<string:stat_type>', methods=['GET'])
def sp_year_stat(stat_type):
    try:
        result = MovieService.get_movie_year_stat_sp(stat_type)
        return jsonify(result), 200
    except Exception as e:
        return jsonify({"error": str(e)}), 400


@movie_bp.route('/sp/split-movies', methods=['POST'])
def sp_split_movies():
    try:
        result = MovieService.split_movies_cursor_sp()
        return jsonify({"message": "Tables created and populated via cursor", "tables": result}), 201
    except Exception as e:
        return jsonify({"error": str(e)}), 400    