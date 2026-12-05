from app.my_project.auth.utils.db import db

movie_genres = db.Table(
    "movie_genres",
    db.Column("movie_id", db.Integer, db.ForeignKey("movies.movie_id"), primary_key=True),
    db.Column("genre_id", db.Integer, db.ForeignKey("genres.genre_id"), primary_key=True),
)


class CountryDTO:
    def __init__(self, country_id, name, movies=None):
        self.country_id = country_id
        self.name = name
        self.movies = movies or []

    def to_dict(self):
        return {
            "country_id": self.country_id,
            "name": self.name,
            "movies": [m.to_dict() if hasattr(m, "to_dict") else m for m in self.movies],
        }


class GenreDTO:
    def __init__(self, genre_id, name):
        self.genre_id = genre_id
        self.name = name

    def to_dict(self):
        return {
            "genre_id": self.genre_id,
            "name": self.name,
        }


class MovieDTO:
    def __init__(self, movie_id, title, description, release_year, country_id, genres=None):
        self.movie_id = movie_id
        self.title = title
        self.description = description
        self.release_year = release_year
        self.country_id = country_id
        self.genres = genres or []

    def to_dict(self):
        data = {
            "movie_id": self.movie_id,
            "title": self.title,
            "description": self.description,
            "release_year": self.release_year,
            "country_id": self.country_id,
        }
        if self.genres:
            data["genres"] = [g.to_dict() if hasattr(g, "to_dict") else g for g in self.genres]
        return data


class Country(db.Model):
    __tablename__ = "countries"
    country_id = db.Column(db.Integer, primary_key=True, autoincrement=True)
    name = db.Column(db.String(50), nullable=False, unique=True)
    movies = db.relationship("Movie", backref="country", lazy=True)


class Genre(db.Model):
    __tablename__ = "genres"
    genre_id = db.Column(db.Integer, primary_key=True, autoincrement=True)
    name = db.Column(db.String(50), nullable=False, unique=True)


class Movie(db.Model):
    __tablename__ = "movies"
    movie_id = db.Column(db.Integer, primary_key=True, autoincrement=True)
    title = db.Column(db.String(100), nullable=False)
    description = db.Column(db.Text)
    release_year = db.Column(db.Integer, nullable=False)
    country_id = db.Column(db.Integer, db.ForeignKey("countries.country_id"))
    genres = db.relationship("Genre", secondary=movie_genres, lazy="subquery")
