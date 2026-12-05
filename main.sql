CREATE DATABASE imdb_lab76 CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE imdb_lab76;

CREATE TABLE countries (
    country_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    country_name VARCHAR(100) NOT NULL UNIQUE,
    country_code CHAR(2) NOT NULL UNIQUE
) ENGINE = INNODB;

CREATE TABLE genres (
    genre_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    genre_name VARCHAR(60) NOT NULL UNIQUE
) ENGINE = INNODB;

CREATE TABLE movies (
    movie_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    title VARCHAR(255) NOT NULL,
    release_year SMALLINT NOT NULL,
    duration_min SMALLINT UNSIGNED NULL,
    description TEXT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_movies_release_year (release_year),
    INDEX idx_movies_title (title)
) ENGINE = INNODB;

CREATE TABLE movie_genres (
    movie_id BIGINT NOT NULL,
    genre_id BIGINT NOT NULL,
    PRIMARY KEY (movie_id, genre_id),
    CONSTRAINT fk_mg_movie FOREIGN KEY (movie_id) REFERENCES movies(movie_id) ON DELETE CASCADE,
    CONSTRAINT fk_mg_genre FOREIGN KEY (genre_id) REFERENCES genres(genre_id) ON DELETE CASCADE
) ENGINE = INNODB;

CREATE TABLE actors (
    actor_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(150) NOT NULL,
    birth_date DATE NULL,
    country_id BIGINT NULL,
    INDEX idx_actors_full_name (full_name),
    CONSTRAINT fk_actors_country FOREIGN KEY (country_id) REFERENCES countries(country_id) ON DELETE SET NULL
) ENGINE = INNODB;

CREATE TABLE movie_cast (
    movie_id BIGINT NOT NULL,
    actor_id BIGINT NOT NULL,
    role_name VARCHAR(150) NOT NULL,
    is_lead BOOLEAN NOT NULL DEFAULT FALSE,
    PRIMARY KEY (movie_id, actor_id, role_name),
    CONSTRAINT fk_mc_movie FOREIGN KEY (movie_id) REFERENCES movies(movie_id) ON DELETE CASCADE,
    CONSTRAINT fk_mc_actor FOREIGN KEY (actor_id) REFERENCES actors(actor_id) ON DELETE CASCADE
) ENGINE = INNODB;

CREATE TABLE users (
    user_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(80) NOT NULL UNIQUE,
    email VARCHAR(150) NOT NULL UNIQUE,
    registered_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE = INNODB;

CREATE TABLE reviews (
    review_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    movie_id BIGINT NOT NULL,
    user_id BIGINT NOT NULL,
    rating DECIMAL(3,1) NOT NULL CHECK (rating >= 0 AND rating <= 10),
    comment_text TEXT NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY uq_review_movie_user (movie_id, user_id),
    INDEX idx_reviews_movie_rating (movie_id, rating),
    CONSTRAINT fk_rev_movie FOREIGN KEY (movie_id) REFERENCES movies(movie_id) ON DELETE CASCADE,
    CONSTRAINT fk_rev_user FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
) ENGINE = INNODB;

CREATE TABLE movie_facts (
    fact_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    movie_id BIGINT NOT NULL,
    fact_text TEXT NOT NULL,
    is_spoiler BOOLEAN NOT NULL DEFAULT FALSE,
    CONSTRAINT fk_mf_movie FOREIGN KEY (movie_id) REFERENCES movies(movie_id) ON DELETE CASCADE
) ENGINE = INNODB;

CREATE TABLE box_office (
    box_office_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    movie_id BIGINT NOT NULL,
    country_id BIGINT NOT NULL,
    gross_amount DECIMAL(14,2) NOT NULL CHECK (gross_amount >= 0),
    currency CHAR(3) NOT NULL DEFAULT 'USD',
    UNIQUE KEY uq_bo_movie_country (movie_id, country_id),
    CONSTRAINT fk_bo_movie FOREIGN KEY (movie_id) REFERENCES movies(movie_id) ON DELETE CASCADE,
    CONSTRAINT fk_bo_country FOREIGN KEY (country_id) REFERENCES countries(country_id) ON DELETE RESTRICT
) ENGINE = INNODB;

INSERT INTO countries (country_name, country_code) VALUES
('United States', 'US'),
('United Kingdom', 'GB'),
('France', 'FR'),
('Germany', 'DE'),
('Ukraine', 'UA');

INSERT INTO genres (genre_name) VALUES
('Sci-Fi'),
('Drama'),
('Thriller'),
('Action'),
('Crime');

INSERT INTO movies (title, release_year, duration_min, description) VALUES
('Dune: Part Two', 2024, 166, 'Пол Атрід об''єднується з Чані та фрименами на Арракісі.'),
('Oppenheimer', 2023, 180, 'Історія створення атомного проєкту та життя Роберта Оппенгеймера.'),
('Inception', 2010, 148, 'Проникнення у сни для викрадення та впровадження ідей.'),
('Parasite', 2019, 132, 'Соціальна драма про зіткнення двох сімей у Сеулі.'),
('The Dark Knight', 2008, 152, 'Протистояння Бетмена і Джокера у Готемі.');

INSERT INTO movie_genres (movie_id, genre_id) VALUES
(1, 1),
(1, 4),
(2, 2),
(3, 1),
(4, 2),
(5, 4),
(5, 5);

INSERT INTO actors (full_name, birth_date, country_id) VALUES
('Timothee Chalamet', '1995-12-27', 1),
('Zendaya', '1996-09-01', 1),
('Cillian Murphy', '1976-05-25', 2),
('Leonardo DiCaprio', '1974-11-11', 1),
('Christian Bale', '1974-01-30', 2);

INSERT INTO movie_cast (movie_id, actor_id, role_name, is_lead) VALUES
(1, 1, 'Paul Atreides', TRUE),
(1, 2, 'Chani', TRUE),
(2, 3, 'J. Robert Oppenheimer', TRUE),
(3, 4, 'Dom Cobb', TRUE),
(5, 5, 'Bruce Wayne', TRUE);

INSERT INTO users (username, email) VALUES
('cinephile_lviv', 'lviv.cine@example.com'),
('movie_geek99', 'geek99@example.com'),
('film_critic_ua', 'critic.ua@example.com'),
('nolan_fan', 'nolan@example.com'),
('cinema_lover', 'lover@example.com');

INSERT INTO reviews (movie_id, user_id, rating, comment_text) VALUES
(1, 1, 9.0, 'Потужний візуал і звук.'),
(1, 2, 8.5, 'Масштабне продовження.'),
(2, 1, 9.2, 'Сильна драма та акторська робота.'),
(3, 4, 9.5, 'Багаторівневий сюжет.'),
(4, 2, 8.6, 'Точна сатира.'),
(5, 4, 9.4, 'Культовий трилер.');

INSERT INTO movie_facts (movie_id, fact_text, is_spoiler) VALUES
(1, 'Частину сцен знімали у пустелі Ваді-Рам.', FALSE),
(2, 'Сцени детонації знімали без CGI.', FALSE),
(3, 'Фінальний кадр з дзиґою залишає розв''язку відкритою.', TRUE),
(4, 'Будинок родини Паків збудували спеціально для фільму.', FALSE),
(5, 'Більшість трюків з транспортом виконано наживо.', FALSE);

INSERT INTO box_office (movie_id, country_id, gross_amount, currency) VALUES
(1, 1, 282144358.00, 'USD'),
(1, 2, 38500000.00, 'USD'),
(2, 1, 329862540.00, 'USD'),
(3, 1, 292576195.00, 'USD'),
(4, 1, 53369749.00, 'USD'),
(5, 1, 534987076.00, 'USD');