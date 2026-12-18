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
