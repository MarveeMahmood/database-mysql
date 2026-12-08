```mermaid
erDiagram
  DIRECTORS ||--o{ MOVIES : "directs"
  GENRES ||--o{ MOVIES : "groups"
  MOVIES ||--o{ REVIEWS : "gets"
  USERS ||--o{ REVIEWS : "writes"
  MOVIES ||--o{ MOVIE_ACTORS : "has"
  ACTORS ||--o{ MOVIE_ACTORS : "plays in"
```
- directors → movies = 1:N, FK in movies (director_id)
- genres → movies = 1:N, FK in movies (genre_id)
- users → reviews and movies → reviews = 1:N each, reviews has 2 FKs
- movies ↔ actors = N:M, needs movie_actors in the middle
- director_id + genre_id can be NULL (a movie can be missing them)

## Create order
first the "one" tables (directors, genres, users, actors), then movies, then the ones that connect two (reviews, movie_actors). a table can't point to something that doesn't exist yet.

## Reflections

**5 – Why is Unknown Movie not shown with INNER JOIN (movies + directors)?**
it has director_id = NULL so there is no director to match. INNER JOIN only keeps rows that match in both tables. with LEFT JOIN it shows up with NULL.

**6 – What is shown in the right table's columns when there's no match?**
NULL. LEFT JOIN keeps the left row but the right side is empty. ex: Oliver had no reviews → rating and comment = NULL.

**7 – Can 7.1 be written with LEFT JOIN?**
yes, just swap the tables: FROM directors LEFT JOIN movies. RIGHT JOIN A,B = LEFT JOIN B,A. teacher said most people just use LEFT.

**8 – Difference INNER JOIN vs FULL OUTER JOIN?**
INNER = only pairs (6 rows for movies+directors). FULL = everyone from both sides, NULL where no partner (9 rows). MySQL has no FULL OUTER JOIN → I used LEFT JOIN + UNION + RIGHT JOIN.

**10B – Why movie_actors? Why composite key? Double registration?**
- a movie has many actors and an actor many movies, one cell can't hold many ids → needs its own table
- PK = (movie_id, actor_id) together, the pair must be unique
- adding the same pair twice → "Duplicate entry" error, the key stops it

**11 – What happens if you forget WHERE in UPDATE?**
ALL rows change. ex: every user would be called Alexander. always check WHERE first (or run a SELECT with the same WHERE before).

**13 – How do foreign keys affect deleting?**
can't delete a row that others still point to. deleting Inception gave error 1451 because reviews + movie_actors pointed to it. had to delete those first, then the movie. we didn't use CASCADE so MySQL never deletes anything extra by itself.

**14 – DELETE FROM vs DROP TABLE?**
DELETE FROM watchlist = removes the rows, table is still there (empty).
DROP TABLE watchlist = removes the whole table, rows + columns + structure. gone.

## Things I learned / mistakes
- `> 2010` doesn't include 2010, use `>=` for that
- one INNER JOIN in a chain drops rows, even if the rest are LEFT
- `%` in LIKE = anything after
- CHECK (rating BETWEEN 1 AND 5) blocked rating 7 ✓
- DEFAULT 'Basic' gave all users Basic without any UPDATE
