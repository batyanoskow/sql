from app.config.bd import db
from app.models import Movie, Country, Genre

class MovieDAO:
    @staticmethod
    def get_all_movies():
        return Movie.query.all()

    @staticmethod
    def get_movie_by_id(movie_id):
        return Movie.query.get(movie_id)

    @staticmethod
    def add_movie(data):
        new_movie = Movie(
            title=data.get('title'),
            description=data.get('description'),
            release_year=data.get('release_year'),
            country_id=data.get('country_id')
        )
        
        genre_ids = data.get('genre_ids', [])
        if genre_ids:
            genres = Genre.query.filter(Genre.genre_id.in_(genre_ids)).all()
            new_movie.genres = genres

        db.session.add(new_movie)
        db.session.commit()
        return new_movie

    @staticmethod
    def update_movie(movie_id, data):
        movie = Movie.query.get(movie_id)
        if not movie:
            return None

        movie.title = data.get('title', movie.title)
        movie.description = data.get('description', movie.description)
        movie.release_year = data.get('release_year', movie.release_year)
        movie.country_id = data.get('country_id', movie.country_id)

        genre_ids = data.get('genre_ids')
        if genre_ids is not None:
            movie.genres = Genre.query.filter(Genre.genre_id.in_(genre_ids)).all()

        db.session.commit()
        return movie

    @staticmethod
    def delete_movie(movie_id):
        movie = Movie.query.get(movie_id)
        if not movie:
            return False

        db.session.execute(
            db.text("DELETE FROM movie_genres WHERE movie_id = :movie_id"), 
            {"movie_id": movie_id}
        )

        db.session.delete(movie)
        db.session.commit()
        return True

    @staticmethod
    def get_all_countries():
        return Country.query.all()

    @staticmethod
    def get_country_by_id(country_id):
        return Country.query.get(country_id)

    @staticmethod
    def get_genre_by_id(genre_id):
        return Genre.query.get(genre_id)
    
    @staticmethod
    def call_insert_genre(name):
        db.session.execute(db.text("CALL sp_insert_genre(:name)"), {"name": name})
        db.session.commit()

    @staticmethod
    def call_link_movie_genre(movie_title, genre_name):
        db.session.execute(
            db.text("CALL sp_link_movie_genre(:title, :genre)"),
            {"title": movie_title, "genre": genre_name}
        )
        db.session.commit()

    @staticmethod
    def call_insert_noname_countries(start_num):
        db.session.execute(
            db.text("CALL sp_insert_noname_countries(:start_num)"),
            {"start_num": start_num}
        )
        db.session.commit()

    @staticmethod
    def call_get_movie_year_stat(stat_type):
        row = db.session.execute(
            db.text("CALL sp_get_movie_year_stat(:stat_type)"),
            {"stat_type": stat_type}
        ).fetchone()
        return row

    @staticmethod
    def call_split_movies_cursor():
        row = db.session.execute(db.text("CALL sp_split_movies_cursor()")).fetchone()
        db.session.commit()
        return row
    
    @staticmethod
    def call_insert_genre(name):
        db.session.execute(db.text("CALL sp_insert_genre(:name)"), {"name": name})
        db.session.commit()

    @staticmethod
    def call_link_movie_genre(movie_title, genre_name):
        db.session.execute(
            db.text("CALL sp_link_movie_genre(:title, :genre)"),
            {"title": movie_title, "genre": genre_name}
        )
        db.session.commit()

    @staticmethod
    def call_insert_noname_countries(start_num):
        db.session.execute(
            db.text("CALL sp_insert_noname_countries(:start_num)"),
            {"start_num": start_num}
        )
        db.session.commit()

    @staticmethod
    def call_get_movie_year_stat(stat_type):
        return db.session.execute(
            db.text("CALL sp_get_movie_year_stat(:stat_type)"),
            {"stat_type": stat_type}
        ).fetchone()

    @staticmethod
    def call_split_movies_cursor():
        row = db.session.execute(db.text("CALL sp_split_movies_cursor()")).fetchone()
        db.session.commit()
        return row