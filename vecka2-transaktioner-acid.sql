-- ============================================================
-- Uppgift 1 · Bokhandelns beställningar
-- lets play a game of building a castle and trying to break in and then defend it again with constraints 😄
-- 🏰 CASTLE SHOP: build the castle, then try to break in
-- ============================================================

-- Förberedelse
-- "An old castle stood here... BOOM, gone. Fresh start!"
DROP DATABASE IF EXISTS shop;
CREATE DATABASE shop;
USE shop;


-- ============================================================
-- Del A · Skapa tabellerna med constraints
-- Uppgift: Skapa fyra tabeller som uppfyller kraven. Ge varje CHECK
-- och FOREIGN KEY ett eget namn med CONSTRAINT namn. Tänk på i vilken
-- ordning tabellerna måste skapas.
--
-- Ordning: customer -> book -> orders -> order_item
-- (en främmande nyckel kan bara peka på en tabell som redan finns)
-- "You can't build the roof before the walls!"
-- ============================================================

-- Room 1: the Guest Hall
-- Guards hired: Name Guard + Twin Hunter
CREATE TABLE customer (
  customerId INT AUTO_INCREMENT PRIMARY KEY,         -- primärnyckel, AUTO_INCREMENT
  name VARCHAR(100) NOT NULL,                        -- får inte vara tom      | Name Guard: "No name, no entry!"
  email VARCHAR(100) NOT NULL UNIQUE,                -- får inte finnas två gånger | Twin Hunter: "One email, one person!"
  createdAt DATETIME DEFAULT CURRENT_TIMESTAMP       -- sätts automatiskt till nu | magic clock writes the time itself
);

-- Room 2: the Library
-- Guards hired: Price Inspector + Stock Counter
CREATE TABLE book (
  bookId INT AUTO_INCREMENT PRIMARY KEY,
  bookTitle VARCHAR(100) NOT NULL,
  bookPrice DECIMAL(8,2) NOT NULL,
  stock INT NOT NULL DEFAULT 0,                      -- standardvärde 0 | new shelves start empty
  CONSTRAINT chk_book_price CHECK (bookPrice > 0),   -- måste vara större än 0 | Price Inspector: "Nothing is free here!"
  CONSTRAINT chk_book_stock CHECK (stock >= 0)       -- får aldrig bli negativ | Stock Counter: "No minus books!"
);

-- Room 3: the Order Office
-- Guards hired: Guest List Bouncer + Status Police + the BOSS
CREATE TABLE orders (
  orderId INT AUTO_INCREMENT PRIMARY KEY,
  customerId INT NOT NULL,
  orderDate DATETIME DEFAULT CURRENT_TIMESTAMP,
  status VARCHAR(20) NOT NULL DEFAULT 'ny',          -- standardvärde 'ny'
  CONSTRAINT fk_orders_customer
    FOREIGN KEY (customerId) REFERENCES customer(customerId)  -- måste finnas i customer | Bouncer checks the guest list
    ON DELETE RESTRICT,                              -- kund med beställningar får inte tas bort | BOSS: "Customers with history stay!"
  CONSTRAINT chk_orders_status
    CHECK (status IN ('ny', 'betald', 'skickad'))    -- får bara vara 'ny', 'betald' eller 'skickad' | Status Police: "Only 3 states!"
);

-- Room 4: the Packing Room
-- Guards hired: Quantity Judge + the Cleaning Robot
CREATE TABLE order_item (
  orderId INT,
  bookId INT,
  quantity INT NOT NULL,
  PRIMARY KEY (orderId, bookId),                     -- primärnyckeln är kombinationen av orderId och bookId
  CONSTRAINT fk_item_order
    FOREIGN KEY (orderId) REFERENCES orders(orderId)
    ON DELETE CASCADE,                               -- tas ordern bort försvinner raderna | Cleaning Robot: "I'll sweep them too!"
  CONSTRAINT fk_item_book
    FOREIGN KEY (bookId) REFERENCES book(bookId),    -- måste finnas i book
  CONSTRAINT chk_item_quantity CHECK (quantity > 0)  -- måste vara större än 0 | Quantity Judge: "Zero is not an order!"
);

-- Testdata
-- "The castle opens its doors!"
INSERT INTO customer (name, email) VALUES
  ('Anna Berg', 'anna@mail.se'),
  ('Erik Lund', 'erik@mail.se');

INSERT INTO book (bookTitle, bookPrice, stock) VALUES
  ('Röda rummet', 100.00, 5),
  ('Pippi Långstrump', 95.00, 2),
  ('Hobbiten', 130.00, 0);

-- Castle built. 8 guards on duty. 🛡️

-- check
SELECT * FROM customer;
SELECT * FROM book;
SELECT * FROM orders;
SELECT * FROM order_item;

-- ============================================================
-- Del B · Försök bryta mot reglerna
-- Uppgift: Skriv en sats som bryter mot varje regel. Kör den och fyll
-- i felkoden ni får. Om satsen går igenom har ni missat en regel i
-- del A: rätta tabellen och försök igen.
--
-- "Fun part: the sneaky hacker attacks!"
-- ============================================================

-- Level 1: the Name Guard
-- Regel: en kund utan namn
INSERT INTO customer (name, email) VALUES (NULL, 'x@mail.se');
-- Felkod: 1048 | "Nameless? Not in my castle!"

-- Level 2: the Twin Hunter
-- Regel: två kunder med samma e-post
INSERT INTO customer (name, email) VALUES ('Anna B', 'anna@mail.se');
-- Felkod: 1062 | "There's already an Anna with that email. Impostor!"

-- Level 3: the Price Inspector
-- Regel: en bok med priset 0
INSERT INTO book (bookTitle, bookPrice) VALUES ('Testbok', 0);
-- Felkod: 3819 | "Free? Do I look like a library?"

-- Level 4: the Stock Counter
-- Regel: en bok med lagersaldo -1
UPDATE book SET stock = -1 WHERE bookId = 1;
-- Felkod: 3819 | "Minus books? You can't sell books that don't exist!"

-- Level 5: the Guest List Bouncer
-- Regel: en order för kund 99, som inte finns
INSERT INTO orders (customerId) VALUES (99);
-- Felkod: 1452 | "There's no 99 here. Who even are you?"

-- Level 6: the Status Police
-- Regel: en order med status 'borttappad'
INSERT INTO orders (customerId, status) VALUES (1, 'borttappad');
-- Felkod: 3819 | "'Lost' is not a valid state of mind!"

-- För de två sista raderna behöver det finnas en order.
-- Lägg in en och ta bort den igen efteråt.
-- "The hacker builds a fake order to reach the last two guards..."
INSERT INTO orders (customerId) VALUES (1);
SET @testId = LAST_INSERT_ID();   -- this is anna's fake basket to reach the last two guards

-- Level 7: the Quantity Judge
-- Regel: en orderrad med antal 0
INSERT INTO order_item (orderId, bookId, quantity) VALUES (@testId, 1, 0);
-- Felkod: 3819 | "Ordering nothing? That's not an order, that's a nap."

-- Level 8: the BOSS, the History Keeper
-- Regel: ta bort en kund som har en order
DELETE FROM customer WHERE customerId = 1;
-- Felkod: 1451 | "Anna has history here! Delete her orders first, if you dare!"

-- Ta bort testordern igen
DELETE FROM orders WHERE orderId = @testId;
SELECT * FROM orders;   -- ska vara tom
DELETE FROM orders WHERE orderId = 2;

-- ============================================================
-- GAME OVER: 8 attacks, 8 guards, 0 wins.
-- Nice try, but constraints have ruined all fun. 😄
-- ============================================================

  -- ============================================================
-- 🚑 OOPS SECTION: how I accidentally deleted Anna
-- "Plot twist: the hacker didn't win. I did. Against myself."
--
-- What happened:
-- I deleted the fake basket FIRST, then ran the BOSS line AGAIN.
-- Anna had no orders anymore, so the BOSS shrugged:
-- "No history? Not my problem." *Anna vanishes* 💨
--
-- Lesson: Del B runs top to bottom, ONCE.
-- Running old lines again is like replaying a boss fight
-- after you've already taken away his sword. 🗡️
-- ============================================================

-- Bring Anna back from the void, with her old number 1
INSERT INTO customer (customerId, name, email) VALUES (1, 'Anna Berg', 'anna@mail.se');

-- Throw away the fake basket, if it's still there
DELETE FROM orders WHERE orderId = 2;

-- Check that the castle is clean again
SELECT * FROM customer;   -- Anna (1) and Erik (2)
SELECT * FROM orders;     -- tom / empty
SELECT * FROM book;       -- 5, 2, 0

-- "Anna is back. She doesn't remember anything. Let's keep it that way." 🤫
  
  

  -- ============================================================
-- Del C · En beställning som en transaktion
-- Uppgift: Anna köper 2 st Röda rummet och 1 st Pippi Långstrump.
-- En beställning består av flera steg som måste lyckas tillsammans:
--   1. Skapa en rad i orders för Anna.
--   2. Ta reda på vilket orderId ordern fick.
--   3. Lägg in en rad i order_item för varje bok.
--   4. Minska stock för båda böckerna med rätt antal.
-- Lägg alla steg i en transaktion och avsluta med COMMIT.
--
-- 🛒 Chapter 3: Shopping day at Castle Shop!
-- "A transaction is a magic bubble: everything inside happens
--  together, or nothing happens at all."
-- ============================================================


-- ------------------------------------------------------------
-- Quest 1: Anna goes shopping 🛍️
-- Sätt 1: läs av numret med SELECT
-- ------------------------------------------------------------

START TRANSACTION;
-- "The magic bubble opens. Nothing is saved for real yet..."

INSERT INTO orders (customerId) VALUES (1);
-- "Anna takes a shopping basket."

SELECT * FROM orders;
-- Titta på den nya raden och skriv in orderId för hand nedan.
-- "Anna reads the number on her basket ticket."
-- OBS: byt ut 2 mot ditt eget orderId om det är ett annat!

INSERT INTO order_item (orderId, bookId, quantity) VALUES
  (3, 1, 2),   -- 2 st Röda rummet -- changing orderId to my own i.e 3
  (3, 2, 1);   -- 1 st Pippi Långstrump -- changing orderId to my own i.e 3
-- "Books go into the basket."

UPDATE book SET stock = stock - 2 WHERE bookId = 1;
UPDATE book SET stock = stock - 1 WHERE bookId = 2;
-- "The Stock Counter checks: 5 - 2 = 3, and 2 - 1 = 1. All good!"

COMMIT;
-- "POP! The bubble closes and everything is saved forever. Quest complete! 🎉"

-- Kontrollera: lagersaldot ska vara 3 för Röda rummet och 1 för Pippi.
SELECT bookTitle, stock FROM book;
SELECT * FROM orders;


-- ------------------------------------------------------------
-- Quest 2: Erik wants too much 😈
-- Uppgift: Nu vill Erik köpa 3 st Pippi Långstrump, men det finns bara 1 kvar. 
-- Kör samma steg för Erik i en ny transaktion.
-- Sätt 2: spara numret i en variabel med LAST_INSERT_ID()
-- ------------------------------------------------------------

-- ============================================================
-- 🔧 PROBLEMLÖSNING: the forgetful waiter
-- 👉 (this is the comment box from before, placed ABOVE Erik)
--
-- Problem: Eriks INSERT i order_item gav fel 1048
-- "Column 'orderId' cannot be null". @orderId var tom.
-- (Samma sak hände med @testId i del B.)
--
-- Orsak: DataGrip-tillägget i VS Code håller inte samma session
-- mellan satserna. "Every line gets a new waiter who doesn't
-- remember anything."
-- ============================================================

-- 👉 Test: does the session survive? (run one line at a time in VS Code)
SET @x = 5;
SELECT @x;     -- resultat: NULL → sessionen hålls inte

-- 👉 Städa upp Eriks halvfärdiga order
ROLLBACK;
SELECT * FROM orders;                    -- hittade Eriks order (orderId 5)
DELETE FROM orders WHERE orderId = 5;    -- Eriks order borttagen

-- Lösning: Eriks del körs i DataGrip-appen,
-- som håller en session per konsol.
-- ============================================================


-- ------------------------------------------------------------
-- Quest 2: Erik wants too much 😈
-- 👉 Körs i DataGrip-appen, rad för rad!
-- ------------------------------------------------------------

START TRANSACTION;
-- "A new magic bubble opens for Erik."

INSERT INTO orders (customerId) VALUES (2);
SET @orderId = LAST_INSERT_ID();
-- "Erik's basket ticket is saved automatically. No guessing!"

SELECT @orderId;

INSERT INTO order_item (orderId, bookId, quantity) VALUES (@orderId, 2, 3);
-- "Erik grabs 3 Pippi books... but only 1 is on the shelf!"

UPDATE book SET stock = stock - 3 WHERE bookId = 2;
-- Felkod: 3819, Check constraint 'chk_book_stock' is violated
-- "Stock Counter: '1 - 3 = -2? MINUS books? STOP RIGHT THERE!' 🛡️"

-- Fråga: Vilket steg misslyckas, och med vilket fel?
-- Svar: Steg 4, UPDATE på stock, med fel 3819 (chk_book_stock).

SELECT * FROM orders;
-- Fråga: Finns Eriks order där?
-- Svar: Ja! Felet ångrade bara UPDATE-satsen, inte hela transaktionen.
-- "Plot twist: Erik's basket is still inside the bubble! 😱"

ROLLBACK;
-- Avsluta transaktionen så att ingenting av Eriks beställning sparas.
-- "UNDO! The bubble bursts, and Erik's basket vanishes into thin air. 💨"



-- Kontrollera att det blev så:
SELECT * FROM orders;       -- bara Annas order finns kvar
SELECT * FROM order_item;   -- bara Annas två rader
SELECT bookTitle, stock FROM book;   -- Pippi är fortfarande 1

-- ============================================================
-- Chapter 3 complete:
-- Anna: 1 happy customer with 3 books. 📚
-- Erik: 0 books, but the shop is still correct. 🛡️
-- "All or nothing. That's the magic of transactions!"
-- ============================================================
