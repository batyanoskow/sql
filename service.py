from app.movies.dao import MovieDAO

class MovieService:
    @staticmethod
    def get_movies():
        movies = MovieDAO.get_all_movies()
        return [movie.to_dict() for movie in movies]

    @staticmethod
    def get_movie(movie_id):
        movie = MovieDAO.get_movie_by_id(movie_id)
        return movie.to_dict() if movie else None

    @staticmethod
    def create_movie(data):
        return MovieDAO.add_movie(data).to_dict()

    @staticmethod
    def update_movie(movie_id, data):
        movie = MovieDAO.update_movie(movie_id, data)
        return movie.to_dict() if movie else None

    @staticmethod
    def delete_movie(movie_id):
        return MovieDAO.delete_movie(movie_id)
    
    def delete_movie_by_letter(letter):
        movies = MovieDAO.get_all_movies()
        for movie in movies:
            if movie.title.startswith(letter):
                MovieDAO.delete_movie(movie.movie_id)
        return MovieDAO.delete_movie(movie.movie_id)
    @staticmethod
    def get_countries_with_movies():
        countries = MovieDAO.get_all_countries()
        return [c.to_dict_with_movies() for c in countries]

    @staticmethod
    def get_movies_by_country(country_id):
        country = MovieDAO.get_country_by_id(country_id)
        return country.to_dict_with_movies() if country else None

    @staticmethod
    def get_genres_by_movie(movie_id):
        movie = MovieDAO.get_movie_by_id(movie_id)
        if not movie:
            return None
        return {
            "movie_id": movie.movie_id,
            "title": movie.title,
            "genres": [g.to_dict() for g in movie.genres]
        }

    @staticmethod
    def get_movies_by_genre(genre_id):
        genre = MovieDAO.get_genre_by_id(genre_id)
        if not genre:
            return None
        return {
            "genre_id": genre.genre_id,
            "genre_name": genre.name,
            "movies": [m.to_dict() for m in genre.movies]
        }

    @staticmethod
    def add_genre_sp(name):
        MovieDAO.call_insert_genre(name)

    @staticmethod
    def link_movie_genre_sp(movie_title, genre_name):
        MovieDAO.call_link_movie_genre(movie_title, genre_name)

    @staticmethod
    def insert_noname_countries_sp(start_num):
        MovieDAO.call_insert_noname_countries(start_num)

    @staticmethod
    def get_movie_year_stat_sp(stat_type):
        row = MovieDAO.call_get_movie_year_stat(stat_type)
        if not row:
            return None
        return {
            "stat_type": row[0],
            "result_value": float(row[1]) if row[1] is not None else None
        }

    @staticmethod
    def split_movies_cursor_sp():
        row = MovieDAO.call_split_movies_cursor()
        if not row:
            return None
        return {
            "table_1": row[0],
            "table_2": row[1]
        }
    @staticmethod
    def add_genre_sp(name):
        MovieDAO.call_insert_genre(name)

    @staticmethod
    def link_movie_genre_sp(movie_title, genre_name):
        MovieDAO.call_link_movie_genre(movie_title, genre_name)

    @staticmethod
    def insert_noname_countries_sp(start_num):
        MovieDAO.call_insert_noname_countries(start_num)

    @staticmethod
    def get_movie_year_stat_sp(stat_type):
        row = MovieDAO.call_get_movie_year_stat(stat_type)
        if not row:
            return None
        return {"stat_type": row[0], "result_value": float(row[1]) if row[1] is not None else None}

    @staticmethod
    def split_movies_cursor_sp():
        row = MovieDAO.call_split_movies_cursor()
        if not row:
            return None
        return {"table_1": row[0], "table_2": row[1]}