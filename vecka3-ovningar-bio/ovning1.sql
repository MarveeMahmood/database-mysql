
-- ==================================================
-- 🎬 CINEMA LJUSET – Episode 1
-- Övning 1 – ER-diagram, JOIN och transaktioner
-- Databas: bio
-- 🚪 DEL B · The Bouncers (constraints)
-- Uppgift: Gissa om satsen går igenom.
-- Om inte: vilken regel stoppar den och vilken felkod?

-- 🍿 We send in rule-breaking customers and watch the bouncers throw them out.
--    Fun for everyone except the customers. 🙃
-- ==================================================

USE bio;

-- Sats 1
INSERT INTO movie (movieTitle, movieMinutes) VALUES ('Kortfilm', 0);
-- Gissning: [0 minutes? That's not a movie, that's a loading screen. CHECK will kick it out.]

-- Resultat: [Går inte. CHECK chk_movie_minutes (movieMinutes > 0). Fel 3819]
-- [2026-12-14 21:02:06:544] [HY000][3819] Check constraint 'chk_movie_minutes' is violated.

-- Sats 2
INSERT INTO movie (movieTitle, movieMinutes) VALUES ('Tyst film', 60);
-- Gissning: [60 minutes, no age limit given. Should pass – MySQL fills in the boring parts itself.]

-- Resultat: [Går igenom. Alla regler uppfylls]
-- [2026-12-14 21:22:06:224] 1 row affected in 14 ms

-- Sats 3
INSERT INTO customer (customerName, customerEmail) VALUES ('Lisa', 'anna@example.com');
-- Gissning: [Lisa using Anna's email? Bold. UNIQUE says one email, one person. Nice try, Lisa.]

-- Resultat: [Går inte. UNIQUE på customerEmail – Anna har redan den e-posten. Fel 1062]
-- [2026-12-14 21:24:59:407] [23000][1062] Duplicate entry 'anna@example.com' for key 'customer.customerEmail'

-- Sats 4
INSERT INTO screening (screeningMovieId, screeningHallId, screeningStart, screeningPrice, screeningSeatsLeft)
VALUES (9, 1, '2026-12-21 18:00', 120, 80);
-- Gissning: [Movie 9 doesn't exist. You can't show a movie nobody made. The foreign key will laugh.]

-- Resultat: [Går inte. FOREIGN KEY fk_screening_movie – det finns ingen film med id 9. Fel 1452]
-- [2026-12-14 21:31:33:576] [23000][1452] Cannot add or update a child row: a foreign key constraint fails (`bio`.`screening`, CONSTRAINT `fk_screening_movie` FOREIGN KEY (`screeningMovieId`) REFERENCES `movie` (`movieId`))

-- Sats 5
INSERT INTO movie_genre VALUES (1, 1);
-- Gissning: [Norrsken is already Drama. Adding it again won't make it MORE dramatic. Duplicate key.]

-- Resultat: [Går inte. PRIMARY KEY (mgMovieId, mgGenreId) – paret (1,1) finns redan. Fel 1062]
-- [2026-12-14 21:36:34:364] [23000][1062] Duplicate entry '1-1' for key 'movie_genre.PRIMARY'

-- Sats 6
DELETE FROM hall WHERE hallId = 3;
-- Gissning: [Delete a hall that still has screenings? People would sit on the floor. FK says no.]

-- Resultat: [Går inte. FOREIGN KEY fk_screening_hall – visning 3 och 6 använder salong 3. Fel 1451]
-- [2026-12-14 21:42:01:710] [23000][1451] Cannot delete or update a parent row: a foreign key constraint fails (`bio`.`screening`, CONSTRAINT `fk_screening_hall` FOREIGN KEY (`screeningHallId`) REFERENCES `hall` (`hallId`))

-- Sats 7
DELETE FROM movie WHERE movieId = 5;
-- Gissning: [Vinterljus has no screenings, so nobody will miss it. Sad, but it should work.]

-- Resultat: [Går igenom. Vinterljus har inga visningar]
-- [2026-12-14 21:46:38:944] 1 row affected in 7 ms

-- Sats 8
INSERT INTO customer (customerName, customerEmail) VALUES (NULL, 'x@example.com');
--  Gissning: [A customer with no name? Even a ghost has a name. NOT NULL will stop it.]

-- Resultat: [Går inte. NOT NULL på customerName. Fel 1048]
-- [2026-12-14 21:50:11:821] [23000][1048] Column 'customerName' cannot be null

-- ======================================================
-- Frågor:

-- Sats 2: vilken åldersgräns fick filmen, och varför?
-- [0. Vi skrev ingen åldersgräns, så MySQL använde DEFAULT 0 från CREATE TABLE movie]

-- Sats 7: vad hände med filmens rad i movie_genre? Vilken rad i skriptet styr det?
-- [Raden (5, 1) togs bort automatiskt. Det styrs av ON DELETE CASCADE i fk_mg_movie (CREATE TABLE movie_genre)]
-- Like a movie poster: when the movie leaves the cinema, the poster comes down too.
-- Nobody wants a poster for a movie that doesn't exist.
-- Well, except Erik, who'd still try to buy a ticket.

-- Varför går det inte att ta bort Norrsken (movieId 1)?
-- [Visning 1 pekar på Norrsken via fk_screening_movie, som inte har CASCADE. Fel 1451]
-- Norrsken can't leave because a screening still needs it. Very loyal. Or very stuck.

-- =================================================
    RUN
-- ==================================================
-- DEL C · Who Sits Where? (JOIN)
-- Follow the lines in the ER diagram. Every line = one JOIN.
--    Simple. Unless you forget one. Then nothing works.
-- ==================================================

-- 1. Programmet (6 rader)
-- Uppgift: Alla visningar med filmtitel, salong, starttid och pris, sorterade efter starttid.
SELECT s.screeningStart, m.movieTitle, h.hallName, s.screeningPrice
FROM screening s
INNER JOIN movie m ON m.movieId = s.screeningMovieId
INNER JOIN hall  h ON h.hallId  = s.screeningHallId
ORDER BY s.screeningStart;

-- 2. Genrer (9 rader)
-- Uppgift: Varje film med sina genrer, sorterat på titel och sedan genre.
SELECT m.movieTitle, g.genreName
FROM movie m
INNER JOIN movie_genre mg ON mg.mgMovieId = m.movieId
INNER JOIN genre g        ON g.genreId    = mg.mgGenreId
ORDER BY m.movieTitle, g.genreName;
-- first i got 8 rows because i forgot to run bio_setup.sql once again before del C.

-- 3. Filmer som inte visas (1 rad)
SELECT m.movieTitle
FROM movie m
LEFT JOIN screening s ON s.screeningMovieId = m.movieId
WHERE s.screeningId IS NULL;

-- 4. Kunder som aldrig bokat (1 rad)
SELECT c.customerName
FROM customer c
LEFT JOIN booking b ON b.bookingCustomerId = c.customerId
WHERE b.bookingId IS NULL;

-- 5. Sålda platser (6 rader)
SELECT s.screeningId, m.movieTitle, s.screeningStart,
       COALESCE(SUM(b.bookingSeats), 0) AS soldSeats
FROM screening s
INNER JOIN movie m  ON m.movieId = s.screeningMovieId
LEFT JOIN booking b ON b.bookingScreeningId = s.screeningId
GROUP BY s.screeningId, m.movieTitle, s.screeningStart
ORDER BY s.screeningStart;
-- COALESCE: Robotkatten has no bookings. Without COALESCE the report says "NULL".
-- The owner reads that as "the cashier forgot".
-- With COALESCE it says 0. Honest and depressing.

-- 6. Kontroll av lagret
-- Uppgift: Stämmer platser minus sålda med screeningSeatsLeft?
SELECT s.screeningId, h.hallSeats,
       COALESCE(SUM(b.bookingSeats), 0)               AS soldSeats,
       h.hallSeats - COALESCE(SUM(b.bookingSeats), 0) AS shouldBeLeft,
       s.screeningSeatsLeft
FROM screening s
INNER JOIN hall h   ON h.hallId = s.screeningHallId
LEFT JOIN booking b ON b.bookingScreeningId = s.screeningId
GROUP BY s.screeningId, h.hallSeats, s.screeningSeatsLeft;
-- Go into every hall. Count how many seats the hall has,
-- subtract the seats that were sold,
-- and check whether the sign is right.

-- 7. Vad har kunderna betalat? (4 rader)
SELECT c.customerName,
       COALESCE(SUM(b.bookingSeats * s.screeningPrice), 0) AS totalPaid
FROM customer c
LEFT JOIN booking b   ON b.bookingCustomerId = c.customerId
LEFT JOIN screening s ON s.screeningId = b.bookingScreeningId
GROUP BY c.customerId, c.customerName
ORDER BY totalPaid DESC;

-- 8. Genrer med antal filmer (5 rader)
SELECT g.genreName, COUNT(mg.mgMovieId) AS movieCount
FROM genre g
LEFT JOIN movie_genre mg ON mg.mgGenreId = g.genreId
GROUP BY g.genreId, g.genreName;

-- Förstå: Fråga A vs Fråga B
-- Fråga A
SELECT m.movieTitle, s.screeningId
FROM movie m
LEFT JOIN screening s ON s.screeningMovieId = m.movieId
WHERE s.screeningPrice > 120;

-- Fråga B
SELECT m.movieTitle, s.screeningId
FROM movie m
LEFT JOIN screening s ON s.screeningMovieId = m.movieId
 AND s.screeningPrice > 120;

-- Varför kommer Vinterljus inte med i A?
-- [WHERE körs EFTER JOIN. Vinterljus har NULL som pris, och NULL > 120 är inte sant, så raden filtreras bort]
-- Varför kommer Lilla draken med i B?
-- [Villkoret står i ON. Det bestämmer bara vilka visningar som matchar.
-- LEFT JOIN behåller ändå alla filmer]


