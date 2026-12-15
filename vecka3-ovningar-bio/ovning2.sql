-- ==================================================
-- 🎬 CINEMA LJUSET : Hiring the Staff
-- Övning 2 – Stored procedures


-- The cinema is tired of the app sending long SQL all day.
-- So we hire staff who live INSIDE the database. The app just calls their name.
-- ==================================================

-- DEL A · Förstå: läs och rätta
USE bio;

-- ==================================================

-- A1. Mystery Mike – vad gör proceduren?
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
