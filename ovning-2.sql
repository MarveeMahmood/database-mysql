-- Övning 2 – Bibliotek
-- 1. Create the database and start using it
CREATE DATABASE ovningar3;
USE ovningar3;

-- 2. Create the table bocker (books)
CREATE TABLE bocker (
  isbn VARCHAR(17) PRIMARY KEY,
  titel VARCHAR(150) NOT NULL,
  forfattare VARCHAR(100),
  genre VARCHAR(50),
  antal_sidor INT,
  utgivningsar INT,
  antal_exemplar INT DEFAULT 1
);

-- 2b. Add 5 books (2 of them are 'Deckare')
INSERT INTO bocker (isbn, titel, forfattare, genre, antal_sidor, utgivningsar, antal_exemplar) VALUES
  ('978-91-0-011111-1', 'Män som hatar kvinnor', 'Stieg Larsson', 'Deckare', 560, 2005, 4),
  ('978-91-0-022222-2', 'Mördare utan ansikte', 'Henning Mankell', 'Deckare', 320, 1991, 2),
  ('978-91-0-033333-3', 'En man som heter Ove', 'Fredrik Backman', 'Roman', 350, 2012, 5),
  ('978-91-0-044444-4', 'Harry Potter och de vises sten', 'J.K. Rowling', 'Fantasy', 280, 1997, 6),
  ('978-91-0-055555-5', 'Sapiens', 'Yuval Noah Harari', 'Fakta', 470, 2011, 3);

-- 3. Get all books
SELECT * FROM bocker;


-- 4. All books sorted by number of pages, thickest first
SELECT * FROM bocker
ORDER BY antal_sidor DESC;

-- 5. Only books in the genre 'Deckare'
SELECT * FROM bocker
WHERE genre = 'Deckare';

-- 6. Books published between 2000 and 2015
SELECT * FROM bocker
WHERE utgivningsar BETWEEN 2000 AND 2015;

-- 7. Only title and author for books with fewer than 300 pages
SELECT titel, forfattare FROM bocker
WHERE antal_sidor < 300;

-- 8. The library bought more copies of one book
UPDATE bocker
SET antal_exemplar = 8
WHERE isbn = '978-91-0-033333-3';

SELECT titel, antal_exemplar
FROM bocker
WHERE isbn = '978-91-0-033333-3';

-- 9. Add a new column 'sprak' (language)
ALTER TABLE bocker
ADD COLUMN sprak VARCHAR(30);

SELECT titel, forfattare, sprak
FROM bocker;

-- 10. Give every book a language
UPDATE bocker SET sprak = 'Svenska';
UPDATE bocker SET sprak = 'Engelska'
WHERE forfattare IN ('J.K. Rowling', 'Yuval Noah Harari');

-- 11. Delete all books by one author
DELETE FROM bocker
WHERE forfattare = 'Henning Mankell';

SELECT * FROM bocker;

-- 12. Create the table lantagare (borrowers) and add 4 people
CREATE TABLE lantagare (
  id INT AUTO_INCREMENT PRIMARY KEY,
  fornamn VARCHAR(50),
  efternamn VARCHAR(50),
  stad VARCHAR(50),
  medlem_sedan DATE,
  antal_lan_totalt INT DEFAULT 0
);

INSERT INTO lantagare (fornamn, efternamn, stad, medlem_sedan, antal_lan_totalt) VALUES
  ('Lisa', 'Berg', 'Göteborg', '2012-04-10', 25),
  ('Omar', 'Hassan', 'Göteborg', '2019-09-01', 7),
  ('Karin', 'Ek', 'Stockholm', '2016-01-15', 14),
  ('Johan', 'Lind', 'Uppsala', '2021-06-20', 3);

SELECT * FROM lantagare;

-- 13. All borrowers sorted by last name (A–Ö)
SELECT * FROM lantagare
ORDER BY efternamn ASC;

-- 14. Borrowers from Göteborg with more than 10 loans
SELECT * FROM lantagare
WHERE stad = 'Göteborg' AND antal_lan_totalt > 10;

-- 15. Omar (id 2) moved to Malmö
UPDATE lantagare
SET stad = 'Malmö'
WHERE id = 2;

-- 16. Delete borrowers who became members before 2015
DELETE FROM lantagare
WHERE medlem_sedan < '2015-01-01';

-- 17. Bonus: count books in each genre
SELECT genre, COUNT(*) AS antal_bocker
FROM bocker
GROUP BY genre;

