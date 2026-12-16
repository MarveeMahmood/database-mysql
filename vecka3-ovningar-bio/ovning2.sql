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

-- ================================================================
-- DEL B : IN-parametrar och JOIN
-- ==================================================

-- Uppgift: Skriv tre procedurer som tar emot ett värde och visar en tabell.
-- Three new hires. Each gets ONE piece of info (IN) and prints a list.
-- Basically the cinema's version of "can you send me that in a spreadsheet?"
-- ==================================================

-- --------------------------------------------------
-- B1. Program Petra – get_program(IN p_date DATE)
-- Uppgift: Dagens program: tid, filmtitel, salong, pris och lediga platser
-- för alla visningar den dagen, i tidsordning.
-- Petra prints the daily program. She's been asked "what's on tonight?" 400 times today.🙃
-- Petra matches numbers to names all day so the owner never has to read "movie 3, hall 2".
-- She's basically a human JOIN. Nobody thanks her.
-- --------------------------------------------------

DROP PROCEDURE IF EXISTS get_program;
DELIMITER //
CREATE PROCEDURE get_program(IN p_date DATE)
BEGIN
  SELECT TIME(s.screeningStart) AS startTime,
         m.movieTitle,
         h.hallName,
         s.screeningPrice,
         s.screeningSeatsLeft
  FROM screening s
  INNER JOIN movie m ON m.movieId = s.screeningMovieId
  INNER JOIN hall  h ON h.hallId  = s.screeningHallId
  WHERE DATE(s.screeningStart) = p_date
  ORDER BY s.screeningStart;
END //
DELIMITER ;

-- Uppgift: Kör get_program('2026-12-18'). Vilka två filmer går den dagen?
-- Gissning: [Two movies on a Friday. Wild night at Cinema Ljuset.]

CALL get_program('2026-12-18');
--    [Kaffe och kaos 18:00 (Salong 2) och Norrsken 19:00 (Salong 1)]


-- Uppgift: Vad händer med get_program('2026-12-24')?
-- Gissning: [Christmas Eve. Everyone's at home eating. Even the database.]
CALL get_program('2026-12-24');
-- [Ett tomt resultat, 0 rader, men inget fel. Det finns inga visningar den dagen]

-- --------------------------------------------------
-- B2. Genre Greta:  movies_in_genre(IN p_genreName VARCHAR(50))
-- Uppgift: Titel och längd för alla filmer i genren, sorterat på titel. Genren anges med namn.
-- Greta knows every genre by heart. She refuses to use ID numbers. "I'm not a robot."
-- --------------------------------------------------

DROP PROCEDURE IF EXISTS movies_in_genre;
DELIMITER //
CREATE PROCEDURE movies_in_genre(IN p_genreName VARCHAR(50))
BEGIN
  SELECT m.movieTitle, m.movieMinutes
  FROM genre g
  INNER JOIN movie_genre mg ON mg.mgGenreId = g.genreId
  INNER JOIN movie m        ON m.movieId    = mg.mgMovieId
  WHERE g.genreName = p_genreName
  ORDER BY m.movieTitle;
END //
DELIMITER ;

-- Uppgift: Hur många tabeller behöver movies_in_genre? Visa vägen i ER-diagrammet.
-- [Tre: genre → movie_genre → movie.
-- Namnet finns i genre, titel och längd finns i movie, och movie_genre kopplar ihop dem]

-- Uppgift: Kör movies_in_genre('Drama') och sedan movies_in_genre('drama'). Samma svar?
CALL movies_in_genre('Drama');
-- [4 filmer: Kaffe och kaos 95, Norrsken 118, Sista tåget 130, Vinterljus 104]

-- Gissning: [Lowercase drama? Surely MySQL is picky… or is it?
CALL movies_in_genre('drama');
-- [Samma svar. MySQL bryr sig inte om stora/små bokstäver när den jämför text
-- (standard-collation är case-insensitive)]

-- Uppgift: Prova också Skräck.
CALL movies_in_genre('Skräck');
-- [Tomt resultat. Genren finns, men den har inga filmer]


-- --------------------------------------------------
-- B3. Receipt Rita: customer_bookings(IN p_customerId INT)
-- Uppgift: Kundens bokningar: filmtitel, starttid, antal platser och totalpris
-- (antal gånger pris), i tidsordning.
-- Rita prints receipts. Customers love her until they see the total. 🙃
-- --------------------------------------------------

DROP PROCEDURE IF EXISTS customer_bookings;
DELIMITER //
CREATE PROCEDURE customer_bookings(IN p_customerId INT)
BEGIN
  SELECT m.movieTitle,
         s.screeningStart,
         b.bookingSeats,
         b.bookingSeats * s.screeningPrice AS totalPrice
  FROM booking b
  INNER JOIN screening s ON s.screeningId = b.bookingScreeningId
  INNER JOIN movie m     ON m.movieId     = s.screeningMovieId
  WHERE b.bookingCustomerId = p_customerId
  ORDER BY s.screeningStart;
END //
DELIMITER ;

-- Uppgift: Kör customer_bookings(1). Stämmer Annas totalpriser med det du räknar fram för hand?
-- Gissning: [Anna + friends + three movies = a very long receipt.]
CALL customer_bookings(1);
--    [Ja, det stämmer:
--     Norrsken      2026-12-18 19:00   2 platser × 150 = 300
--     Lilla draken  2026-12-19 13:00   6 platser × 100 = 600
--     Sista tåget   2026-12-19 21:00   2 platser × 160 = 320
--     Totalt 1220 kr – samma som i Övning 1 C7]


-- ==================================================
-- DEL C. OUT-parametrar
-- Uppgift: Procedurerna ska skicka tillbaka värden i stället för att visa en tabell.
-- Använd SELECT … INTO och läs svaret med en @variabel.

-- ==================================================

-- --------------------------------------------------
-- C1. Whispering Wanda: seats_left(IN p_screeningId INT, OUT p_left INT)
-- Uppgift: Antal lediga platser på visningen.
-- Wanda knows how many seats are left. She tells only you. Then forgets she said it.
-- --------------------------------------------------

DROP PROCEDURE IF EXISTS seats_left;
DELIMITER //
CREATE PROCEDURE seats_left(IN p_screeningId INT, OUT p_left INT)
BEGIN
  SELECT screeningSeatsLeft INTO p_left
  FROM screening
  WHERE screeningId = p_screeningId;
END //
DELIMITER ;

CALL seats_left(3, @l);
SELECT @l;
-- [2]


-- Uppgift: Vad ger seats_left(99, @l)? Det finns ingen visning 99. Får du ett fel?
-- Gissning: [Screening 99 doesn't exist. Wanda will whisper… nothing?]
CALL seats_left(99, @l);
SHOW WARNINGS;
SELECT @l;
-- [Inget fel! varning 1329 ses inte.
-- @l blir NULL, eftersom en OUT-parameter alltid startar som NULL i proceduren
-- och SELECT … INTO hittade ingen rad att lägga i den]

-- --------------------------------------------------
-- C2. Wallet Walter: customer_spent(IN p_customerId INT, OUT p_total DECIMAL(10,2))
-- Uppgift: Hur mycket kunden har bokat för totalt. Kunder utan bokningar ska få 0, inte NULL.

-- --------------------------------------------------
DROP PROCEDURE IF EXISTS customer_spent;
DELIMITER //
CREATE PROCEDURE customer_spent(IN p_customerId INT, OUT p_total DECIMAL(10,2))
BEGIN
  SELECT COALESCE(SUM(b.bookingSeats * s.screeningPrice), 0) INTO p_total
  FROM booking b
  INNER JOIN screening s ON s.screeningId = b.bookingScreeningId
  WHERE b.bookingCustomerId = p_customerId;
END //
DELIMITER ;

-- Uppgift: Kör customer_spent för alla fyra kunder. Räkna ut Annas summa för hand först.
-- Gissning (Anna): [2×150 + 2×160 + 6×100 = 300 + 320 + 600 = 1220. Anna, please stop.]
CALL customer_spent(1, @t);  SELECT @t;   -- [Anna: 1220.00]
CALL customer_spent(2, @t);  SELECT @t;   -- [Erik: 580.00]
CALL customer_spent(3, @t);  SELECT @t;   -- [Sara: 1400.00]
CALL customer_spent(4, @t);  SELECT @t;   -- [Johan: 0.00 tack vare COALESCE, inte NULL]


-- --------------------------------------------------
-- C3. Stats Stella : screening_stats(IN p_screeningId INT, OUT p_sold INT, OUT p_revenue DECIMAL(10,2))
-- Uppgift: Två värden på en gång: sålda platser och intäkt för visningen.
-- Visningar utan bokningar ska ge 0 och 0.
-- --------------------------------------------------
DROP PROCEDURE IF EXISTS screening_stats;
DELIMITER //
CREATE PROCEDURE screening_stats(IN p_screeningId INT, OUT p_sold INT, OUT p_revenue DECIMAL(10,2))
BEGIN
  SELECT COALESCE(SUM(b.bookingSeats), 0),
         COALESCE(SUM(b.bookingSeats * s.screeningPrice), 0)
  INTO p_sold, p_revenue
  FROM screening s
  LEFT JOIN booking b ON b.bookingScreeningId = s.screeningId
  WHERE s.screeningId = p_screeningId;
END //
DELIMITER ;

-- Uppgift: Varför måste du använda LEFT JOIN för att Robotkatten (visning 6) ska ge 0?
-- [LEFT JOIN behåller visningen även om den inte har några bokningar.
-- Med INNER JOIN försvinner visning 6 helt, eftersom den inte har någon matchande bokning.
-- LEFT JOIN + COALESCE ger då 0 i stället för NULL]

-- Uppgift: Testa screening_stats för visning 1 och 3.
-- Gissning: [Norrsken: Anna 2 + Erik 3. Lilla draken: Sara 4 + Anna 6.
CALL screening_stats(1, @sold, @rev);
SELECT @sold, @rev;

CALL screening_stats(3, @sold, @rev);
SELECT @sold, @rev;

CALL screening_stats(6, @sold, @rev);
SELECT @sold, @rev;

-- ==================================================
-- DEL D · INOUT
-- Uppgift: Skriv ticket_price(INOUT p_price DECIMAL(10,2), IN p_age INT).
-- Barn under 12 betalar halva priset. Pensionärer från 65 år får 30 % rabatt.
-- Alla andra betalar fullt pris.
-- INOUT = you hand over your ticket, and you get the SAME ticket back… with a new price on it.
-- --------------------------------------------------

DROP PROCEDURE IF EXISTS ticket_price;
DELIMITER //
CREATE PROCEDURE ticket_price(INOUT p_price DECIMAL(10,2), IN p_age INT)
BEGIN
  IF p_age < 12 THEN
    SET p_price = p_price * 0.5;
  ELSEIF p_age >= 65 THEN
    SET p_price = p_price * 0.7;
  END IF;
END //
DELIMITER ;

-- Förstå. Gissa värdet efter varje rad innan du kör:
SET @p = 150;
CALL ticket_price(@p, 8);  SELECT @p;
-- Gissning: [8 years old, half price. Kids ruin the budget AND get discounts.] [75.00]

CALL ticket_price(@p, 70); SELECT @p;
-- Gissning: [Grandpa gets 30 % off] [52.50]

SET @q = 150;
CALL ticket_price(@q, 30); SELECT @q;
-- Gissning: [30 years old. No discount. Welcome to adulthood.]
-- [150.00]

-- Uppgift: Varför blir andra raden inte 105?
-- [Därför att @p redan ändrades till 75 av första CALL. INOUT skriver tillbaka
-- det nya värdet i samma variabel. Andra CALL räknar 75 × 0,7 = 52,50 – inte 150 × 0,7 = 105]

-- Uppgift: Om en kund är 12 år, vilket pris får den? Vad händer om du skriver p_age <= 12 i stället?
SET @r = 150;
CALL ticket_price(@r, 12); SELECT @r;
-- [150.00 fullt pris. 12 är inte "under 12".
-- Med p_age <= 12 skulle 12-åringar också få halva priset då följer koden inte regeln längre]


-- ==================================================
-- DEL E. Variabler och IF
-- Uppgift: Skriv can_book(IN p_customerId INT, IN p_screeningId INT, IN p_seats INT,
-- OUT p_message VARCHAR(50)) som svarar om bokningen går att göra.
-- --------------------------------------------------

-- E. Security Sam: can_book
-- checks everything before anyone books. Seats, money...
-- ==================================================
DROP PROCEDURE IF EXISTS can_book;
DELIMITER //
CREATE PROCEDURE can_book(IN p_customerId INT, IN p_screeningId INT, IN p_seats INT,
                          OUT p_message VARCHAR(50))
BEGIN
  DECLARE v_seatsLeft INT;
  DECLARE v_price DECIMAL(6,2);
  DECLARE v_balance DECIMAL(8,2);

  -- två kolumner till två variabler i samma sats
  SELECT screeningSeatsLeft, screeningPrice INTO v_seatsLeft, v_price
  FROM screening
  WHERE screeningId = p_screeningId;

  SELECT customerBalance INTO v_balance
  FROM customer
  WHERE customerId = p_customerId;

  IF v_seatsLeft IS NULL THEN
    SET p_message = 'Visningen finns inte';
  ELSEIF p_seats > v_seatsLeft THEN
    SET p_message = 'Inte tillräckligt med platser';
  ELSEIF p_seats * v_price > v_balance THEN
    SET p_message = 'För lite pengar';
  ELSE
    SET p_message = 'OK';
  END IF;
END //
DELIMITER ;

-- Gissa svaret för varje anrop, kör och jämför:
CALL can_book(4, 3, 2, @m);  SELECT @m;
--  Gissning: [Johan, 2 seats, exactly 2 left, 200 kr of his 300.]
--    [OK]

CALL can_book(4, 3, 3, @m);  SELECT @m;
--  Gissning: [3 seats when only 2 exist? Johan, sit on someone's lap? ]
--  [Inte tillräckligt med platser]

CALL can_book(2, 4, 2, @m);  SELECT @m;
--  Gissning: [Erik: 2 × 160 = 320, but he has 200. Late AND broke.]
--  [För lite pengar]

CALL can_book(1, 4, 3, @m);  SELECT @m;
--  Gissning: [Anna: 3 × 160 = 480, she has 500. Of course Anna can afford it.]
--    [OK]

CALL can_book(1, 99, 1, @m); SELECT @m;
--  Gissning: [Screening 99? That's not a show, that's a dream.]
--  [Visningen finns inte]

CALL can_book(99, 1, 1, @m); SELECT @m;
--  Gissning: [Customer 99 doesn't exist. Surely Sam notices… right?]
--    [OK  ← FEL!]

-- Uppgift: Det sista anropet gäller en kund som inte finns. Vad svarar din procedur?
-- Om den svarar OK: varför, och hur rättar du det?
-- [Den svarar OK. Kund 99 finns inte, så v_balance blir NULL.
-- 1 × 150 > NULL blir inte sant (NULL kan inte jämföras), så IF hoppar till ELSE = OK.
-- Rättning: lägg till en kontroll för kunden: IF v_balance IS NULL = 'Kunden finns inte']


-- Rättad version:
DROP PROCEDURE IF EXISTS can_book;
DELIMITER //
CREATE PROCEDURE can_book(IN p_customerId INT, IN p_screeningId INT, IN p_seats INT,
                          OUT p_message VARCHAR(50))
BEGIN
  DECLARE v_seatsLeft INT;
  DECLARE v_price DECIMAL(6,2);
  DECLARE v_balance DECIMAL(8,2);

  SELECT screeningSeatsLeft, screeningPrice INTO v_seatsLeft, v_price
  FROM screening
  WHERE screeningId = p_screeningId;

  SELECT customerBalance INTO v_balance
  FROM customer
  WHERE customerId = p_customerId;

  IF v_seatsLeft IS NULL THEN
    SET p_message = 'Visningen finns inte';
  ELSEIF v_balance IS NULL THEN
    SET p_message = 'Kunden finns inte';
  ELSEIF p_seats > v_seatsLeft THEN
    SET p_message = 'Inte tillräckligt med platser';
  ELSEIF p_seats * v_price > v_balance THEN
    SET p_message = 'För lite pengar';
  ELSE
    SET p_message = 'OK';
  END IF;
END //
DELIMITER ;

CALL can_book(99, 1, 1, @m); SELECT @m;
-- [Kunden finns inte]

-- Uppgift: Spelar ordningen på villkoren någon roll? Vad händer om pengakontrollen kommer före platskontrollen?
-- [Ja. IF stannar vid FÖRSTA villkoret som är sant. Om både platser och pengar saknas

-- ==================================================
-- DEL F. En bokning som procedur
-- Uppgift: Skriv book_tickets(IN p_customerId INT, IN p_screeningId INT, IN p_seats INT,
--          OUT p_bookingId INT) som:
--          • stoppar med SIGNAL om p_seats är 0 eller mindre
--          • hämtar visningens pris till en lokal variabel
--          • i en transaktion lägger in bokningen, minskar lediga platser och drar pengarna
--          • skickar tillbaka det nya bokningsnumret med LAST_INSERT_ID()
-- ==================================================
DROP PROCEDURE IF EXISTS book_tickets;
DELIMITER //
CREATE PROCEDURE book_tickets(IN p_customerId INT, IN p_screeningId INT, IN p_seats INT,
                              OUT p_bookingId INT)
BEGIN
  DECLARE v_price DECIMAL(6,2);

  IF p_seats <= 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Antal platser måste vara minst 1';
  END IF;

  SELECT screeningPrice INTO v_price
  FROM screening
  WHERE screeningId = p_screeningId;

  START TRANSACTION;
    INSERT INTO booking (bookingCustomerId, bookingScreeningId, bookingSeats)
    VALUES (p_customerId, p_screeningId, p_seats);
    SET p_bookingId = LAST_INSERT_ID();

    UPDATE screening SET screeningSeatsLeft = screeningSeatsLeft - p_seats
    WHERE screeningId = p_screeningId;

    UPDATE customer SET customerBalance = customerBalance - p_seats * v_price
    WHERE customerId = p_customerId;
  COMMIT;
END //
DELIMITER ;

-- Anrop 1: Johan bokar de två sista platserna på visning 3
CALL book_tickets(4, 3, 2, @id);
SELECT @id;
--    [8 : den nya bokningen. Johan har 100 kr kvar, visning 3 har 0 lediga platser]

-- Anrop 2. Erik försöker boka på samma visning
CALL book_tickets(2, 3, 1, @id);
--    [Fel 3819: chk_seats_left. INSERT gick igenom, men UPDATE av platser stoppades]

SELECT * FROM booking;
--    [Ja, Eriks bokning syns! Den är inte sparad, men den finns i min öppna transaktion]

SELECT @@in_transaction;
--    [1 = en transaktion är fortfarande öppen. Proceduren stannade vid felet,
--     men den körde aldrig COMMIT eller ROLLBACK]

-- Uppgift: Vad måste du göra nu för att städa upp? Varför räcker det inte att proceduren stannar?
ROLLBACK;
--    [Jag måste köra ROLLBACK själv. Ett fel stoppar bara proceduren, det ångrar inget.
--     Halva bokningen ligger kvar i transaktionen. Om jag sen kör COMMIT
--     (eller något som gör implicit commit) sparas en bokning utan platser och utan betalning]

-- Anrop 3. Anna bokar 0 platser
CALL book_tickets(1, 1, 0, @id);
--    [Fel 1644 (SQLSTATE 45000): Antal platser måste vara minst 1. Ingenting ändras]

-- ==================================================
-- DEL G · Diskutera
-- ==================================================
-- 1. Vilka procedurer hade du hellre skrivit som en vanlig fråga i Node?

--    [De enkla listorna, som get_program. book_tickets passar bättre i databasen,
--          eftersom den har en transaktion]

-- 2. Behövs can_book om book_tickets ändå stoppas av constraints?

--      [Ja, den ger ett tydligt meddelande innan man bokar. Constraints ger bara ett fel efteråt]

-- 3. Vad vinner du på att bokningen ligger i en procedur?

--          [Båda apparna bokar på samma sätt, och man ändrar bara på ett ställe]

-- 4. Vad händer om någon kör ett gammalt skript från git?

--    [Den gamla versionen kommer tillbaka och ändringen försvinner.
--          Därför ska man alltid spara skriptet i git]