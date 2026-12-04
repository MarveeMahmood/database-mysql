-- Övning 1 – Dag 1 (database: ovningar2)

-- Task 1 : "create a new database ovningar2".
CREATE DATABASE ovningar2;
USE ovningar2;

-- Tabel mobiltelefon

-- Task 2 : "create the table mobiltelefon" with 7 columns
CREATE TABLE mobiltelefon (
    serienummer VARCHAR(30) PRIMARY KEY,
    modell VARCHAR(50) NOT NULL,
    tillverkare VARCHAR(50),
    lagring_gb INT,
    ram_gb INT,
    pris INT,
    releasedatum DATE
);

INSERT INTO mobiltelefon (serienummer, modell, tillverkare, lagring_gb, ram_gb, pris, releasedatum) VALUES
  ('SN-SAM-001', 'Galaxy S24', 'Samsung', 256, 8, 9990, '2024-01-31'),
  ('SN-APL-001', 'iPhone 15',  'Apple',   128, 6, 10990, '2023-09-22'),
  ('SN-SAM-002', 'Galaxy A55', 'Samsung', 128, 8, 4990, '2024-03-15'),
  ('SN-GOO-001', 'Pixel 8',    'Google',  256, 8, 7990, '2023-10-12');

-- Task 3 : "get all phones".
SELECT * FROM mobiltelefon;

-- Task 4 : "sorted by price, most expensive first".
SELECT * FROM mobiltelefon
ORDER BY pris DESC;

-- Task 5 : "only the maker Samsung".
SELECT * FROM mobiltelefon
WHERE tillverkare = 'Samsung';

-- Task 6 : "more than 128 GB storage".
SELECT * FROM mobiltelefon
WHERE lagring_gb > 128;


-- Task 7 : "update the price of one phone".
UPDATE mobiltelefon
SET pris = 9490
WHERE serienummer = 'SN-APL-001';


SELECT * FROM mobiltelefon;

-- Task 8 : "delete one of the phones".
DELETE FROM mobiltelefon
WHERE serienummer = 'SN-GOO-001';

-- TABLE filmer
-- Task 9 : "table filmer for a shop or streaming service, at least 5 columns".

CREATE TABLE filmer (
  id INT AUTO_INCREMENT PRIMARY KEY,
  titel VARCHAR(100) NOT NULL,
  genre VARCHAR(50),
  regissor VARCHAR(100),
  utgivningsar INT,
  pris INT
);

INSERT INTO filmer (titel, genre, regissor, utgivningsar, pris) VALUES
  ('Inception',          'Sci-fi', 'Christopher Nolan', 2010, 49),
  ('Oppenheimer',        'Drama',  'Christopher Nolan', 2023, 79),
  ('John Wick 4',        'Action', 'Chad Stahelski',    2023, 69),
  ('Mad Max: Fury Road', 'Action', 'George Miller',     2015, 39),
  ('Dune',               'Sci-fi', 'Denis Villeneuve',  2021, 59);

SELECT * FROM filmer;

-- Task 10 : "show all films with the genre Action".
SELECT * FROM filmer
WHERE genre = 'Action';

-- Task 11 : "films released after 2018, newest first".
SELECT * FROM filmer
WHERE utgivningsar > 2018
ORDER BY utgivningsar DESC;

-- Task 12 : "update the price of one film".
UPDATE filmer
SET pris = 59
WHERE id = 3;

-- Task 13 : "delete ALL films by one director".
SELECT * FROM filmer WHERE regissor = 'Christopher Nolan';
DELETE FROM filmer
WHERE regissor = 'Christopher Nolan';


-- Task 14 : "films by one director, but only the columns Titel and Genre".
SELECT titel, genre FROM filmer
WHERE regissor = 'Denis Villeneuve';

-- Table kunder
-- Task 15 : "table kunder, customer info in a shop, at least 5 columns".
CREATE TABLE kunder (
  id INT AUTO_INCREMENT PRIMARY KEY,
  namn VARCHAR(100) NOT NULL,
  stad VARCHAR(50),
  medlemsniva VARCHAR(20),
  registreringsdatum DATE,
  total_spend INT
);

DESCRIBE kunder;

-- Task 15 : "insert at least 2 customers".
INSERT INTO kunder (namn, stad, medlemsniva, registreringsdatum, total_spend) VALUES
  ('Anna Svensson', 'Stockholm', 'Silver', '2023-05-10', 7200),
  ('Erik Lund',     'Malmö',     'Brons',  '2024-01-20', 1500),
  ('Sara Ali',      'Göteborg',  'Brons',  '2024-08-02', 5600),
  ('Johan Berg',    'Malmö',     'Silver', '2022-11-30', 3000);

SELECT * FROM kunder;

-- Task 16 : "all customers sorted by registration date, newest first".
SELECT * FROM kunder
ORDER BY registreringsdatum DESC;

-- Task 17 : "delete all customers who live in Malmö".
SELECT * FROM kunder WHERE stad = 'Malmö';
DELETE FROM kunder
WHERE stad = 'Malmö';

-- Task 18 : "set Medlemsnivå to Guld for all customers with TotalSpend > 5000".
UPDATE kunder
SET medlemsniva = 'Guld'
WHERE total_spend > 5000;

-- Task 19 : "add a new column Favoritgenre with ALTER TABLE".
ALTER TABLE kunder
ADD COLUMN favoritgenre VARCHAR(30);

DESCRIBE kunder;

UPDATE kunder
SET favoritgenre = 'Action';

SELECT namn, favoritgenre FROM kunder;

-- Task 21 : "add a new customer who has a NEW favorite genre".
INSERT INTO kunder (namn, stad, medlemsniva, registreringsdatum, total_spend, favoritgenre) VALUES
  ('Lina Ek', 'Uppsala', 'Brons', '2025-02-14', 800, 'Skräck');

-- Final check: look at the whole table
SELECT * FROM kunder;