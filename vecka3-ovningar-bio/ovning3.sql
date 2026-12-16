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




    