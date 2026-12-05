from app.my_project.auth.dao.movie_dao import MovieDAO
from app.my_project.auth.domain.models import Movie, MovieDTO, CountryDTO, GenreDTO


class MovieService:
    @staticmethod
    def _to_movie_dto(movie, genres=None):
        genre_dtos = [GenreDTO(g.genre_id, g.name) for g in genres] if genres else None
        return MovieDTO(
            movie_id=movie.movie_id,
            title=movie.title,
            description=movie.description,
            release_year=movie.release_year,
            country_id=movie.country_id,
            genres=genre_dtos,
        )

    @staticmethod
    def get_all_movies():
        return [MovieService._to_movie_dto(m) for m in MovieDAO.get_all()]

    @staticmethod
    def get_movie_by_id(movie_id):
        movie = MovieDAO.get_by_id(movie_id)
        if not movie:
            return None
        return MovieService._to_movie_dto(movie)

    @staticmethod
    def create_movie(data):
        movie = Movie(
            title=data.get("title"),
            description=data.get("description"),
            release_year=data.get("release_year"),
            country_id=data.get("country_id"),
        )
        created = MovieDAO.create(movie)
        return MovieService._to_movie_dto(created)

    @staticmethod
    def update_movie(movie_id, data):
        movie = MovieDAO.get_by_id(movie_id)
        if not movie:
            return None
        movie.title = data.get("title", movie.title)
        movie.description = data.get("description", movie.description)
        movie.release_year = data.get("release_year", movie.release_year)
        movie.country_id = data.get("country_id", movie.country_id)
        updated = MovieDAO.update(movie)
        return MovieService._to_movie_dto(updated)

    @staticmethod
    def delete_movie(movie_id):
        movie = MovieDAO.get_by_id(movie_id)
        if not movie:
            return False
        MovieDAO.delete(movie)
        return True

    @staticmethod
    def get_countries_m1():
        countries = MovieDAO.get_countries_with_movies()
        result = []
        for c in countries:
            movie_dtos = [MovieService._to_movie_dto(m) for m in c.movies]
            result.append(CountryDTO(c.country_id, c.name, movie_dtos))
        return result

    @staticmethod
    def get_movie_genres_mm(movie_id):
        movie = MovieDAO.get_by_id(movie_id)
        if not movie:
            return None
        rows = MovieDAO.get_movie_genres(movie_id)
        genres = [GenreDTO(r[0], r[1]) for r in rows]
        return MovieService._to_movie_dto(movie, genres=genres)
