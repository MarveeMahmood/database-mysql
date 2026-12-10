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
SET @testId = LAST_INSERT_ID();   -- sparar ordernumret, ingen gissning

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

-- ============================================================
-- GAME OVER: 8 attacks, 8 guards, 0 wins.
-- Nice try, but constraints have ruined all fun. 😄
-- ============================================================