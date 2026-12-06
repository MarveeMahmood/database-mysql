-- Övning 4 – Normalisering (database: spelbutik)
-- Parts A–D (theory, 1NF/2NF/3NF tables): see ovning-4-normalisering.md


-- PART A – Anomalies
-- Update: Anna's email is on several rows -> easy to forget one
-- Insert: a new game can't be added without an order
-- Delete: deleting order 1002 also removes Erik as a customer


-- 8. Create the 3NF tables (pointed-to tables first)
CREATE DATABASE spelbutik;
USE spelbutik;

CREATE TABLE postorter (
  postnr VARCHAR(10) PRIMARY KEY,
  stad VARCHAR(50) NOT NULL
);
DESCRIBE postorter;

CREATE TABLE kunder (
  id INT AUTO_INCREMENT PRIMARY KEY,
  namn VARCHAR(100) NOT NULL,
  epost VARCHAR(100) UNIQUE,
  postnr VARCHAR(10),
  FOREIGN KEY (postnr) REFERENCES postorter(postnr)
);
DESCRIBE kunder;

CREATE TABLE ordrar (
    id INT PRIMARY KEY ,
    orderdatum DATE,
    kund_id INT NOT NULL ,
    FOREIGN KEY (kund_id) REFERENCES kunder(id)
);
DESCRIBE ordrar;


CREATE TABLE kategorier (
  id INT AUTO_INCREMENT PRIMARY KEY,
  namn VARCHAR(50) UNIQUE
);

CREATE TABLE produkter (
  id INT AUTO_INCREMENT PRIMARY KEY,
  namn VARCHAR(100) NOT NULL,
  pris DECIMAL(8,2),
  kategori_id INT,
  FOREIGN KEY (kategori_id) REFERENCES kategorier(id)
);

CREATE TABLE orderrader (
    order_id INT,
    produkt_id INT,
    antal INt NOT NULL ,
    PRIMARY KEY (order_id, produkt_id),
    FOREIGN KEY (order_id) REFERENCES ordrar(id),
    FOREIGN KEY (produkt_id) REFERENCES produkter(id)
);

-- Check: should list 6 tables
SHOW TABLES;


-- 9. Insert the data (each fact only once)
INSERT INTO postorter VALUES ('11122', 'Stockholm'), ('21145', 'Malmö');

INSERT INTO kunder (namn, epost, postnr) VALUES
  ('Anna Svensson', 'anna@mail.se', '11122'),   -- id 1
  ('Erik Lund',     'erik@mail.se', '21145'),   -- id 2
  ('Sara Ali',      'sara@mail.se', '21145');   -- id 3

SELECT * FROM kunder;

INSERT INTO ordrar VALUES
  (1001, '2025-03-01', 1),
  (1002, '2025-03-02', 2),
  (1003, '2025-03-05', 1),
  (1004, '2025-03-07', 3);



-- DROP DATABASE spelbutik;


INSERT INTO kategorier (namn) VALUES ('Äventyr'), ('Sport'), ('Sandlåda'), ('Pussel');
INSERT INTO produkter (namn, pris, kategori_id) VALUES
  ('Zelda',     599, 1),   -- id 1
  ('FIFA 25',   699, 2),   -- id 2
  ('Minecraft', 299, 3),   -- id 3
  ('Tetris',     99, 4);   -- id 4
INSERT INTO orderrader VALUES
  (1001, 1, 1), (1001, 2, 2),
  (1002, 2, 1),
  (1003, 3, 3),
  (1004, 1, 1), (1004, 3, 1), (1004, 4, 2);

-- 10. Rebuild the original order list with JOIN

SELECT o.id AS order_id, o.orderdatum, k.namn AS kund,
       p.namn AS produkt, p.pris, r.antal
FROM ordrar o
JOIN kunder k     ON o.kund_id = k.id
JOIN orderrader r ON r.order_id = o.id
JOIN produkter p  ON p.id = r.produkt_id
ORDER BY o.id;

-- 11. Update Anna's email
-- Now only 1 row changes (before: one row per order line)
UPDATE kunder
SET epost = 'anna.svensson@mail.se'
WHERE id = 1;

 -- check
SELECT * FROM kunder WHERE id = 1;


-- 12. Bonus: total per order
SELECT o.id AS order_id, SUM(p.pris * r.antal) AS totalsumma
FROM ordrar o
JOIN orderrader r ON r.order_id = o.id
JOIN produkter p  ON p.id = r.produkt_id
GROUP BY o.id;

-- 13. Bonus – discussion: see ovning-4-normalisering.md




SELECT * FROM postorter;
SELECT * FROM kunder;
SELECT * FROM ordrar;
SELECT * FROM kategorier;
SELECT * FROM produkter;
SELECT * FROM orderrader;

INSERT INTO ordrar VALUES (1005, '2025-03-10', 99);