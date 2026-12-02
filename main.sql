USE lab4;

CREATE TABLE IF NOT EXISTS movie_reviews (
    review_id INT AUTO_INCREMENT PRIMARY KEY,
    movie_id INT NOT NULL,
    reviewer_name VARCHAR(100) NOT NULL,
    comment TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS deleted_movies_log (
    log_id INT AUTO_INCREMENT PRIMARY KEY,
    deleted_movie_id INT,
    deleted_title VARCHAR(100),
    deleted_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

DELIMITER //

CREATE TRIGGER trg_reviews_before_insert
BEFORE INSERT ON movie_reviews
FOR EACH ROW
BEGIN
    IF NOT EXISTS (SELECT 1 FROM movies WHERE movie_id = NEW.movie_id) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Помилка цілісності: фільму з таким movie_id не існує';
    END IF;
    IF NEW.reviewer_name NOT IN ('Svitlana', 'Petro', 'Olha', 'Taras') THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Дозволені імена лише: Svitlana, Petro, Olha, Taras';
    END IF;
END //

CREATE TRIGGER trg_reviews_before_update
BEFORE UPDATE ON movie_reviews
FOR EACH ROW
BEGIN
    IF NOT EXISTS (SELECT 1 FROM movies WHERE movie_id = NEW.movie_id) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Помилка цілісності: неможливо оновити на неіснуючий movie_id';
    END IF;
END //

CREATE TRIGGER trg_movies_before_delete_reviews
BEFORE DELETE ON movies
FOR EACH ROW
BEGIN
    IF EXISTS (SELECT 1 FROM movie_reviews WHERE movie_id = OLD.movie_id) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Помилка цілісності: неможливо видалити фільм, до якого є відгуки';
    END IF;
END //

CREATE TRIGGER trg_log_movie_delete
AFTER DELETE ON movies
FOR EACH ROW
BEGIN
    INSERT INTO deleted_movies_log (deleted_movie_id, deleted_title)
    VALUES (OLD.movie_id, OLD.title);
END //

CREATE TRIGGER trg_prevent_genre_delete
BEFORE DELETE ON genres
FOR EACH ROW
BEGIN
    SIGNAL SQLSTATE '45000'
    SET MESSAGE_TEXT = 'Видалення записів із таблиці genres заборонено';
END //


CREATE TRIGGER trg_movies_before_insert_no_double_zero
BEFORE INSERT ON movies
FOR EACH ROW
BEGIN
    IF NEW.release_year MOD 100 = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Рік випуску не може закінчуватися двома нулями';
    END IF;
END //

CREATE TRIGGER trg_movies_before_update_no_double_zero
BEFORE UPDATE ON movies
FOR EACH ROW
BEGIN
    IF NEW.release_year MOD 100 = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Рік випуску не може закінчуватися двома нулями';
    END IF;
END //

CREATE PROCEDURE sp_insert_genre(IN p_name VARCHAR(50))
BEGIN
    INSERT INTO genres (name) VALUES (p_name);
END //

CREATE PROCEDURE sp_link_movie_genre(
    IN p_movie_title VARCHAR(100),
    IN p_genre_name VARCHAR(50)
)
BEGIN
    DECLARE v_movie_id INT;
    DECLARE v_genre_id INT;
    SELECT movie_id INTO v_movie_id FROM movies WHERE title = p_movie_title LIMIT 1;
    SELECT genre_id INTO v_genre_id FROM genres WHERE name = p_genre_name LIMIT 1;
    IF v_movie_id IS NULL OR v_genre_id IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Фільм або жанр з такою назвою не знайдено';
    ELSE
        INSERT IGNORE INTO movie_genres (movie_id, genre_id)
        VALUES (v_movie_id, v_genre_id);
    END IF;
END //

CREATE PROCEDURE sp_insert_noname_countries(IN p_start_num INT)
BEGIN
    DECLARE i INT DEFAULT 0;
    WHILE i < 10 DO
        INSERT INTO countries (name)
        VALUES (CONCAT('Noname', p_start_num + i));
        SET i = i + 1;
    END WHILE;
END //

CREATE FUNCTION fn_movie_year_stat(p_stat_type VARCHAR(10))
RETURNS DECIMAL(10, 2)
DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_res DECIMAL(10, 2);
    IF UPPER(p_stat_type) = 'MAX' THEN
        SELECT MAX(release_year) INTO v_res FROM movies;
    ELSEIF UPPER(p_stat_type) = 'MIN' THEN
        SELECT MIN(release_year) INTO v_res FROM movies;
    ELSEIF UPPER(p_stat_type) = 'SUM' THEN
        SELECT SUM(release_year) INTO v_res FROM movies;
    ELSEIF UPPER(p_stat_type) = 'AVG' THEN
        SELECT AVG(release_year) INTO v_res FROM movies;
    ELSE
        SET v_res = NULL;
    END IF;
    RETURN v_res;
END //

CREATE PROCEDURE sp_get_movie_year_stat(IN p_stat_type VARCHAR(10))
BEGIN
    SELECT p_stat_type AS stat_type, fn_movie_year_stat(p_stat_type) AS result_value;
END //

CREATE PROCEDURE sp_split_movies_cursor()
BEGIN
    DECLARE done INT DEFAULT FALSE;
    DECLARE v_movie_id INT;
    DECLARE v_title VARCHAR(100);
    DECLARE v_description TEXT;
    DECLARE v_release_year INT;
    DECLARE v_country_id INT;
    DECLARE v_ts VARCHAR(20);
    DECLARE v_tbl1 VARCHAR(64);
    DECLARE v_tbl2 VARCHAR(64);
    DECLARE cur_movies CURSOR FOR
        SELECT movie_id, title, description, release_year, country_id FROM movies;
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = TRUE;
    SET v_ts = DATE_FORMAT(NOW(), '%Y%m%d_%H%i%s');
    SET v_tbl1 = CONCAT('movies_part1_', v_ts);
    SET v_tbl2 = CONCAT('movies_part2_', v_ts);
    SET @sql_c1 = CONCAT('CREATE TABLE ', v_tbl1, ' LIKE movies');
    PREPARE stmt1 FROM @sql_c1;
    EXECUTE stmt1;
    DEALLOCATE PREPARE stmt1;
    SET @sql_c2 = CONCAT('CREATE TABLE ', v_tbl2, ' LIKE movies');
    PREPARE stmt2 FROM @sql_c2;
    EXECUTE stmt2;
    DEALLOCATE PREPARE stmt2;
    OPEN cur_movies;
    read_loop: LOOP
        FETCH cur_movies INTO v_movie_id, v_title, v_description, v_release_year, v_country_id;
        IF done THEN
            LEAVE read_loop;
        END IF;
        IF RAND() < 0.5 THEN
            SET @sql_ins = CONCAT(
                'INSERT INTO ', v_tbl1, ' (movie_id, title, description, release_year, country_id) VALUES (',
                v_movie_id, ', ', QUOTE(v_title), ', ', IFNULL(QUOTE(v_description), 'NULL'), ', ',
                v_release_year, ', ', IFNULL(v_country_id, 'NULL'), ')'
            );
        ELSE
            SET @sql_ins = CONCAT(
                'INSERT INTO ', v_tbl2, ' (movie_id, title, description, release_year, country_id) VALUES (',
                v_movie_id, ', ', QUOTE(v_title), ', ', IFNULL(QUOTE(v_description), 'NULL'), ', ',
                v_release_year, ', ', IFNULL(v_country_id, 'NULL'), ')'
            );
        END IF;
        PREPARE stmt_ins FROM @sql_ins;
        EXECUTE stmt_ins;
        DEALLOCATE PREPARE stmt_ins;
    END LOOP;
    CLOSE cur_movies;
    SELECT v_tbl1 AS table_1, v_tbl2 AS table_2;
END //

DELIMITER ;
