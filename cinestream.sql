CREATE DATABASE cinestream;
USE cinestream;

-- 1. directors (no FK, so it can come first)
CREATE TABLE directors (
  director_id INT PRIMARY KEY,
  name VARCHAR(100) NOT NULL,
  country VARCHAR(50)
);

-- 2. genres (no FK)
CREATE TABLE genres (
  genre_id INT PRIMARY KEY,        -- unique id for each genre
  genre_name VARCHAR(50) NOT NULL  -- like 'Action', must have a value
);

-- 3. users (no FK)
CREATE TABLE users (
  user_id INT PRIMARY KEY,
  username VARCHAR(50) NOT NULL,
  email VARCHAR(100) NOT NULL UNIQUE   -- UNIQUE = no two users with the same email
);

-- 4. movies (points to genres and directors)
CREATE TABLE movies (
    movie_id     INT PRIMARY KEY,
    title        VARCHAR(150) NOT NULL,
    release_year INT,
    duration     INT,
    genre_id     INT, -- NO "NOT NULL" -> a film may have no genre
    director_id  INT, -- NO "NOT NULL" -> a film may have no director
    FOREIGN KEY (genre_id) REFERENCES genres (genre_id),
    FOREIGN KEY (director_id) REFERENCES directors (director_id)
);
DESCRIBE movies;

-- 5. actors (no FK)
CREATE TABLE actors (
  actor_id INT PRIMARY KEY,
  name VARCHAR(100) NOT NULL,
  birth_year INT,
  country VARCHAR(50)
);

-- 6. reviews (points to movies and users)
CREATE TABLE reviews (
  review_id INT PRIMARY KEY,
  movie_id INT NOT NULL,           -- every review MUST belong to a movie
  user_id INT NOT NULL,            -- every review MUST belong to a user
  rating INT NOT NULL CHECK (rating BETWEEN 1 AND 5),
  comment VARCHAR(255),            -- free text, may be empty
  FOREIGN KEY (movie_id) REFERENCES movies(movie_id),
  FOREIGN KEY (user_id) REFERENCES users(user_id)
);
DESCRIBE reviews;

-- 7. movie_actors (the N:M bridge, created last)
CREATE TABLE movie_actors (
  movie_id INT,
  actor_id INT,
  PRIMARY KEY (movie_id, actor_id),   -- composite key: the PAIR must be unique
  FOREIGN KEY (movie_id) REFERENCES movies(movie_id),
  FOREIGN KEY (actor_id) REFERENCES actors(actor_id)
);
DESCRIBE movie_actors;
SHOW TABLES;

-- Uppgift 3 – INSERT INTO


INSERT INTO directors (director_id, name, country) VALUES
    (1, 'Christopher Nolan', 'UK'),
    (2, 'James Cameron', 'Canada'),
    (3, 'Quentin Tarantino', 'USA'),
    (4, 'Steven Spielberg', 'USA'),
    (5, 'Greta Gerwig', 'USA');

INSERT INTO genres (genre_id, genre_name) VALUES
    (1, 'Action'),
    (2, 'Sci-Fi'),
    (3, 'Drama'),
    (4, 'Comedy'),
    (5, 'Horror');

INSERT INTO movies (movie_id, title, release_year, duration, genre_id, director_id) VALUES
    (1, 'Inception', 2010, 148, 2, 1),
    (2, 'Interstellar', 2014, 169, 2, 1),
    (3, 'Titanic', 1997, 195, 3, 2),
    (4, 'Avatar', 2009, 162, 2, 2),
    (5, 'Pulp Fiction', 1994, 154, 3, 3),
    (6, 'Jurassic Park', 1993, 127, 1, 4),
    (7, 'Unknown Movie', 2025, 95, NULL, NULL),
    (8, 'Mystery Movie', 2024, 110, 3, NULL);

INSERT INTO users (user_id, username, email) VALUES
    (1, 'Alex', 'alex@example.com'),
    (2, 'Sara', 'sara@example.com'),
    (3, 'Emma', 'emma@example.com'),
    (4, 'Lucas', 'lucas@example.com'),
    (5, 'Oliver', 'oliver@example.com');

INSERT INTO reviews (review_id, movie_id, user_id, rating, comment) VALUES
    (1, 1, 1, 5, 'Amazing movie'),
    (2, 1, 2, 4, 'Really good'),
    (3, 2, 3, 5, 'Masterpiece'),
    (4, 3, 1, 4, 'Great story'),
    (5, 4, 4, 3, 'Good visuals'),
    (6, 5, 2, 5, 'Fantastic'),
    (7, 2, 4, 4, 'Interesting');

INSERT INTO actors (actor_id, name, birth_year, country) VALUES
    (1, 'Leonardo DiCaprio', 1974, 'USA'),
    (2, 'Cillian Murphy', 1976, 'Ireland'),
    (3, 'Matthew McConaughey', 1969, 'USA'),
    (4, 'Kate Winslet', 1975, 'UK'),
    (5, 'Samuel L. Jackson', 1948, 'USA'),
    (6, 'Morgan Freeman', 1937, 'USA');

INSERT INTO movie_actors (movie_id, actor_id) VALUES
    (1, 1),
    (1, 2),
    (2, 3),
    (3, 1),
    (3, 4),
    (4, 4),
    (5, 5),
    (6, 5);

SELECT COUNT(*) FROM movies;
SELECT COUNT(*) FROM reviews;
SELECT COUNT(*) FROM movie_actors;
-- INSERT INTO reviews VALUES (8, 1, 1, 7, 'Wow');

-- Task 4 – SELECT
SELECT * FROM movies;
-- 4.2 Only title and release year
SELECT title, release_year FROM movies;
-- 4.3 Movies released after 2010
SELECT * FROM movies
WHERE release_year > 2010;

-- 4.4 Movies longer than 150 minutes
SELECT * FROM movies
WHERE duration > 150;

-- 4.5 Sort by release year, newest first
SELECT * FROM movies
ORDER BY release_year DESC ;

-- 4.6 Reviews with rating 5
SELECT * FROM reviews
WHERE rating = 5;

-- 4.7 Movies whose title starts with I
SELECT * FROM movies
WHERE title LIKE 'I%';

-- 4.8 Count the movies
SELECT COUNT(*) AS antal_filmer FROM movies;

-- =====================================================
-- Task 5 – INNER JOIN (only rows that match on both sides)

-- 5.1 Movies that have a director: title + director name
SELECT m.title, d.name AS director_name
FROM movies m
INNER JOIN directors d ON m.director_id = d.director_id;

-- 5.2 Movies that have a genre: title + genre name
SELECT m.title, g.genre_name
FROM movies m
INNER JOIN genres g ON m.genre_id = g.genre_id;


-- 5.3 All reviews with username, rating and comment
SELECT u.username, r.rating, r.comment
FROM reviews r
INNER JOIN users u ON r.user_id = u.user_id;

-- Task 6 – LEFT JOIN (keep every row from the left table)
-- 6.1 All movies with their director, even movies without a director
SELECT m.title, d.name AS director_name
FROM movies m
LEFT JOIN directors d ON m.director_id = d.director_id;

-- 6.2 All users with their reviews, even users without reviews
SELECT u.username, r.rating, r.comment
FROM users u
LEFT JOIN reviews r ON r.user_id = u.user_id;

-- 6.3 Movies that have NO review at all
SELECT m.title
FROM movies m
LEFT JOIN reviews r ON r.movie_id = m.movie_id
WHERE r.review_id IS NULL;

-- Task 7 – RIGHT JOIN (keep every row from the right table)
-- 7.1 All directors with their movies, even directors without movies
SELECT m.title, d.name AS director_name
FROM movies m
RIGHT JOIN directors d ON m.director_id = d.director_id;

-- 7.2 All genres with their movies, even genres without movies
SELECT m.title, g.genre_name
FROM movies m
RIGHT JOIN genres g ON m.genre_id = g.genre_id;

-- 7.3 Directors who have NO movie
SELECT d.name AS director_name
FROM movies m
RIGHT JOIN directors d ON m.director_id = d.director_id
WHERE m.movie_id IS NULL;

-- Task 8 – FULL OUTER JOIN (MySQL: LEFT JOIN + UNION + RIGHT JOIN)
-- 8.1 All movies and all directors
SELECT m.title, d.name AS director_name
FROM movies m
LEFT JOIN directors d ON m.director_id = d.director_id
UNION
SELECT m.title, d.name AS director_name
FROM movies m
RIGHT JOIN directors d ON m.director_id = d.director_id;

-- 8.2 All movies and all genres
SELECT m.title, g.genre_name
FROM movies m
LEFT JOIN genres g ON m.genre_id = g.genre_id
UNION
SELECT m.title, g.genre_name
FROM movies m
RIGHT JOIN genres g ON m.genre_id = g.genre_id;


-- 8.3 Only the "lonely" ones: movies without a director
-- AND directors without movies, in the same result
SELECT m.title, d.name AS director_name
FROM movies m
LEFT JOIN directors d ON m.director_id = d.director_id
WHERE d.director_id IS NULL
UNION
SELECT m.title, d.name AS director_name
FROM movies m
RIGHT JOIN directors d ON m.director_id = d.director_id
WHERE m.movie_id IS NULL;

-- Task 10 – JOIN with several tables
-- 10.1 Movies that have BOTH a director and a genre
-- Path: movies -> directors, movies -> genres (two INNER JOINs)

SELECT m.title, d.name AS director_name, g.genre_name
FROM movies m
INNER JOIN directors d ON m.director_id = d.director_id
INNER JOIN genres g    ON m.genre_id = g.genre_id;

-- 10.2 All reviews with the movie title and the username
-- Path: reviews -> movies, reviews -> users
SELECT m.title, u.username, r.rating, r.comment
FROM reviews r
INNER JOIN movies m ON r.movie_id = m.movie_id
INNER JOIN users u  ON r.user_id = u.user_id;

-- 10.3 All movies with director, genre, username and rating,
--      even if information is missing (LEFT JOIN everywhere)
SELECT m.title, d.name AS director_name, g.genre_name,
       u.username, r.rating
FROM movies m
LEFT JOIN directors d ON m.director_id = d.director_id
LEFT JOIN genres g    ON m.genre_id = g.genre_id
LEFT JOIN reviews r   ON r.movie_id = m.movie_id
LEFT JOIN users u     ON r.user_id = u.user_id;

-- Task 10B – Many-to-Many (movies <-> actors)
-- 10B.1 Check the ER diagram: Movies – MovieActors – Actors (in cinestream.md)


-- 10B.2 Check the test data is there
SELECT * FROM actors;
SELECT * FROM movie_actors;

-- 10B.3 Movies with their actors (INNER JOIN through the bridge
SELECT m.title, a.name AS actor_name
FROM movies m
INNER JOIN movie_actors ma ON ma.movie_id = m.movie_id
INNER JOIN actors a        ON a.actor_id = ma.actor_id;

-- 10B.4 All movies Leonardo DiCaprio is in
SELECT m.title
FROM actors a
INNER JOIN movie_actors ma ON a.actor_id = ma.actor_id
INNER JOIN movies m ON ma.movie_id = m.movie_id
WHERE a.name = 'Leonardo DiCaprio';

-- 10B.5 All actors in Inception
SELECT a.name AS actor_name
FROM movies m
INNER JOIN movie_actors ma ON m.movie_id = ma.movie_id
INNER JOIN actors a ON ma.actor_id = a.actor_id
WHERE m.title = 'inception';

-- 10B.6. Visa alla filmer, även filmer utan skådespelare, med LEFT JOIN.
SELECT m.title, a.name AS actor_name
FROM movies m
LEFT JOIN movie_actors ma on m.movie_id = ma.movie_id
LEFT JOIN actors a ON a.actor_id = ma.actor_id;

-- 10B.7. Visa alla skådespelare, även de utan filmer, med RIGHT JOIN.
SELECT m.title, a.name AS actor_name
FROM movies m
INNER JOIN movie_actors ma ON ma.movie_id = m.movie_id
RIGHT JOIN actors a        ON a.actor_id = ma.actor_id;

-- 10B.8. Visa alla filmer och alla skådespelare, oavsett matchning, med FULL OUTER JOIN.
-- 10B.8 All movies and all actors (FULL OUTER JOIN = 10B.6 UNION 10B.7)
-- Expected: 11 rows (8 pairs + 2 lonely movies + Morgan Freeman)
SELECT m.title, a.name AS actor_name
FROM movies m
LEFT JOIN movie_actors ma ON ma.movie_id = m.movie_id
LEFT JOIN actors a        ON a.actor_id = ma.actor_id
UNION
SELECT m.title, a.name AS actor_name
FROM movies m
INNER JOIN movie_actors ma ON ma.movie_id = m.movie_id
RIGHT JOIN actors a        ON a.actor_id = ma.actor_id;

-- 10B.9. Lägg till Morgan Freeman i Mystery Movie.
INSERT INTO movie_actors (movie_id, actor_id) VALUES (8, 6);
SELECT *
FROM movie_actors
WHERE movie_id = 8 AND actor_id = 6;
-- check
SELECT m.title, a.name
FROM movie_actors ma
INNER JOIN movies m ON m.movie_id = ma.movie_id
INNER JOIN actors a ON a.actor_id = ma.actor_id
WHERE ma.movie_id = 8 AND ma.actor_id = 6;

-- 10B.10. Ta bort kopplingen mellan Leonardo DiCaprio och Titanic utan att ta bort filmen eller
-- skådespelaren.

DELETE FROM movie_actors
WHERE movie_id = 3 AND actor_id = 1;
-- check
SELECT *
FROM movie_actors
WHERE movie_id = 3 AND actor_id = 1;

-- ============================================================
-- Task 11 – UPDATE

-- 11.1 Ändra Alex till Alexander.
UPDATE  users
SET username = 'Alexander'
WHERE user_id = 1;

-- 11.2. Ändra längden på Inception till 150 minuter.
UPDATE movies
SET duration = 150
WHERE movie_id = 1;

-- 11.3. Ändra Saras recension av Inception från 4 till 5.
UPDATE reviews
SET rating = 5
WHERE movie_id = 1;
-- check
SELECT *
FROM reviews
WHERE movie_id = 1 AND user_id = 2;

-- 11.4. Tilldela Greta Gerwig som regissör för Mystery Movie.
UPDATE movies
SET director_id = 5
WHERE movie_id = 8;
-- check
SELECT *
FROM movies
WHERE movie_id = 8;
-- check director name
SELECT m.title, d.name AS director_name
FROM movies m
INNER JOIN directors d
ON m.director_id = d.director_id
WHERE m.movie_id = 8;

-- Task 12 – ALTER TABLE

-- 12.1. Lägg till language i Movies med datatypen VARCHAR(50).
ALTER TABLE movies
ADD COLUMN language VARCHAR(50)
-- check
DESCRIBE movies;
-- 12.2. Uppdatera alla filmer så att språket är English.
UPDATE movies
SET language = 'English';
-- check
SELECT movie_id, title, language
FROM movies;

-- 12.3. Lägg till subscription_type i Users med standardvärdet Basic.
ALTER TABLE users
ADD COLUMN subscription_type VARCHAR(20) DEFAULT 'Basic';
-- check
DESCRIBE users;
SELECT user_id, username, subscription_type
FROM users;

-- 12.4. Ändra Saras prenumeration till Premium.
UPDATE users
SET subscription_type = 'Premium'
WHERE user_id = 2;
-- check
SELECT user_id, username, subscription_type
FROM users
WHERE user_id = 2;

-- 12.5. Ta bort kolumnen language från Movies.
ALTER TABLE movies
DROP COLUMN language;
-- check
DESCRIBE movies;

-- Task 13 – DELETE
-- 13.1. Ta bort recensionen med review_id = 5.
DELETE FROM reviews
WHERE review_id = 5;
-- check
SELECT * FROM reviews
WHERE review_id = 5;

-- 13.2. Ta bort användaren Oliver.
DELETE FROM users
WHERE user_id = 5;

-- 13.3. Ta bort filmen Unknown Movie.
DELETE FROM movies
WHERE movie_id = 7;

-- 13.4. Försök ta bort Inception utan att först ta bort dess recensioner eller skådespelarkopplingar. Förklara
-- vad som händer.
DELETE FROM movies
WHERE movie_id = 1; -- failed first time

-- 13.5. Ta bort recensionerna och kopplingarna i MovieActors som tillhör Inception. Ta därefter bort själva
-- filmen.
DELETE FROM reviews      WHERE movie_id = 1;
DELETE FROM movie_actors WHERE movie_id = 1;
-- now remove movie inception
DELETE FROM movies       WHERE movie_id = 1;

-- check
SELECT *
FROM movies
WHERE movie_id = 1;

-- Task 14 – DROP TABLE

-- Create the temporary table
CREATE TABLE watchlist (
  watchlist_id INT PRIMARY KEY,
  user_id INT,
  movie_id INT,
  added_date DATE,
  FOREIGN KEY (user_id) REFERENCES users(user_id),
  FOREIGN KEY (movie_id) REFERENCES movies(movie_id)
);

-- Add 3 rows (only ids that still exist!)
INSERT INTO watchlist (watchlist_id, user_id, movie_id, added_date) VALUES
  (1, 1, 2, '2026-12-08'),   -- Alexander: Interstellar
  (2, 2, 3, '2026-12-08'),   -- Sara: Titanic
  (3, 3, 6, '2026-12-08');   -- Emma: Jurassic Park

-- Show the content
SELECT * FROM watchlist;     -- Expected: 3 rows

-- Remove the whole table
DROP TABLE watchlist;

-- check
SHOW TABLES;
SELECT * FROM users;
SELECT * FROM movies;
