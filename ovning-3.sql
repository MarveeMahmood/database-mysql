
CREATE DATABASE skola;
USE skola;

-- 1. klasser – nothing points out from here, so it comes first
CREATE TABLE klasser (
  id INT AUTO_INCREMENT PRIMARY KEY,
  namn VARCHAR(20) NOT NULL
);

-- 2. elever – 1:N, many students in one class
CREATE TABLE elever (
    id INT AUTO_INCREMENT PRIMARY KEY,
    fornamn VARCHAR(50),
    efternamn VARCHAR(50),
    fodelsedatum DATE,
    klass_id INT,
    FOREIGN KEY (klass_id) REFERENCES klasser(id)
);

DESCRIBE elever;

-- 3. elevkort – 1:1, UNIQUE on elev_id = max one card per student
CREATE TABLE elevkort (
    id INT AUTO_INCREMENT PRIMARY KEY,
    kortnummer VARCHAR(20) UNIQUE,
    utfardat_datum DATE,
    elev_id INT UNIQUE NOT NULL,
    FOREIGN KEY (elev_id) REFERENCES elever(id)
);

DESCRIBE elevkort;

-- 4. larare
CREATE TABLE larare (
    id INT AUTO_INCREMENT PRIMARY KEY ,
    fornamn VARCHAR(50) ,
    efternamn VARCHAR(50) ,
    amne VARCHAR(50)
);

DESCRIBE larare;

-- 5. kurser – 1:N, one teacher, many courses
CREATE TABLE kurser (
      id INT AUTO_INCREMENT PRIMARY KEY,
      kursnamn VARCHAR(100),
      poang INT,
      larare_id INT,
      FOREIGN KEY (larare_id) REFERENCES larare(id)
);

-- 6. elev_kurs – N:M bridge table, composite primary key
CREATE TABLE elev_kurs (
    elev_id INT,
    kurs_id INT,
    betyg CHAR (1),
    PRIMARY KEY (elev_id, kurs_id),
    FOREIGN KEY (elev_id) REFERENCES elever (id),
    FOREIGN KEY (kurs_id) REFERENCES kurser (id)
);
DESCRIBE elev_kurs;
SHOW TABLES;

-- 7. Data
INSERT INTO klasser (namn) VALUES ('TE23A'), ('NA23B');

INSERT INTO elever (fornamn, efternamn, fodelsedatum, klass_id) VALUES
  ('Ali',  'Karimi',    '2008-02-14', 1),
  ('Emma', 'Nilsson',   '2008-07-30', 1),
  ('Noah', 'Persson',   '2008-11-05', 1),
  ('Maja', 'Holm',      '2008-03-22', 2),
  ('Leo',  'Andersson', '2008-09-09', 2);
ALTER TABLE elever
RENAME COLUMN fodelsdatum TO fodelsedatum;

INSERT INTO elevkort (kortnummer, utfardat_datum, elev_id) VALUES
  ('K-1001', '2023-08-20', 1),
  ('K-1002', '2023-08-20', 2),
  ('K-1003', '2023-08-20', 3),
  ('K-1004', '2023-08-20', 4),
  ('K-1005', '2023-08-20', 5);


INSERT INTO larare (fornamn, efternamn, amne) VALUES
  ('Per',  'Ström', 'Matematik'),
  ('Anna', 'Wik',   'Svenska'),
  ('Sam',  'Roos',  'Programmering');

INSERT INTO kurser (kursnamn, poang, larare_id) VALUES
  ('Matematik 1',     100, 1),
  ('Matematik 2',     100, 1),
  ('Svenska 1',       100, 2),
  ('Programmering 1', 100, 3);

INSERT INTO elev_kurs (elev_id, kurs_id, betyg) VALUES
  (1, 1, 'B'), (1, 4, 'A'),
  (2, 1, 'C'), (2, 3, 'A'),
  (3, 4, 'B'),
  (4, 1, 'A'), (4, 2, 'B'),
  (5, 3, 'C');



-- 8a. Second card for Ali (elev_id 1) -> should FAIL
INSERT INTO elevkort (kortnummer, utfardat_datum, elev_id)
VALUES ('K-9999', '2024-01-01', 1);

-- 8b. Student in a class that doesn't exist -> should FAIL
INSERT INTO elever (fornamn, efternamn, fodelsedatum, klass_id)
VALUES ('Test', 'Testsson', '2008-01-01', 99);



-- 9. Students with their class name (1:N)
-- Path: elever -> klasser
SELECT e.fornamn, e.efternamn, k.namn AS klass
FROM elever e
JOIN klasser k ON e.klass_id = k.id;

-- 10. Students with their card number (1:1)
-- Path: elever -> elevkort
SELECT e.fornamn, e.efternamn, ek.kortnummer
FROM elever e
JOIN elevkort ek ON ek.elev_id = e.id;

-- 11. Which courses Ali (id 1) takes (N:M, 3 tables)
-- Path: elever -> elev_kurs -> kurser
SELECT e.fornamn, k.kursnamn, ek.betyg
FROM elever e
JOIN elev_kurs ek ON ek.elev_id = e.id
JOIN kurser k ON k.id = ek.kurs_id
WHERE e.id = 1;

-- 12. Students who take 'Matematik 1'
-- Path: elever -> elev_kurs -> kurser
SELECT e.fornamn, e.efternamn
FROM elever e
JOIN elev_kurs ek ON elev_id = e.id
JOIN kurser k ON k.id = ek.kurs_id
WHERE k.kursnamn = 'Matematik 1';

-- 13. Courses with the teacher's name (1:N)
-- Path: kurser -> larare
SELECT k.kursnamn, l.fornamn, l.efternamn
FROM kurser k
JOIN larare l ON k.larare_id = l.id;

-- 14. Bonus: number of students per course
-- LEFT JOIN so a course with 0 students still shows
SELECT k.kursnamn, COUNT(ek.elev_id) AS antal_elever
FROM kurser k
LEFT JOIN elev_kurs ek ON ek.kurs_id = k.id
GROUP BY k.id, k.kursnamn;

-- 15. Bonus: students who take no course at all
-- LEFT JOIN keeps every student; IS NULL keeps those with no sign-up row
SELECT e.fornamn, e.efternamn
FROM elever e
LEFT JOIN elev_kurs ek ON ek.elev_id = e.id
WHERE ek.elev_id IS NULL;

INSERT INTO elever (fornamn, efternamn, fodelsedatum, klass_id) VALUES
('Sofia', 'Berg', '2008-05-01', 2);

