CREATE DATABASE IF NOT EXISTS imdb CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE imdb;

DROP TABLE IF EXISTS movie_cast;
DROP TABLE IF EXISTS movie_genres;
DROP TABLE IF EXISTS movies;
DROP TABLE IF EXISTS persons;
DROP TABLE IF EXISTS countries;
DROP TABLE IF EXISTS genres;

CREATE TABLE genres (
    genre_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(50) NOT NULL UNIQUE
) ENGINE = INNODB;

CREATE TABLE countries (
    country_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(50) NOT NULL UNIQUE
) ENGINE = INNODB;

CREATE TABLE persons (
    person_id INT AUTO_INCREMENT PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL
) ENGINE = INNODB;

CREATE TABLE movies (
    movie_id INT AUTO_INCREMENT PRIMARY KEY,
    title VARCHAR(100) NOT NULL,
    description TEXT,
    release_year INT NOT NULL,
    country_id INT,
    FOREIGN KEY (country_id) REFERENCES countries(country_id)
) ENGINE = INNODB;

CREATE TABLE movie_genres (
    movie_id INT NOT NULL,
    genre_id INT NOT NULL,
    PRIMARY KEY (movie_id, genre_id),
    FOREIGN KEY (movie_id) REFERENCES movies(movie_id) ON DELETE CASCADE,
    FOREIGN KEY (genre_id) REFERENCES genres(genre_id) ON DELETE CASCADE
) ENGINE = INNODB;

CREATE TABLE movie_cast (
    movie_id INT NOT NULL,
    person_id INT NOT NULL,
    character_name VARCHAR(100),
    PRIMARY KEY (movie_id, person_id),
    FOREIGN KEY (movie_id) REFERENCES movies(movie_id) ON DELETE CASCADE,
    FOREIGN KEY (person_id) REFERENCES persons(person_id) ON DELETE CASCADE
) ENGINE = INNODB;

INSERT INTO genres (genre_id, name) VALUES
(1, 'Sci-Fi'), (2, 'Drama'), (3, 'Comedy'), (4, 'Action'), (5, 'Horror'),
(6, 'Thriller'), (7, 'Romance'), (8, 'Animation'), (9, 'Fantasy'), (10, 'Crime');

INSERT INTO countries (country_id, name) VALUES
(1, 'USA'), (2, 'UK'), (3, 'Ukraine'), (4, 'France'), (5, 'Japan'),
(6, 'Germany'), (7, 'Canada'), (8, 'Italy'), (9, 'Spain'), (10, 'South Korea');

INSERT INTO persons (person_id, first_name, last_name) VALUES
(1, 'Christopher', 'Nolan'), (2, 'Leonardo', 'DiCaprio'), (3, 'Cillian', 'Murphy'),
(4, 'Brad', 'Pitt'), (5, 'Keanu', 'Reeves'), (6, 'Ryan', 'Reynolds'),
(7, 'Margot', 'Robbie'), (8, 'Matthew', 'McConaughey'), (9, 'Anne', 'Hathaway'),
(10, 'Edward', 'Norton');

INSERT INTO movies (movie_id, title, description, release_year, country_id) VALUES
(1, 'Inception', 'A thief steals secrets through shared dream technology.', 2010, 1),
(2, 'Oppenheimer', 'Biographical drama about physicist J. Robert Oppenheimer.', 2023, 1),
(3, 'Matrix', 'A computer hacker learns about the true nature of reality.', 1999, 1),
(4, 'Fight Club', 'An unfulfilled office worker forms an underground club.', 1999, 1),
(5, 'Interstellar', 'A team of explorers travel through a wormhole.', 2014, 1),
(6, 'Free Guy', 'A bank teller discovers he is a background character in a video game.', 2021, 1),
(7, 'Barbie', 'Barbie leaves Barbieland and explores the real world.', 2023, 1),
(8, 'Don''t Look Up', 'Two astronomers try to warn humanity about an approaching comet.', 2021, 1),
(9, 'La La Land', 'A pianist and an actress chase their dreams in Los Angeles.', 2016, 1),
(10, 'The Dark Knight', 'Batman faces the Joker in Gotham City.', 2008, 1);

INSERT INTO movie_genres (movie_id, genre_id) VALUES
(1, 1), (1, 6), (2, 2), (3, 1), (3, 4), (4, 2), (5, 1), (5, 2),
(6, 3), (7, 3), (8, 3), (9, 7), (10, 4), (10, 10);

INSERT INTO movie_cast (movie_id, person_id, character_name) VALUES
(1, 2, 'Cobb'), (1, 3, 'Fischer'), (2, 3, 'Oppenheimer'),
(3, 5, 'Neo'), (4, 4, 'Tyler Durden'), (4, 10, 'Narrator'),
(5, 8, 'Cooper'), (5, 9, 'Brand'), (6, 6, 'Guy'), (7, 7, 'Barbie');
