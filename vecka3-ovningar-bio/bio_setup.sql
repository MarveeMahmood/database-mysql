-- ============================================================
-- Backend och databaser – Vecka 2 · Övningar
-- Övningsdatabas: bio (en liten biograf)
--
-- Så här kör du skriptet i DataGrip:
--   1. Öppna filen (File → Open)
--   2. Välj din MySQL-anslutning uppe till höger i editorn
--   3. Markera allt (Ctrl+A / Cmd+A) och kör (Ctrl+Enter / Cmd+Enter)
--
-- Du kan köra skriptet igen när som helst för att återställa
-- databasen till utgångsläget.
-- ============================================================

DROP DATABASE IF EXISTS bio;
CREATE DATABASE bio;
USE bio;

CREATE TABLE genre (
  genreId   INT NOT NULL AUTO_INCREMENT,
  genreName VARCHAR(50) NOT NULL UNIQUE,
  PRIMARY KEY (genreId)
);

CREATE TABLE movie (
  movieId       INT NOT NULL AUTO_INCREMENT,
  movieTitle    VARCHAR(100) NOT NULL,
  movieMinutes  INT NOT NULL,
  movieAgeLimit INT NOT NULL DEFAULT 0,
  PRIMARY KEY (movieId),
  CONSTRAINT chk_movie_minutes CHECK (movieMinutes > 0)
);

-- Kopplingstabell mellan movie och genre (många-till-många)
CREATE TABLE movie_genre (
  mgMovieId INT NOT NULL,
  mgGenreId INT NOT NULL,
  PRIMARY KEY (mgMovieId, mgGenreId),
  CONSTRAINT fk_mg_movie FOREIGN KEY (mgMovieId) REFERENCES movie(movieId)
    ON DELETE CASCADE,
  CONSTRAINT fk_mg_genre FOREIGN KEY (mgGenreId) REFERENCES genre(genreId)
);

CREATE TABLE hall (
  hallId    INT NOT NULL AUTO_INCREMENT,
  hallName  VARCHAR(50) NOT NULL,
  hallSeats INT NOT NULL,
  PRIMARY KEY (hallId),
  CONSTRAINT chk_hall_seats CHECK (hallSeats > 0)
);

CREATE TABLE screening (
  screeningId        INT NOT NULL AUTO_INCREMENT,
  screeningMovieId   INT NOT NULL,
  screeningHallId    INT NOT NULL,
  screeningStart     DATETIME NOT NULL,
  screeningPrice     DECIMAL(6,2) NOT NULL,
  screeningSeatsLeft INT NOT NULL,
  PRIMARY KEY (screeningId),
  CONSTRAINT fk_screening_movie FOREIGN KEY (screeningMovieId) REFERENCES movie(movieId),
  CONSTRAINT fk_screening_hall  FOREIGN KEY (screeningHallId)  REFERENCES hall(hallId),
  CONSTRAINT chk_screening_price CHECK (screeningPrice > 0),
  CONSTRAINT chk_seats_left      CHECK (screeningSeatsLeft >= 0)
);

CREATE TABLE customer (
  customerId      INT NOT NULL AUTO_INCREMENT,
  customerName    VARCHAR(100) NOT NULL,
  customerEmail   VARCHAR(100) NOT NULL UNIQUE,
  customerBalance DECIMAL(8,2) NOT NULL DEFAULT 0,  -- saldo på presentkortet
  PRIMARY KEY (customerId),
  CONSTRAINT chk_balance CHECK (customerBalance >= 0)
);

CREATE TABLE booking (
  bookingId          INT NOT NULL AUTO_INCREMENT,
  bookingCustomerId  INT NOT NULL,
  bookingScreeningId INT NOT NULL,
  bookingSeats       INT NOT NULL,
  bookingCreatedAt   DATETIME DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (bookingId),
  CONSTRAINT fk_booking_customer  FOREIGN KEY (bookingCustomerId)  REFERENCES customer(customerId),
  CONSTRAINT fk_booking_screening FOREIGN KEY (bookingScreeningId) REFERENCES screening(screeningId),
  CONSTRAINT chk_booking_seats CHECK (bookingSeats > 0)
);

INSERT INTO genre (genreName) VALUES
  ('Drama'),      -- 1
  ('Komedi'),     -- 2
  ('Animerat'),   -- 3
  ('Action'),     -- 4
  ('Skräck');     -- 5 (har inga filmer)

INSERT INTO movie (movieTitle, movieMinutes, movieAgeLimit) VALUES
  ('Norrsken',        118, 11),  -- 1
  ('Kaffe och kaos',   95,  7),  -- 2
  ('Lilla draken',     82,  0),  -- 3
  ('Sista tåget',     130, 15),  -- 4
  ('Vinterljus',      104, 11),  -- 5 (visas inte just nu)
  ('Robotkatten',      88,  7);  -- 6

INSERT INTO movie_genre (mgMovieId, mgGenreId) VALUES
  (1, 1),          -- Norrsken: Drama
  (2, 2), (2, 1),  -- Kaffe och kaos: Komedi, Drama
  (3, 3), (3, 2),  -- Lilla draken: Animerat, Komedi
  (4, 4), (4, 1),  -- Sista tåget: Action, Drama
  (5, 1),          -- Vinterljus: Drama
  (6, 3);          -- Robotkatten: Animerat

INSERT INTO hall (hallName, hallSeats) VALUES
  ('Salong 1',        80),  -- 1
  ('Salong 2',        40),  -- 2
  ('Lilla salongen',  12);  -- 3

INSERT INTO screening
  (screeningMovieId, screeningHallId, screeningStart, screeningPrice, screeningSeatsLeft) VALUES
  (1, 1, '2026-12-18 19:00', 150.00, 75),  -- 1 Norrsken
  (2, 2, '2026-12-18 18:00', 130.00, 39),  -- 2 Kaffe och kaos
  (3, 3, '2026-12-19 13:00', 100.00,  2),  -- 3 Lilla draken (nästan fullt)
  (4, 1, '2026-12-19 21:00', 160.00, 78),  -- 4 Sista tåget
  (3, 2, '2026-12-20 11:00', 100.00, 30),  -- 5 Lilla draken
  (6, 3, '2026-12-20 15:00',  90.00, 12);  -- 6 Robotkatten (inga bokningar)

INSERT INTO customer (customerName, customerEmail, customerBalance) VALUES
  ('Anna Svensson',  'anna@example.com',  500.00),  -- 1
  ('Erik Johansson', 'erik@example.com',  200.00),  -- 2
  ('Sara Ali',       'sara@example.com',    0.00),  -- 3
  ('Johan Berg',     'johan@example.com', 300.00);  -- 4 (har inte bokat något)

INSERT INTO booking (bookingCustomerId, bookingScreeningId, bookingSeats) VALUES
  (1, 1, 2),   -- 1 Anna:  Norrsken, 2 platser
  (2, 2, 1),   -- 2 Erik:  Kaffe och kaos, 1 plats
  (3, 3, 4),   -- 3 Sara:  Lilla draken 19/12, 4 platser
  (1, 4, 2),   -- 4 Anna:  Sista tåget, 2 platser
  (2, 1, 3),   -- 5 Erik:  Norrsken, 3 platser
  (3, 5, 10),  -- 6 Sara:  Lilla draken 20/12, 10 platser
  (1, 3, 6);   -- 7 Anna:  Lilla draken 19/12, 6 platser

-- Kontroll: ska visa 6 visningar med film och salong
SELECT s.screeningId, m.movieTitle, h.hallName, s.screeningStart, s.screeningSeatsLeft
FROM screening s
INNER JOIN movie m ON m.movieId = s.screeningMovieId
INNER JOIN hall  h ON h.hallId  = s.screeningHallId
ORDER BY s.screeningStart;
