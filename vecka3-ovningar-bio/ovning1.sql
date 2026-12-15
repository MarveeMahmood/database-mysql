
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

-- ==================================================

-- DEL D · The Rewind Button (förstå transaktioner)
-- Skript 1
START TRANSACTION;
UPDATE customer SET customerBalance = customerBalance - 100 WHERE customerId = 1;
UPDATE customer SET customerBalance = customerBalance + 100 WHERE customerId = 3;
ROLLBACK;
SELECT customerName, customerBalance FROM customer WHERE customerId IN (1, 3);

-- Gissning: [ROLLBACK = the undo button. Nothing changes. Sara stays broke.]
-- [2026-12-15 00:46:00:020] 2 rows retrieved starting from 1 in 315 ms (execution: 3 ms, fetching: 312 ms)

-- Skript 2
START TRANSACTION;
UPDATE customer SET customerBalance = customerBalance - 300 WHERE customerId = 2;
UPDATE customer SET customerBalance = customerBalance + 300 WHERE customerId = 3;
COMMIT;
SELECT customerName, customerBalance FROM customer WHERE customerId IN (2, 3);

-- Gissning: [Erik can't go to -100, so it fails…
-- [2026-12-15 00:50:17:007] [HY000][3819] Check constraint 'chk_balance' is violated.

-- [Första UPDATE ger fel 3819 (chk_balance, Erik skulle få -100). Bara den satsen stoppas.
--  Andra UPDATE lyckas och COMMIT sparar den. Erik 200, Sara 300.
--  Totalt före: 1000 kr. Efter: 1300 kr. 300 kr skapades ur tomma luften!]

-- Skript 3
START TRANSACTION;
UPDATE screening SET screeningPrice = 200 WHERE screeningId = 1;
SAVEPOINT pris;
UPDATE screening SET screeningPrice = 50 WHERE screeningId = 2;
ROLLBACK TO SAVEPOINT pris;
UPDATE screening SET screeningPrice = 120 WHERE screeningId = 3;
COMMIT;
SELECT screeningId, screeningPrice FROM screening WHERE screeningId <= 3;

-- Gissning: [Back to the checkpoint – the 50 kr deal is undone.
-- Cheap tickets were a dream.]

-- Skript 4
START TRANSACTION;
UPDATE customer SET customerBalance = 0 WHERE customerId = 4;
CREATE TABLE note (noteId INT PRIMARY KEY);
ROLLBACK;
SELECT customerName, customerBalance FROM customer WHERE customerId = 4;

-- Gissning: [CREATE TABLE secretly saves everything. ROLLBACK shows up too late to the party.
--  CREATE TABLE gör en implicit COMMIT, så UPDATE sparades innan. ROLLBACK har inget att ångra]

-- Skript 5
START TRANSACTION;
UPDATE customer SET customerBalance = customerBalance - 150 WHERE customerId = 1;
UPDATE customer SET customerBalance = customerBalance + 150 WHERE customerId = 9;
COMMIT;
SELECT SUM(customerBalance) FROM customer;

-- Gissning: [Summan blir 850. Kund 9 finns inte, så andra UPDATE ändrade 0 rader – inget fel.
-- Anna förlorade 150 kr som inte kom fram någonstans.
-- Jag kunde ha tittat på "0 rows affected" efter andra UPDATE.
-- Jag kunde också ha jämfört SUM(customerBalance) före och efter.
-- Om något inte stämmer kunde jag ha kört ROLLBACK i stället för COMMIT.
-- always check before COMMIT, because after COMMIT you can't go back.
-- but before commit we can still go back i.e ROLLBACK.

-- | Skript | Det som hände                                   |
-- |   1    | [Anna 500, Sara 0 – allt ångrat]                 |
-- |   2    | [Fel 3819, men Sara fick 300 – pengar skapades]  |
-- |   3    | [1: 200, 2: 130, 3: 120]                         |
-- |   4    | [Johan 0, tabellen note finns – implicit commit] |
-- |   5    | [Summa 850 – 150 kr försvann]                    |


-- ==================================================
-- DEL E The Ticket Machine (skriv transaktioner)
-- En bokning = 3 steg som lyckas eller misslyckas TILLSAMMANS:
-- 1) INSERT i booking  2) minska screeningSeatsLeft  3) dra pengar från kunden
-- ==================================================

-- 1. Johan bokar 2 platser på visning 3 (100 kr)
START TRANSACTION;
INSERT INTO booking (bookingCustomerId, bookingScreeningId, bookingSeats) VALUES (4, 3, 2);
UPDATE screening SET screeningSeatsLeft = screeningSeatsLeft - 2 WHERE screeningId = 3;
UPDATE customer  SET customerBalance = customerBalance - 2 * 100 WHERE customerId = 4;
COMMIT;

-- Kontroll
SELECT c.customerName, m.movieTitle, b.bookingSeats, s.screeningSeatsLeft
FROM booking b
INNER JOIN customer c  ON c.customerId  = b.bookingCustomerId
INNER JOIN screening s ON s.screeningId = b.bookingScreeningId
INNER JOIN movie m     ON m.movieId     = s.screeningMovieId
WHERE b.bookingScreeningId = 3;

-- [Sara 4, Anna 6, Johan 2. Lediga platser: 0. Johan har nu 100 kr]
-- Johan finally booked something. Two seats. For himself and his ego.


-- 2. Erik kommer för sent
START TRANSACTION;
INSERT INTO booking (bookingCustomerId, bookingScreeningId, bookingSeats) VALUES (2, 3, 1);
UPDATE screening SET screeningSeatsLeft = screeningSeatsLeft - 1 WHERE screeningId = 3;
-- [Fel 3819: chk_seats_left – 0 - 1 = -1 är inte tillåtet]
SELECT * FROM booking;
-- [Ja, Eriks bokning syns! Den är inte sparad, men den finns i MIN pågående transaktion]
ROLLBACK;
SELECT * FROM booking WHERE bookingCustomerId = 2;

-- [Bara Eriks två gamla bokningar. Den nya är borta]
-- Erik is late. Again. The database said no before the bouncer even had to.


-- 3. Sara har inga pengar
START TRANSACTION;
INSERT INTO booking (bookingCustomerId, bookingScreeningId, bookingSeats) VALUES (3, 6, 1);
UPDATE screening SET screeningSeatsLeft = screeningSeatsLeft - 1 WHERE screeningId = 6;
UPDATE customer  SET customerBalance = customerBalance - 90 WHERE customerId = 3;
-- [Steg 3 misslyckas: fel 3819, chk_balance – 0 - 90 = -90]
ROLLBACK;

-- Spelar ordningen någon roll?
-- [Nej, inte för resultatet. ROLLBACK ångrar alla steg ändå.
-- Men det är smart att lägga det som oftast misslyckas först – då gör man mindre jobb i onödan]


-- 4. Anna ger 150 kr till Sara
SELECT SUM(customerBalance) FROM customer;
-- [800 (efter E1). Med ny bio_setup: 1000]

START TRANSACTION;
SELECT customerBalance FROM customer WHERE customerId = 1 FOR UPDATE; -- occupied sign
-- [500 – och nu är Annas rad låst för andra]
UPDATE customer SET customerBalance = customerBalance - 150 WHERE customerId = 1;
UPDATE customer SET customerBalance = customerBalance + 150 WHERE customerId = 3;
COMMIT;
SELECT SUM(customerBalance) FROM customer;

-- [Samma summa som före. Pengar flyttas, de skapas inte och försvinner inte.
--  Det kan inte vara en constraint, för CHECK kollar bara EN rad åt gången.
-- CHECK is a guard who checks each wallet one by one: "No negative money? OK, next." He never counts the whole cinema's money. That job is ours
--  Summan gäller hela tabellen, så det är vi och vår kod och transaktionen som måste hålla regeln]

-- Anna gives Sara 150 kr. Sara can finally afford… one ticket and half a popcorn.

-- ==================================================
-- 📓 DEL F · Diskutera
-- ==================================================
-- 1. Vilka bokstäver i ACID använde du i del E?
--   [A – Atomicity: E2 och E3, ROLLBACK ångrade alla tre stegen.
--    C – Consistency: CHECK-reglerna (inga minusplatser, inget minussaldo) stoppade felaktig data.
--    I – Isolation: E4, FOR UPDATE låste Annas rad.
--    D – Durability: E1, efter COMMIT är bokningen sparad, även om servern startar om]
    -- It happened when Johan booked and you pressed COMMIT, the booking was saved for good. Even if the computer crashes or MySQL restarts, Johan's booking is still there.
    -- [Johan's ticket survives anything. A power cut, a crash, Erik crying.]

-- 2. Två kunder bokar de två sista platserna exakt samtidigt. Varför blir det inte minus?
--   [UPDATE låser raden, så kund 2 får vänta tills kund 1 är klar. [we did this in the exercise where there were two sessions at the same time in a bank]
--    Sen skulle kund 2 få -2, och CHECK chk_seats_left stoppar det]
-- UPDATE = sitting down in the seat. FOR UPDATE = putting your jacket on the seat first, so nobody takes it while you buy popcorn.

-- 3. Vad måste en app göra när en sats i en transaktion ger fel?
--   [Fånga felet och köra ROLLBACK – inte COMMIT. MySQL stoppar bara satsen som gick fel,
--    inte hela transaktionen. Det var därför pengar skapades i skript 2]

-- 4. Varför är customerBalance och screeningPrice DECIMAL och inte FLOAT?
--   [DECIMAL sparar exakta värden. FLOAT avrundar (t.ex. 0.1 + 0.2 blir inte exakt 0.3).
--    För pengar måste det stämma på öret]


-- =============================================================================
-- EXTRA UTMANING
-- Anna bokar 2 x Norrsken (150 kr) och 2 x Sista tåget (160 kr). Pengarna räcker inte till båda.
-- ==================================================

START TRANSACTION;
-- Norrsken
INSERT INTO booking (bookingCustomerId, bookingScreeningId, bookingSeats) VALUES (1, 1, 2);
UPDATE screening SET screeningSeatsLeft = screeningSeatsLeft - 2 WHERE screeningId = 1;
UPDATE customer  SET customerBalance = customerBalance - 2 * 150 WHERE customerId = 1;
SAVEPOINT efter_norrsken;
-- Sista tåget
INSERT INTO booking (bookingCustomerId, bookingScreeningId, bookingSeats) VALUES (1, 4, 2);
UPDATE screening SET screeningSeatsLeft = screeningSeatsLeft - 2 WHERE screeningId = 4;
UPDATE customer  SET customerBalance = customerBalance - 2 * 160 WHERE customerId = 1;

-- [Fel 3819: Anna har 200 kr, 320 kr behövs]
-- [2026-12-15 10:33:13:685] [HY000][3819] Check constraint 'chk_balance' is violated.
ROLLBACK TO SAVEPOINT efter_norrsken;
COMMIT;

SELECT customerBalance FROM customer WHERE customerId = 1;
SELECT screeningId, screeningSeatsLeft FROM screening WHERE screeningId IN (1, 4);

-- [Anna har 200 kr kvar. Visning 1: 73 lediga. Visning 4: 78 lediga (oförändrad)]

-- ==============================================================================
