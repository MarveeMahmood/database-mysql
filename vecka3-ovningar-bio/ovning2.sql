-- ==================================================
-- 🎬 CINEMA LJUSET : Hiring the Staff
-- Övning 2 – Stored procedures


-- The cinema is tired of the app sending long SQL all day.
-- So we hire staff who live INSIDE the database. The app just calls their name.
-- ==================================================

-- DEL A1. Förstå: läs och rätta
USE bio;

-- ==================================================

-- 1. Mystery Mike – vad gör proceduren?
-- Mike counts something. He won't say what. He just stares at the bookings.

DROP PROCEDURE IF EXISTS mystery;
DELIMITER //
CREATE PROCEDURE mystery(IN p_movieId INT, OUT p_result INT)
BEGIN
  SELECT SUM(b.bookingSeats) INTO p_result
  FROM screening s
  INNER JOIN booking b ON b.bookingScreeningId = s.screeningId
  WHERE s.screeningMovieId = p_movieId;
END //
DELIMITER ;

-- 1. Uppgift: Beskriv med en mening vad proceduren räknar ut. Ge den ett bättre namn.
--  [Den räknar hur många platser som är bokade totalt för en film, på alla dess visningar.
--  Bättre namn: movie_seats_sold]

-- 2. Uppgift: Gissa vad @x blir efter CALL mystery(3, @x). Räkna för hand först.
-- Gissning: [Lilla draken has two screenings, so Mike has to count twice.]

CALL mystery(3, @x);
SELECT @x;

--  [20. Visning 3: Sara 4 + Anna 6 = 10. Visning 5: Sara 10. Totalt 10 + 10 = 20]

-- 3. Uppgift: Vad blir resultatet för Robotkatten (movieId 6)? Varför blir det inte 0?
CALL mystery(6, @x);
SELECT @x;
--    [NULL. Robotkatten har inga bokningar, så INNER JOIN ger 0 rader.
--     SUM av ingenting blir NULL, inte 0]
-- Mystery Mike:
--    Counts correctly. Refuses to say "0" when nobody shows up – says "NULL" like a moody teenager.
--    After training with COALESCE: acceptable. Still no personality.



-- 4. Uppgift: Hur ändrar du proceduren så att den ger 0 i stället?
--    [Jag ska byta SUM(b.bookingSeats) mot COALESCE(SUM(b.bookingSeats), 0)]
DROP PROCEDURE IF EXISTS mystery;
DELIMITER //
CREATE PROCEDURE mystery(IN p_movieId INT, OUT p_result INT)
BEGIN
  SELECT COALESCE(SUM(b.bookingSeats), 0) INTO p_result
  FROM screening s
  INNER JOIN booking b ON b.bookingScreeningId = s.screeningId
  WHERE s.screeningMovieId = p_movieId;
END //
DELIMITER ;

CALL mystery(6, @x);
SELECT @x;


-- 5. Uppgift: Vilken tabell hade du behövt lägga till om proceduren skulle ta en filmtitel i stället för ett movieId?
-- [movie. Titeln finns bara i movie, så man måste göra JOIN movie och skriva WHERE m.movieTitle = p_title]


-- ===============================================
-- A2. Hitta felen
-- Intern Ivan
-- Ivan wrote an age check on his first day. It has at least five bugs.
-- ==================================================================
-- Ivans original (bara läs):
-- CREATE PROCEDURE age_check(p_movieId INT, p_age INT, OUT p_ok VARCHAR(10))
-- BEGIN
--  DECLARE v_limit INT
--  SELECT movieAgeLimit INTO v_limit FROM movie;
--  IF p_age >= v_limit THEN
--  SET p_ok = 'Ja';
--  ELSE IF
--  SET p_ok = 'Nej';
--  END;
-- END

-- Uppgift: Hitta så många fel du kan genom att bara läsa.
--    [1. DELIMITER // och DELIMITER ; saknas runt proceduren
--     2. Semikolon saknas efter DECLARE v_limit INT
--     3. WHERE movieId = p_movieId saknas – SELECT hämtar alla 6 filmer
--     4. ELSE IF ska vara bara ELSE
--     5. END; ska vara END IF;
--     6. Sista END ska vara END //

--     (Bonus: Jag skulle skriva IN framför p_movieId och p_age.
--      Det är standard ändå, men då blir det tydligare)]

-- Uppgift: Ett av felen märks först när du kör CALL. Vilket, och vilket felmeddelande?

-- [Fel 3: WHERE saknas. Jag testade det: först rättade jag alla andra fel,
-- men lät WHERE saknas. CREATE gick igenom utan problem.
-- Men vid CALL fick jag fel 1172: Result consisted of more than one row,
-- eftersom SELECT … INTO försökte lägga 6 rader i en variabel]

-- Test: allt rättat UTOM WHERE
DROP PROCEDURE IF EXISTS age_check_test;
DELIMITER //
CREATE PROCEDURE age_check_test(IN p_movieId INT, IN p_age INT, OUT p_ok VARCHAR(10))
BEGIN
  DECLARE v_limit INT;
  SELECT movieAgeLimit INTO v_limit FROM movie;   -- WHERE saknas!
  IF p_age >= v_limit THEN
    SET p_ok = 'Ja';
  ELSE
    SET p_ok = 'Nej';
  END IF;
END //
DELIMITER ;


CALL age_check_test(1, 10, @ok);
-- [2026-12-15 15:51:22:984] [42000][1172] Result consisted of more than one row

DROP PROCEDURE IF EXISTS age_check_test;

-- Ivan's sentence is grammatically perfect. It just asks one cup to hold six coffees.

-- Ivans rättade version:
DROP PROCEDURE IF EXISTS age_check;
DELIMITER //
CREATE PROCEDURE age_check(IN p_movieId INT, IN p_age INT, OUT p_ok VARCHAR(10))
BEGIN
  DECLARE v_limit INT;

  SELECT movieAgeLimit INTO v_limit
  FROM movie
  WHERE movieId = p_movieId;

  IF p_age >= v_limit THEN
    SET p_ok = 'Ja';
  ELSE
    SET p_ok = 'Nej';
  END IF;
END //
DELIMITER ;

-- Uppgift: Får en 10-åring se Norrsken (11 år)?
-- Gissning: [10 is less than 11. Nice try, kid. Go watch Lilla draken.]
CALL age_check(1, 10, @ok);
SELECT @ok;

-- Uppgift: Får en 7-åring se Robotkatten (7 år)?
-- Gissning: [7 >= 7, so yes. Exactly old enough. The bare minimum, just like Ivan.🙃]
CALL age_check(6, 7, @ok);
SELECT @ok;