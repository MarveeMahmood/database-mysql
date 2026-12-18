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
-- A2. Är viewn en kopia?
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
-- DEL B. Skriv views med JOIN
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


-- ==================================================
-- DEL C. Ändra data genom en view
-- Can you move furniture through a window? Sometimes.
-- ==================================================
DROP VIEW IF EXISTS v_cheap;
CREATE VIEW v_cheap AS
SELECT screeningId, screeningPrice
FROM screening
WHERE screeningPrice < 120;

-- Steg 1
SELECT * FROM v_cheap;
--    [3 rader: visning 3 (100), 5 (100) och 6 (90)]

-- Steg 2
UPDATE v_cheap SET screeningPrice = 95 WHERE screeningId = 6;
SELECT * FROM screening WHERE screeningId = 6;
--    [Priset är 95 i tabellen screening]

-- Steg 3
UPDATE v_cheap SET screeningPrice = 200 WHERE screeningId = 3;
SELECT * FROM v_cheap;
--    [Visning 3 är borta från viewn]

-- Uppgift: Ändrades tabellen screening i steg 2, eller bara viewn?
--    [Tabellen. Viewn har ingen egen data, så en UPDATE genom viewn ändrar tabellen]

-- Uppgift: Vart tog visning 3 vägen i steg 3? Varför kan det vara ett problem?
--    [Den finns kvar i screening, men 200 är inte under 120, så den syns inte längre i viewn.
--     Problemet är att man kan ändra en rad så att den "försvinner" ur viewn man jobbar med.
--     Det är förvirrande, och viewn skyddar inte sina egna regler]

-- Kört bio_setup.sql igen, och skapat om v_cheap med WITH CHECK OPTION:
CREATE OR REPLACE VIEW v_cheap AS
SELECT screeningId, screeningPrice
FROM screening
WHERE screeningPrice < 120
WITH CHECK OPTION;

-- Uppgift: Kör steg 3 igen. Vilket fel får du nu?
UPDATE v_cheap SET screeningPrice = 200 WHERE screeningId = 3;
-- [2026-12-18 02:22:28:362] [HY000][1369] CHECK OPTION failed 'bio.v_cheap'
--    [Fel 1369: CHECK OPTION failed 'bio.v_cheap'. Det nya priset passar inte viewns WHERE]

-- Uppgift: Prova att sätta 110. Går det igenom? Varför?
UPDATE v_cheap SET screeningPrice = 110 WHERE screeningId = 3;
--    [Ja. 110 är fortfarande under 120, så raden stannar kvar i viewn]

-- WITH CHECK OPTION: you can change things, but only if they still fit through the window.

-- Skapade om de fyra views från Del B (bio_setup tog bort dem), och provat:

-- A
UPDATE v_customer_summary SET customerBalance = 0 WHERE customerId = 1;
-- [2026-12-18 02:26:51:682] [HY000][1288] The target table v_customer_summary of the UPDATE is not updatable
--    [Fel 1288: The target table v_customer_summary of the UPDATE is not updatable.

--     Viewn har GROUP BY och SUM/COUNT. En rad i viewn är byggd av många rader i tabellerna,
--     så MySQL vet inte vilken rad den ska ändra]

-- B
UPDATE v_booking_details SET bookingSeats = 3 WHERE bookingId = 2;
SELECT screeningSeatsLeft FROM screening WHERE screeningId = 2;
--    [Det går igenom. Men visning 2 har fortfarande 39 lediga platser, fast Erik nu har 3 platser
--     (borde vara 37). Att ändra genom en view ändrar bara kolumnen , den följer inte våra
--     regler för bokningar. Bättre att ändra bokningar via en procedur]

-- ==================================================

-- DEL D. Views tillsammans med procedurer och transaktioner
-- Körde bio_setup.sql och skapade om de fyra views från Del B.
-- ==================================================
DROP PROCEDURE IF EXISTS customer_report;
DELIMITER //
CREATE PROCEDURE customer_report(IN p_customerId INT)
BEGIN
  SELECT movieTitle, screeningStart, bookingSeats, total
  FROM v_booking_details
  WHERE customerId = p_customerId
  ORDER BY screeningStart;
END //
DELIMITER ;

CALL customer_report(2);
--    [Kaffe och kaos  2026-12-18 18:00  1 plats   130
--     Norrsken        2026-12-18 19:00  3 platser 450]

-- The procedure just looks through the window. No JOINs needed.

-- --------------------------------------------------

-- D2. Viewn följer med transaktionen
-- Uppgift: Johan bokar 3 platser på Robotkatten (visning 6, 90 kr) i en transaktion.
--          Gissa vad v_customer_summary och v_occupancy visar efteråt.
-- --------------------------------------------------
-- Gissning: [Johan finally books something: 3 seats, 270 kr. Robotkatten gets 25 % full. Big night.]
START TRANSACTION;
INSERT INTO booking (bookingCustomerId, bookingScreeningId, bookingSeats) VALUES (4, 6, 3);
UPDATE screening SET screeningSeatsLeft = screeningSeatsLeft - 3 WHERE screeningId = 6;
UPDATE customer  SET customerBalance = customerBalance - 3 * 90 WHERE customerId = 4;
COMMIT;

SELECT * FROM v_customer_summary WHERE customerId = 4;
--    [Johan: 1 bokning, 3 platser, totalt 270, saldo 30]
SELECT * FROM v_occupancy WHERE screeningId = 6;
--    [Visning 6: 12 platser, 3 sålda, 25.0 %]

-- Uppgift: Gör samma sak igen, men avsluta med ROLLBACK. Läs från views före och efter ROLLBACK.
-- (Körde bio_setup.sql och skapade om views först, så att Johan har 300 kr igen)
START TRANSACTION;
INSERT INTO booking (bookingCustomerId, bookingScreeningId, bookingSeats) VALUES (4, 6, 3);
UPDATE screening SET screeningSeatsLeft = screeningSeatsLeft - 3 WHERE screeningId = 6;
UPDATE customer  SET customerBalance = customerBalance - 3 * 90 WHERE customerId = 4;

SELECT * FROM v_customer_summary WHERE customerId = 4;   -- före ROLLBACK
SELECT * FROM v_occupancy WHERE screeningId = 6;
--    [Före: Johan 1 bokning, 270 kr, saldo 30. Visning 6: 3 sålda, 25.0 %]

ROLLBACK;

SELECT * FROM v_customer_summary WHERE customerId = 4;   -- efter ROLLBACK
SELECT * FROM v_occupancy WHERE screeningId = 6;
--    [Efter: Johan 0 bokningar, 0 kr, saldo 300. Visning 6: 0 sålda, 0.0 %]

-- Uppgift: Vad ser du?
--    [Viewn visar alltid tabellerna just nu. Inne i min transaktion ser jag bokningen,
--     och efter ROLLBACK är den borta även i viewn. Viewn har ingen egen data]

-- ==================================================
-- DEL E. När tabellen ändras
-- ==================================================
ALTER TABLE hall RENAME COLUMN hallName TO hallTitle;
SELECT * FROM v_program;
-- [2026-12-18 03:00:15:805] [HY000][1356] View 'bio.v_program' references invalid table(s) or column(s) or function(s) or definer/invoker of view lack rights to use them
--    [Fel 1356: View 'bio.v_program' references invalid table(s) or column(s)...

--     Viewn letar efter hallName, som inte finns längre]

SELECT * FROM v_occupancy;
--    [Fungerar! v_occupancy använder bara hallSeats, inte hallName]

-- Uppgift: Varför är det skillnad?
--    [En view sparar bara sin SELECT-text. Den går sönder bara om den använder
--     kolumnen som bytte namn]

ALTER TABLE hall RENAME COLUMN hallTitle TO hallName;
SELECT * FROM v_program;
--    [Ja, viewn fungerar igen]

-- Uppgift: Hur kan teamet upptäcka sådana fel innan de når produktion?
--    [Spara alla views i git och testa dem efter varje ändring av tabellerna,
--     t.ex. genom att köra SELECT mot alla views i en testmiljö först]


-- ==================================================
-- DEL F. Diskutera
-- ==================================================
-- 1. Vad är skillnaden mellan en view, en stored procedure och en tabell? När väljer du vilken?
--    [Tabell: sparar data. View: en sparad SELECT, används för att läsa och för rapporter.
--     Procedur: ett sparat jobb med logik som kan ändra data, t.ex. en bokning]

-- 2. Varför är v_booking_details bekvämare för en Node-utvecklare än fyra JOIN i koden?
--    [Kortare och enklare kod, färre fel. Om tabellerna ändras rättar man bara viewn]

-- 3. Blir en fråga snabbare av att den ligger i en view?
--    [Nej. Viewn kör samma SELECT varje gång. Det är index som gör frågor snabbare]

-- 4. Rapportverktyget ska se intäkter men aldrig e-post eller saldo. Hur hjälper en view?
--    [Man gör en view med bara intäkterna, utan e-post och saldo, och ger verktyget
--     rätt att läsa viewn men inte tabellerna]