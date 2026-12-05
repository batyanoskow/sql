USE imdb_lab76;

INSERT INTO movies (title, release_year, duration_min, description) VALUES
('Wonka', 2023, 116, 'Історія молодого Віллі Вонки та його шоколадної фабрики.'),
('Barbie', 2023, 114, 'Пригоди ляльки Барбі у реальному світі.'),
('Dune: Part One', 2021, 155, 'Початок історії дому Атрідів на Арракісі.'),
('Tenet', 2020, 150, 'Шпигунський трилер з інверсією часу.'),
('Interstellar', 2014, 169, 'Космічна подорож крізь кротовину.');

INSERT INTO movie_cast (movie_id, actor_id, role_name, is_lead) VALUES
(2, 1, 'Cameo', FALSE),
(3, 1, 'Young Recruit', FALSE),
(4, 1, 'Guest Role', FALSE),
(5, 1, 'Archive Clip', FALSE),
(6, 1, 'Willy Wonka', TRUE);

INSERT INTO box_office (movie_id, country_id, gross_amount, currency) VALUES
(6, 1, 218400000.00, 'USD'),
(7, 1, 636225983.00, 'USD');

USE imdb_lab76;

SELECT
    m.movie_id,
    m.title,
    m.release_year,
    ROUND(AVG(r.rating), 2) AS avg_rating
FROM movies m
JOIN reviews r ON m.movie_id = r.movie_id
WHERE m.release_year > 2015
GROUP BY m.movie_id, m.title, m.release_year
HAVING AVG(r.rating) > 7;

SELECT
    m.movie_id,
    m.title,
    COUNT(r.review_id) AS reviews_count,
    ROUND(AVG(r.rating), 2) AS avg_rating
FROM movies m
LEFT JOIN reviews r ON m.movie_id = r.movie_id
GROUP BY m.movie_id, m.title;

SELECT
    a.actor_id,
    a.full_name,
    COUNT(mc.movie_id) AS movies_count
FROM actors a
JOIN movie_cast mc ON a.actor_id = mc.actor_id
GROUP BY a.actor_id, a.full_name
HAVING COUNT(mc.movie_id) > 5;

SELECT
    m.movie_id,
    m.title,
    m.release_year,
    ROUND(AVG(r.rating), 2) AS avg_rating,
    GROUP_CONCAT(DISTINCT CONCAT(a.full_name, ' (', mc.role_name, ')') ORDER BY a.full_name SEPARATOR '; ') AS cast_list,
    GROUP_CONCAT(DISTINCT CONCAT(c.country_name, ': ', FORMAT(bo.gross_amount, 2), ' ', bo.currency) ORDER BY c.country_name SEPARATOR '; ') AS box_office_by_country
FROM movies m
LEFT JOIN reviews r ON m.movie_id = r.movie_id
LEFT JOIN movie_cast mc ON m.movie_id = mc.movie_id
LEFT JOIN actors a ON mc.actor_id = a.actor_id
LEFT JOIN box_office bo ON m.movie_id = bo.movie_id
LEFT JOIN countries c ON bo.country_id = c.country_id
GROUP BY m.movie_id, m.title, m.release_year;

SELECT
    m.movie_id,
    m.title,
    m.release_year,
    bo.gross_amount AS us_gross_usd
FROM movies m
JOIN box_office bo ON m.movie_id = bo.movie_id
JOIN countries c ON bo.country_id = c.country_id
WHERE m.release_year = 2023
  AND c.country_code = 'US'
  AND bo.gross_amount = (
      SELECT MAX(bo2.gross_amount)
      FROM movies m2
      JOIN box_office bo2 ON m2.movie_id = bo2.movie_id
      JOIN countries c2 ON bo2.country_id = c2.country_id
      WHERE m2.release_year = 2023
        AND c2.country_code = 'US'
  );