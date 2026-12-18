-- ==================================================
-- Övning 4 : Views
-- CINEMA LJUSET ,  The Windows
-- Databas: bio

-- A view is a window into the cinema. It stores nothing itself,
-- it just shows what's in the tables right now.
-- ==================================================

USE bio;

-- ==================================================
-- DEL A. Förstå views
-- ==================================================

-- --------------------------------------------------
-- A1. Vad visar viewn?
-- --------------------------------------------------
DROP VIEW IF EXISTS v_mystery;

CREATE VIEW v_mystery AS
SELECT m.movieTitle, COUNT(s.screeningId) AS antal
FROM movie m
LEFT JOIN screening s ON s.screeningMovieId = m.movieId
GROUP BY m.movieId, m.movieTitle;

SELECT * FROM v_mystery ORDER BY antal DESC, movieTitle;

-- 1. Uppgift: Beskriv med en mening vad viewn visar och ge den ett bättre namn.
--    [Den visar hur många visningar varje film har. Bättre namn: v_screenings_per_movie]

-- 2. Uppgift: Gissa hur många rader du får, och vilken film som hamnar först och sist.
--    Gissning: [Six movies, so six rows. Lilla draken has two screenings, so it wins. Vinterljus has none. Poor Vinterljus.]
--    [6 rader. Först: Lilla draken (2). Sist: Vinterljus (0).
--     Däremellan Kaffe och kaos, Norrsken, Robotkatten och Sista tåget med 1 var, i bokstavsordning]

-- 3. Uppgift: Varför står det COUNT(s.screeningId) och inte COUNT(*)?
--    [COUNT(s.screeningId) räknar bara rader där det finns en visning.
--     Vinterljus har ingen visning, så LEFT JOIN ger NULL och den får 0.
--     COUNT(*) räknar alla rader, även NULL-raden, så Vinterljus hade fått 1]

-- COUNT(*) counts the empty chair too. COUNT(screeningId) only counts people actually sitting in it.

-- --------------------------------------------------
-- A2 · Är viewn en kopia?
-- --------------------------------------------------
DROP VIEW IF EXISTS v_rich_customers;

CREATE VIEW v_rich_customers AS
SELECT customerName, customerBalance
FROM customer
WHERE customerBalance >= 300;

SELECT * FROM v_rich_customers;   -- 1
--    Gissning: [Anna has 500, Johan 300. Erik and Sara don't make the cut.]
--    [Anna Svensson 500, Johan Berg 300]

UPDATE customer SET customerBalance = 350 WHERE customerId = 2;

SELECT * FROM v_rich_customers;   -- 2
--    [Anna Svensson 500, Erik Johansson 350, Johan Berg 300]

-- Uppgift: Vad säger det om var datan i en view finns?
--    [Datan finns bara i tabellen. Viewn är ingen kopia, den kör sin SELECT varje gång.
--     Så när Eriks saldo ändras i customer syns det direkt i viewn]

-- Uppgift: Sätt tillbaka Eriks saldo till 200 innan du går vidare.
UPDATE customer SET customerBalance = 200 WHERE customerId = 2;
SELECT * FROM v_rich_customers;
-- Erik got rich for exactly one SELECT. Enjoy it while it lasts, Erik.

-- ==================================================
-- DEL B · Skriv views med JOIN
-- Four new windows. Build them once, look through them forever.
-- ==================================================

-- v_program (3 tabeller: screening → movie, screening → hall)
DROP VIEW IF EXISTS v_program;
CREATE VIEW v_program AS
SELECT s.screeningId, m.movieTitle, h.hallName,
       s.screeningStart, s.screeningPrice, s.screeningSeatsLeft
FROM screening s
INNER JOIN movie m ON m.movieId = s.screeningMovieId
INNER JOIN hall  h ON h.hallId  = s.screeningHallId;

-- v_booking_details (4 tabeller: booking → customer, booking → screening → movie)
DROP VIEW IF EXISTS v_booking_details;
CREATE VIEW v_booking_details AS
SELECT b.bookingId, c.customerId, c.customerName, m.movieTitle,
       s.screeningStart, b.bookingSeats,
       b.bookingSeats * s.screeningPrice AS total
FROM booking b
INNER JOIN customer c  ON c.customerId  = b.bookingCustomerId
INNER JOIN screening s ON s.screeningId = b.bookingScreeningId
INNER JOIN movie m     ON m.movieId     = s.screeningMovieId;

-- v_customer_summary (3 tabeller: customer → booking → screening). Alla kunder, även Johan.
DROP VIEW IF EXISTS v_customer_summary;
CREATE VIEW v_customer_summary AS
SELECT c.customerId, c.customerName,
       COUNT(b.bookingId)                                  AS bookingCount,
       COALESCE(SUM(b.bookingSeats), 0)                    AS seatCount,
       COALESCE(SUM(b.bookingSeats * s.screeningPrice), 0) AS totalPaid,
       c.customerBalance
FROM customer c
LEFT JOIN booking b   ON b.bookingCustomerId = c.customerId
LEFT JOIN screening s ON s.screeningId       = b.bookingScreeningId
GROUP BY c.customerId, c.customerName, c.customerBalance;

-- v_occupancy (3 tabeller: screening → movie, screening → hall)
DROP VIEW IF EXISTS v_occupancy;
CREATE VIEW v_occupancy AS
SELECT s.screeningId, m.movieTitle, s.screeningStart, h.hallSeats,
       h.hallSeats - s.screeningSeatsLeft                         AS sold,
       ROUND((h.hallSeats - s.screeningSeatsLeft) * 100 / h.hallSeats, 1) AS percentFull
FROM screening s
INNER JOIN movie m ON m.movieId = s.screeningMovieId
INNER JOIN hall  h ON h.hallId  = s.screeningHallId;

-- Använd views i stället för att skriva JOIN igen:

-- 1. Uppgift: Visa programmet för den 19 december med v_program. Vilka två filmer går den dagen?
SELECT * FROM v_program WHERE DATE(screeningStart) = '2026-12-19' ORDER BY screeningStart;
--    [Lilla draken 13:00 och Sista tåget 21:00]

-- 2. Uppgift: Visa alla bokningar för Anna med v_booking_details. Hur många rader och vilken totalsumma?
SELECT * FROM v_booking_details WHERE customerId = 1;
SELECT SUM(total) FROM v_booking_details WHERE customerId = 1;
--    [3 rader, totalt 1220 kr]

-- 3. Uppgift: Visa kunderna i v_customer_summary som har betalat mer än 1000 kr, störst först.
SELECT * FROM v_customer_summary WHERE totalPaid > 1000 ORDER BY totalPaid DESC;
--    [Sara 1400, Anna 1220]

-- 4. Uppgift: Vilken visning är fullast enligt v_occupancy, och hur många procent?
SELECT * FROM v_occupancy ORDER BY percentFull DESC;
--    [Visning 3, Lilla draken: 10 av 12 platser sålda = 83.3 %]

-- 5. Uppgift: Vilka JOIN i v_customer_summary måste vara LEFT för att Johan ska synas med 0?
--    [Båda. LEFT JOIN booking behåller Johan fast han inte har bokningar.
--     LEFT JOIN screening behövs också, annars försvinner hans rad igen
--     eftersom det inte finns någon visning att matcha]

-- Johan has zero bookings and still gets his own row. Participation trophy.


