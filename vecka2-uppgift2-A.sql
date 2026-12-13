-- Uppgift 2 · Två kassor samtidigt
-- Fil: vecka2-uppgift2-A.sql (Session A)
-- 🏦 BANK WARS · Session A: "Secret Sam"

-- Session A och B är två olika connections mot samma databas.
-- De låtsas vara två olika användare, till exempel två kassor.

DROP DATABASE IF EXISTS bank;
CREATE DATABASE bank;
USE bank;


CREATE TABLE account (
  accountId INT AUTO_INCREMENT PRIMARY KEY,
  owner VARCHAR(50) NOT NULL,
  balance DECIMAL(10,2) NOT NULL DEFAULT 0,
  CONSTRAINT chk_balance CHECK (balance >= 0)    -- the guard: "no minus money!"
);

INSERT INTO account (owner, balance) VALUES
  ('Anna', 1000.00), ('Erik', 500.00), ('Sara', 200.00);

-- Vem är jag?
SELECT CONNECTION_ID(); -- 110
-- "Sam checks his name tag. If B has the same number, we have a clone problem."

-- ============================================================
-- Del A · Ser B något som A inte har sparat?
-- 🎭 "Sam secretly empties Erik's account... then panics."
-- ============================================================


-- Steg 1
START TRANSACTION;
-- "Sam steps into his private bubble. Nobody can see inside."
-- Steg 2
UPDATE account SET balance = 0 WHERE accountId = 2;
-- "Sam sets Erik to 0 kr. Inside the bubble. Very sneaky."

-- Steg 4
ROLLBACK;
-- "Sam: 'Just kidding!' The bubble bursts. Erik never knew. 😅"

-- ============================================================
-- Del B · Ändras värdet mitt i en transaktion?
-- 🎭 "Sam takes 100 kr from Anna while Bob is still counting."
-- ============================================================

-- Steg 3
UPDATE account SET balance = balance - 100 WHERE accountId = 1;
-- Körs utan START TRANSACTION, så den sparas direkt.
-- "No bubble this time. Sam just does it. Saved instantly."

-- round 2
-- Steg 3
UPDATE account SET balance = balance - 100 WHERE accountId = 1;
-- "Sam strikes again. Anna is now very poor. Poor Anna."

-- ============================================================
-- Del C · Två uttag samtidigt
-- Sara har 200 kr. A och B vill båda ta ut 150 kr. Båda läser saldot,
-- räknar ut 200 - 150 = 50 i huvudet och skriver in det nya saldot.
-- 🎭 "Two cashiers, one account, zero communication."
-- ============================================================

-- round 1
START TRANSACTION;

-- Steg 3
SELECT balance FROM account WHERE accountId = 3;
-- Resultat: 200.00
-- "Sam sees 200. Thinks: 200 - 150 = 50. Easy math."

-- Steg 5
SELECT balance FROM account WHERE accountId = 3;
-- Resultat: 200.00
-- "Bob also sees 200. Also thinks 200 - 150 = 50. Great minds..."

-- Steg 5
UPDATE account SET balance = 50 WHERE accountId = 3;
-- "Sam writes 50. This locks Sara's row until Sam commits. 🔒"

-- Steg 7
COMMIT;
-- "Sam saves. The lock opens... and Bob rushes in."

-- round 2 · med FOR UPDATE ("lock it while you read it")

-- Återställ saldot först
UPDATE account SET balance = 200 WHERE accountId = 3;
-- "Sara gets her money back. Don't ask how."

-- Steg 1
START TRANSACTION;

-- Steg 3
SELECT balance FROM account WHERE accountId = 3 FOR UPDATE;
-- Resultat: 200.00
-- "Sam reads AND locks the row. 'Mine. Nobody touch it.' 🔒"

-- Steg 5
UPDATE account SET balance = 50 WHERE accountId = 3;

-- Steg 6
COMMIT;
-- "Sam is done. Bob finally gets to look... and sees 50."

ROLLBACK;


-- round 3 · låt CHECK stoppa uttaget ("calculate in the database")

-- Återställ saldot först
UPDATE account SET balance = 200 WHERE accountId = 3;

-- Steg 1
START TRANSACTION;

-- Steg 3
UPDATE account SET balance = balance - 150 WHERE accountId = 3;
-- "Sam lets the DATABASE do the math: 200 - 150 = 50. 🔒"

-- Steg 5
COMMIT;
-- "Sam saves. Bob's update now starts from 50, not 200..."

-- Slutkontroll
SELECT * FROM account;   -- Sara: 50.00
-- "Sara kept her 50 kr. The guard did his job. Sam goes home."
