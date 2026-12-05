from app.my_project.auth.utils.db import db
from app.my_project.auth.domain.models import Movie, Country


class MovieDAO:
    @staticmethod
    def get_all():
        return Movie.query.all()

    @staticmethod
    def get_by_id(movie_id):
        return Movie.query.get(movie_id)

    @staticmethod
    def create(movie):
        db.session.add(movie)
        db.session.commit()
        return movie

    @staticmethod
    def update(movie):
        db.session.commit()
        return movie

    @staticmethod
    def delete(movie):
        db.session.delete(movie)
        db.session.commit()

    @staticmethod
    def get_countries_with_movies():
        return Country.query.all()

    @staticmethod
    def get_movie_genres(movie_id):
        sql = db.text("""
            SELECT g.genre_id, g.name
            FROM genres g
            JOIN movie_genres mg ON g.genre_id = mg.genre_id
            WHERE mg.movie_id = :movie_id
        """)
        return db.session.execute(sql, {"movie_id": movie_id}).fetchall()
