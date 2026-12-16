-- ==================================================
-- Övning 3 – Triggers och helheten
-- CINEMA LJUSET : The Invisible Staff

-- The cinema installs triggers: invisible helpers that react on their own
-- when someone does INSERT, UPDATE or DELETE. Nobody calls them. They just show up.
-- ==================================================

USE bio;

-- --------------------------------------------------
-- Förberedelse: tabell för prisloggen
-- --------------------------------------------------
CREATE TABLE screening_price_log (
  logId          INT AUTO_INCREMENT PRIMARY KEY,
  logScreeningId INT NOT NULL,
  oldPrice       DECIMAL(6,2),
  newPrice       DECIMAL(6,2),
  changedAt      DATETIME DEFAULT CURRENT_TIMESTAMP
);


-- ==================================================
-- DEL A · Förstå triggers
-- ==================================================

-- --------------------------------------------------
-- A1. OLD och NEW
-- Uppgift: Fyll i vad OLD.bookingSeats och NEW.bookingSeats är i en trigger på booking
--          för varje sats. Skriv "finns inte" där det gäller.
-- OLD = raden före ändringen, NEW = raden efter.
-- --------------------------------------------------


-- Sats 1: INSERT INTO booking (...) VALUES (4, 6, 3);
--    OLD.bookingSeats = [finns inte]   (en ny bokning har ingen gammal rad)
--    NEW.bookingSeats = [3]            (den nya bokningen har 3 platser)

-- Sats 2: UPDATE booking SET bookingSeats = 5 WHERE bookingId = 2;
--    OLD.bookingSeats = [1]            (Eriks bokning hade 1 plats innan)
--    NEW.bookingSeats = [5]            (efter ändringen: 5 platser)

-- Sats 3: DELETE FROM booking WHERE bookingId = 4;
--    OLD.bookingSeats = [2]            (Annas bokning hade 2 platser)
--    NEW.bookingSeats = [finns inte]   (raden är borttagen, ingen ny rad)

-- --------------------------------------------------
-- A2.  Trigger, procedur eller appen?
-- Uppgift: Välj för varje önskemål: trigger (BEFORE/AFTER + händelse), procedur eller appen?
-- --------------------------------------------------
-- a) E-postadresser ska alltid sparas med små bokstäver och utan mellanslag.
--    [Trigger: BEFORE INSERT och BEFORE UPDATE på customer , städar NEW innan raden sparas]
-- b) När en ny visning läggs in ska lediga platser sättas till salongens storlek.
--    [Trigger: BEFORE INSERT på screening]
-- c) Lediga platser ska minska automatiskt när någon bokar.
--    [Trigger: AFTER INSERT på booking , ändrar en annan tabell när bokningen är sparad]
-- d) Kunden ska få ett mejl med sin biljett.
--    [Appen, Databasen kan inte skicka mejl]
-- e) Ingen får sätta ett biljettpris under 50 kr.
--    [Trigger: BEFORE INSERT och BEFORE UPDATE på screening, med SIGNAL.
--     (En CHECK (screeningPrice >= 50) hade också fungerat)]
-- f) Kassan vill kunna boka och betala med ett enda anrop.
--    [Procedur , appen anropar den med CALL]
-- g) Varje prisändring ska sparas med gammalt pris, nytt pris och tid.
--    [Trigger: AFTER UPDATE på screening , skriver OLD och NEW till loggen]


-- --------------------------------------------------
-- A3. Hur många gånger?
-- Uppgift: En AFTER UPDATE-trigger på screening körs FOR EACH ROW.
--          Hur många gånger körs den av varje sats?
-- --------------------------------------------------
-- UPDATE screening SET screeningPrice = screeningPrice + 10 WHERE screeningHallId = 1;
--    [2 gånger : visning 1 och 4 är i salong 1]
-- UPDATE screening SET screeningPrice = screeningPrice + 10;
--    [6 gånger :alla visningar]
-- UPDATE screening SET screeningPrice = 100 WHERE screeningId = 99;
--    [0 gånger : ingen rad ändras, så triggern körs aldrig]

-- FOR EACH ROW: one row, one run. Zero rows, zero run.
-- --------------------------------------------------

-- --------------------------------------------------
-- A4. Vad sparas?
-- Uppgift: Gissa titel och åldersgräns för de två nya filmerna. Skapa triggern,
--          kör satserna och kontrollera. Vad hade hänt om triggern varit AFTER INSERT?
-- --------------------------------------------------

DROP TRIGGER IF EXISTS trg_movie_before_insert;
DELIMITER //
CREATE TRIGGER trg_movie_before_insert
BEFORE INSERT ON movie
FOR EACH ROW
BEGIN
  IF NEW.movieAgeLimit NOT IN (0, 7, 11, 15) THEN
    SET NEW.movieAgeLimit = 15;
  END IF;
  SET NEW.movieTitle = TRIM(NEW.movieTitle);
END //
DELIMITER ;

-- Gissning: [Spökhuset: age 13 isn't allowed, so it becomes 15. Snögubben: no age given, so 0]
INSERT INTO movie (movieTitle, movieMinutes, movieAgeLimit) VALUES (' Spökhuset ', 90, 13);
INSERT INTO movie (movieTitle, movieMinutes) VALUES ('Snögubben', 70);


SELECT movieId, movieTitle, movieAgeLimit FROM movie WHERE movieId > 6;
--    [7 Spökhuset (utan mellanslag) , 15
--    8 Snögubben , 0 (DEFAULT 0, och 0 är tillåtet)]

-- Uppgift: Vad hade hänt om triggern varit AFTER INSERT?
--    [Det går inte att skapa den. I en AFTER-trigger är raden redan sparad,
--     så man får inte ändra NEW. Fel 1362: Updating of NEW row is not allowed in after trigger]

-- BEFORE = fix your hair before the photo. AFTER = the photo is already on Instagram.

-- ==================================================
-- DEL B. BEFORE-triggers som städar och stoppar
-- The BEFORE robots: they check every paper before it goes into the drawer.
-- ==================================================

-- --------------------------------------------------
-- B1. Rena e-postadresser
-- Uppgift: Skriv trg_customer_before_insert som tar bort mellanslag runt namn och e-post
--          och gör e-posten till små bokstäver.
-- --------------------------------------------------
DROP TRIGGER IF EXISTS trg_customer_before_insert;
DELIMITER //
CREATE TRIGGER trg_customer_before_insert
BEFORE INSERT ON customer
FOR EACH ROW
BEGIN
  SET NEW.customerName  = TRIM(NEW.customerName);
  SET NEW.customerEmail = LOWER(TRIM(NEW.customerEmail));
END //
DELIMITER ;

INSERT INTO customer (customerName, customerEmail) VALUES (' Nils Holm ', ' NILS@Mail.SE ');
INSERT INTO customer (customerName, customerEmail) VALUES ('Nils H', 'Nils@mail.se ');
-- [23000][1062] Duplicate entry 'nils@mail.se' for key 'customer.customerEmail'

SELECT * FROM customer;

-- Uppgift: Hur ser Nils rad ut? Vad händer med den andra satsen, och varför är det bra?
--    [Nils rad: 'Nils Holm' och 'nils@mail.se' , inga mellanslag, små bokstäver.
--     Andra satsen ger fel 1062 (UNIQUE), eftersom e-posten också blir 'nils@mail.se'.
--     Det är bra: samma person kan inte registrera sig två gånger bara genom att skriva
--     med stora bokstäver eller ett extra mellanslag]

-- Uppgift: Kör UPDATE … WHERE customerId = 2. Städas adressen? Skriv den trigger som behövs.
UPDATE customer SET customerEmail = ' ERIK@example.COM' WHERE customerId = 2;
SELECT customerEmail FROM customer WHERE customerId = 2;
--    [Nej, ERIK@example.COM sparas som den är. Triggern körs bara vid INSERT, inte UPDATE]

DROP TRIGGER IF EXISTS trg_customer_before_update;
DELIMITER //
CREATE TRIGGER trg_customer_before_update
BEFORE UPDATE ON customer
FOR EACH ROW
BEGIN
  SET NEW.customerName  = TRIM(NEW.customerName);
  SET NEW.customerEmail = LOWER(TRIM(NEW.customerEmail));
END //
DELIMITER ;

UPDATE customer SET customerEmail = ' ERIK@example.COM' WHERE customerId = 2;
SELECT customerEmail FROM customer WHERE customerId = 2;
--    [erik@example.com : nu städas den]

-- One robot for new customers, one for changes. Robots don't multitask. 🤖


-- --------------------------------------------------
-- B2. Lediga platser från salongen
-- Uppgift: Skriv trg_screening_before_insert som sätter NEW.screeningSeatsLeft
--          till salongens hallSeats.
-- --------------------------------------------------
DROP TRIGGER IF EXISTS trg_screening_before_insert;
DELIMITER //
CREATE TRIGGER trg_screening_before_insert
BEFORE INSERT ON screening
FOR EACH ROW
BEGIN
  SET NEW.screeningSeatsLeft = (SELECT hallSeats FROM hall WHERE hallId = NEW.screeningHallId);
END //
DELIMITER ;

INSERT INTO screening (screeningMovieId, screeningHallId, screeningStart, screeningPrice, screeningSeatsLeft)
VALUES (5, 2, '2026-12-21 19:00', 120, 999);
SELECT screeningId, screeningSeatsLeft FROM screening WHERE screeningMovieId = 5;

-- Uppgift: Vad står i screeningSeatsLeft för den nya visningen?
--    [40 : Salong 2 har 40 platser. Appens 999 ignorerades]

-- Uppgift: Varför går det inte att lösa det här med en CHECK?
--    [En CHECK kan bara titta på raden själv, inte läsa från en annan tabell (hall).
--     Och en CHECK kan bara säga ja eller nej , den kan inte ändra värdet]


-- --------------------------------------------------
-- B3. Stoppa för låga priser
-- Uppgift: Skriv trg_screening_before_update som stoppar med SIGNAL och meddelandet
--          "Priset får inte vara under 50 kr" om det nya priset är under 50.
-- --------------------------------------------------

DROP TRIGGER IF EXISTS trg_screening_before_update;
DELIMITER //
CREATE TRIGGER trg_screening_before_update
BEFORE UPDATE ON screening
FOR EACH ROW
BEGIN
  IF NEW.screeningPrice < 50 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Priset får inte vara under 50 kr';
  END IF;
END //
DELIMITER ;

UPDATE screening SET screeningPrice = screeningPrice - 60;
--    [Fel 1644: Priset får inte vara under 50 kr]
-- [45000][1644] Priset får inte vara under 50 kr

SELECT screeningId, screeningPrice FROM screening;

-- Uppgift: Fick de andra visningarna det nya priset?
--    [Nej. Inga priser ändrades , alla är som innan]

-- Uppgift: Vad säger det om hur en trigger och satsen som startade den hänger ihop?
--    [Triggern är en del av satsen. Om triggern stoppar på en rad, ångras hela satsen ,
--     alla rader. Antingen lyckas allt, eller ingenting]

-- ==================================================

-- ==================================================
-- DEL C. AFTER UPDATE loggar prisändringar
-- The AFTER robot: once a price has changed, it writes it down in the log.
-- ==================================================
-- Uppgift: Skriv trg_screening_after_update som lägger in en rad i screening_price_log
--          varje gång priset ändras. Om bara starttiden ändras ska ingenting loggas.
--          Använd <=> så att NULL hanteras rätt.
DROP TRIGGER IF EXISTS trg_screening_after_update;
DELIMITER //
CREATE TRIGGER trg_screening_after_update
AFTER UPDATE ON screening
FOR EACH ROW
BEGIN
  IF NOT (OLD.screeningPrice <=> NEW.screeningPrice) THEN
    INSERT INTO screening_price_log (logScreeningId, oldPrice, newPrice)
    VALUES (NEW.screeningId, OLD.screeningPrice, NEW.screeningPrice);
  END IF;
END //
DELIMITER ;

-- [<=> är "lika med" som också fungerar med NULL. NULL <=> NULL blir sant,
--  medan NULL = NULL blir NULL. Så vi loggar bara när priset verkligen ändrats]

-- Kör en i taget. Gissa först hur många rader loggen har efteråt.
-- Steg 1
UPDATE screening SET screeningPrice = 140 WHERE screeningId = 2;
SELECT COUNT(*) FROM screening_price_log;
--    [1 , priset ändrades 130 → 140]

-- Steg 2
UPDATE screening SET screeningStart = '2026-12-18 18:30' WHERE screeningId = 2;
SELECT COUNT(*) FROM screening_price_log;
--    [1 , bara tiden ändrades, inget loggas]

-- Steg 3
UPDATE screening SET screeningPrice = screeningPrice + 10 WHERE screeningMovieId = 3;
SELECT COUNT(*) FROM screening_price_log;
--    [3 , Lilla draken har två visningar (3 och 5), en rad var]

-- Steg 4
UPDATE screening SET screeningPrice = 100 WHERE screeningId = 3;
SELECT COUNT(*) FROM screening_price_log;
--    [4 , priset ändrades 110 → 100]

-- Steg 5
UPDATE screening SET screeningPrice = 30 WHERE screeningId = 6;
-- [45000][1644] Priset får inte vara under 50 kr

SELECT COUNT(*) FROM screening_price_log;
--    [4 , B3-triggern stoppar (under 50 kr), så inget ändras och inget loggas]

-- Uppgift: Skriv en fråga som visar loggen så att en människa kan läsa den.
SELECT m.movieTitle, s.screeningStart, l.oldPrice, l.newPrice, l.changedAt
FROM screening_price_log l
INNER JOIN screening s ON s.screeningId = l.logScreeningId
INNER JOIN movie m     ON m.movieId     = s.screeningMovieId
ORDER BY l.logId;
-- ==================================================================================

-- ==================================================
-- DEL D.  Lediga platser följer bokningarna
-- New robots on booking: they keep the seat count right, so nobody has to do it by hand.
-- ==================================================

-- Uppgift: Skriv tre triggers på booking.

-- Ny bokning → minska lediga platser
DROP TRIGGER IF EXISTS trg_booking_after_insert;
DELIMITER //
CREATE TRIGGER trg_booking_after_insert
AFTER INSERT ON booking
FOR EACH ROW
BEGIN
  UPDATE screening SET screeningSeatsLeft = screeningSeatsLeft - NEW.bookingSeats
  WHERE screeningId = NEW.bookingScreeningId;
END //
DELIMITER ;

-- Borttagen bokning → lägg tillbaka platserna
DROP TRIGGER IF EXISTS trg_booking_after_delete;
DELIMITER //
CREATE TRIGGER trg_booking_after_delete
AFTER DELETE ON booking
FOR EACH ROW
BEGIN
  UPDATE screening SET screeningSeatsLeft = screeningSeatsLeft + OLD.bookingSeats
  WHERE screeningId = OLD.bookingScreeningId;
END //
DELIMITER ;

-- Ändrad bokning → lägg tillbaka OLD på gamla visningen, dra av NEW på nya
DROP TRIGGER IF EXISTS trg_booking_after_update;
DELIMITER //
CREATE TRIGGER trg_booking_after_update
AFTER UPDATE ON booking
FOR EACH ROW
BEGIN
  UPDATE screening SET screeningSeatsLeft = screeningSeatsLeft + OLD.bookingSeats
  WHERE screeningId = OLD.bookingScreeningId;

  UPDATE screening SET screeningSeatsLeft = screeningSeatsLeft - NEW.bookingSeats
  WHERE screeningId = NEW.bookingScreeningId;
END //
DELIMITER ;
-- -----------------------
-- Testa. Lediga platser för visning 5 och 6 efter varje steg (start: 5 = 30, 6 = 12).
INSERT INTO booking (bookingCustomerId, bookingScreeningId, bookingSeats) VALUES (4, 6, 3);
SET @b = LAST_INSERT_ID();
SELECT screeningId, screeningSeatsLeft FROM screening WHERE screeningId IN (5, 6);
--    [5: 30, 6: 9]

UPDATE booking SET bookingSeats = 5 WHERE bookingId = @b;
SELECT screeningId, screeningSeatsLeft FROM screening WHERE screeningId IN (5, 6);
--    [5: 30, 6: 7]   (+3 tillbaka, −5 igen)

UPDATE booking SET bookingScreeningId = 5 WHERE bookingId = @b;
SELECT screeningId, screeningSeatsLeft FROM screening WHERE screeningId IN (5, 6);
--    [5: 25, 6: 12]  (5 platser flyttade från visning 6 till 5)

DELETE FROM booking WHERE bookingId = @b;
SELECT screeningId, screeningSeatsLeft FROM screening WHERE screeningId IN (5, 6);
--    [5: 30, 6: 12]  (tillbaka till start)

-- Uppgift: Visning 3 har 2 lediga platser. Boka 3. Vilket fel, från vilken tabell? Hamnade bokningen i booking?
INSERT INTO booking (bookingCustomerId, bookingScreeningId, bookingSeats) VALUES (2, 3, 3);
-- [HY000][3819] Check constraint 'chk_seats_left' is violated.
--    [Fel 3819: chk_seats_left – från tabellen screening (triggern försökte sätta −1).

--     Nej, bokningen sparades inte. Triggern är en del av satsen, så hela INSERT ångrades]

-- Uppgift: Kollegans trigger med UPDATE booking i en AFTER INSERT-trigger. Vilket fel? Hur borde det lösas?
DROP TRIGGER IF EXISTS trg_booking_after_insert_date;
DELIMITER //
CREATE TRIGGER trg_booking_after_insert_date
AFTER INSERT ON booking
FOR EACH ROW
BEGIN
  UPDATE booking SET bookingCreatedAt = NOW() WHERE bookingId = NEW.bookingId;
END //
DELIMITER ;

INSERT INTO booking (bookingCustomerId, bookingScreeningId, bookingSeats) VALUES (4, 5, 1);
-- [HY000][1442] Can't update table 'booking' in stored function/trigger because it is already used by statement which invoked this stored function/trigger.

--    [Fel 1442: Can't update table 'booking' because it is
--     already used by statement which invoked this trigger.
--     En trigger får inte ändra sin egen tabell.
--     Lösning: BEFORE INSERT med SET NEW.bookingCreatedAt = NOW();  eller bara använda
--     DEFAULT CURRENT_TIMESTAMP som kolumnen redan har]

DROP TRIGGER IF EXISTS trg_booking_after_insert_date;

-- A robot that tries to edit the paper it's standing on. MySQL said no. 🙃

-- ==================================================
-- DEL E. Bygg ut ER-diagrammet: recensioner
-- Customers can now rate movies.
-- ==================================================

-- Rita: ny tabell review mellan customer och movie
--   review: reviewCustomerId (PK, FK), reviewMovieId (PK, FK), reviewStars, reviewText
--   customer 1 ── N review N ── 1 movie

-- 1. Uppgift: Vilket samband löser den nya tabellen?
--    [Kund – Film, N:M. En kund kan recensera många filmer, en film kan få många recensioner]
-- 2. Uppgift: Vilken primärnyckel gör att en kund bara kan recensera en film en gång?
--    [Sammansatt PK (reviewCustomerId, reviewMovieId)]
-- 3. Uppgift: Vilket krav går att lösa med constraints, och vilket behöver en trigger?
--    [Betyg 1–5: CHECK. En gång per film: PK.
-- "Bara filmer man bokat": trigger, den måste titta i andra tabeller (booking och screening), och det kan inte en CHECK]

CREATE TABLE review (
  reviewCustomerId INT NOT NULL,
  reviewMovieId    INT NOT NULL,
  reviewStars      INT NOT NULL,
  reviewText       VARCHAR(255),
  PRIMARY KEY (reviewCustomerId, reviewMovieId),
  CONSTRAINT fk_review_customer FOREIGN KEY (reviewCustomerId) REFERENCES customer(customerId),
  CONSTRAINT fk_review_movie    FOREIGN KEY (reviewMovieId)    REFERENCES movie(movieId),
  CONSTRAINT chk_review_stars   CHECK (reviewStars BETWEEN 1 AND 5)
);

DROP TRIGGER IF EXISTS trg_review_before_insert;
DELIMITER //
CREATE TRIGGER trg_review_before_insert
BEFORE INSERT ON review
FOR EACH ROW
BEGIN
  IF NOT EXISTS (
    SELECT 1
    FROM booking b
    INNER JOIN screening s ON s.screeningId = b.bookingScreeningId
    WHERE b.bookingCustomerId = NEW.reviewCustomerId
      AND s.screeningMovieId  = NEW.reviewMovieId
  ) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Kunden har inte bokat den här filmen';
  END IF;
END //
DELIMITER ;

-- Testa:
INSERT INTO review (reviewCustomerId, reviewMovieId, reviewStars, reviewText) VALUES (1, 1, 5, 'Magisk!');
INSERT INTO review (reviewCustomerId, reviewMovieId, reviewStars) VALUES (2, 1, 3);
INSERT INTO review (reviewCustomerId, reviewMovieId, reviewStars) VALUES (3, 3, 4);
INSERT INTO review (reviewCustomerId, reviewMovieId, reviewStars) VALUES (1, 3, 2);
INSERT INTO review (reviewCustomerId, reviewMovieId, reviewStars) VALUES (2, 2, 4);
--    [Alla fem går igenom]

INSERT INTO review (reviewCustomerId, reviewMovieId, reviewStars) VALUES (1, 6, 4);
--    [Fel 1644: Kunden har inte bokat den här filmen – triggern. Anna har inte bokat Robotkatten]
-- [2026-12-16 16:41:20:323] [45000][1644] Kunden har inte bokat den här filmen

INSERT INTO review (reviewCustomerId, reviewMovieId, reviewStars) VALUES (1, 1, 4);
--    [Fel 1062: Duplicate entry – PK. Anna har redan recenserat Norrsken]
-- [2026-12-16 16:42:03:371] [23000][1062] Duplicate entry '1-1' for key 'review.PRIMARY'

INSERT INTO review (reviewCustomerId, reviewMovieId, reviewStars) VALUES (1, 4, 6);
--    [Fel 3819: chk_review_stars – betyget måste vara 1–5]
    -- [2026-12-16 16:42:27:294] [HY000][3819] Check constraint 'chk_review_stars' is violated.



    -- Uppgift: Topplista – alla filmer, antal recensioner och snittbetyg med en decimal, bäst först.
SELECT m.movieTitle,
       COUNT(r.reviewMovieId)       AS antalRecensioner,
       ROUND(AVG(r.reviewStars), 1) AS snittbetyg
FROM movie m
LEFT JOIN review r ON r.reviewMovieId = m.movieId
GROUP BY m.movieId, m.movieTitle
ORDER BY snittbetyg DESC, m.movieTitle;
--    [Kaffe och kaos 1 – 4.0, Norrsken 2 – 4.0, Lilla draken 2 – 3.0,
--     sedan Robotkatten, Sista tåget, Vinterljus med 0 och NULL]
