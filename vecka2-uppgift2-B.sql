-- Uppgift 2 · Två kassor samtidigt
-- Fil: vecka2-uppgift2-B.sql (Session B)
-- 🏦 BANK WARS · Session B: "Bob the Overwriter"

USE bank;

-- Vem är jag?
SELECT CONNECTION_ID(); -- 113
-- "Bob checks his name tag. Different from Sam? Good. No clones."

-- ============================================================
-- Del A · Ser B något som A inte har sparat?
-- ============================================================

-- Steg 3
SELECT balance FROM account WHERE accountId = 2;
-- Resultat: 500.00
-- "Bob tries to peek into Sam's bubble. He sees... nothing. 500 as always."

-- Steg 5
SELECT balance FROM account WHERE accountId = 2;
-- Resultat: 500.00

-- ============================================================
-- Del B · Ändras värdet mitt i en transaktion?
-- ============================================================

-- Steg 1
START TRANSACTION;
-- "Bob takes a PHOTO of the bank. 📸"

-- Steg 2
SELECT balance FROM account WHERE accountId = 1;
-- Resultat: 1000.00

-- Steg 4
SELECT balance FROM account WHERE accountId = 1;
-- Resultat: 1000.00
-- "Sam took 100 kr, but Bob still looks at his photo. Still 1000. Blissfully unaware."

-- Steg 5
COMMIT;
-- "Bob throws away the photo."

-- Steg 6
SELECT balance FROM account WHERE accountId = 1;
-- Resultat: 900.00
-- "Bob looks at reality. 'WHO TOOK 100 KR?!'"

SET SESSION TRANSACTION ISOLATION LEVEL READ COMMITTED;
-- "Bob switches from a photo to a LIVE camera. 🎥"

-- round 2
-- Steg 1
START TRANSACTION;

-- Steg 2
SELECT balance FROM account WHERE accountId = 1;
-- Resultat: 900.00

-- Steg 4
SELECT balance FROM account WHERE accountId = 1;

-- "Live camera: the number changes in front of Bob's eyes, mid-transaction! 😱"

-- Steg 5
COMMIT;

-- Steg 6
SELECT balance FROM account WHERE accountId = 1;
-- Resultat: 800.00

-- Fråga: Skriv upp vad B såg i steg 2, 4 och 6, båda gångerna.
-- Svar: REPEATABLE READ: 1000, 1000, 900. READ COMMITTED: 900, 800, 800.

-- Fråga: Vad är skillnaden mellan REPEATABLE READ och READ COMMITTED?
-- Svar: Med REPEATABLE READ ser B samma värde under hela transaktionen,
-- som en ögonblicksbild. Med READ COMMITTED ser B varje ny commit direkt,
-- så samma fråga kan ge olika svar (non-repeatable read).

-- Avsluta: tillbaka till standardnivån
SET SESSION TRANSACTION ISOLATION LEVEL REPEATABLE READ;
-- "Bob goes back to photos. Live TV was too stressful."

-- ============================================================
-- Del C · Två uttag samtidigt
-- ============================================================

-- round 1
-- Steg 2
START TRANSACTION;
-- Steg 4
SELECT balance FROM account WHERE accountId = 3;
-- Resultat: 200.00
-- "Bob also sees 200. Also thinks 200 - 150 = 50. Great minds..."

-- Steg 6
UPDATE account SET balance = 50 WHERE accountId = 3;
-- "Bob hits Sam's lock. He waits. And waits. 🕰️"

-- Steg 8
COMMIT;
-- "Bob writes 50 over Sam's 50. Nobody notices. The bank loses 150 kr."

SELECT balance FROM account WHERE accountId = 3; -- 50.00

-- Fråga: Vad hände i steg 6? Varför?
-- Svar: B fick vänta, eftersom A hade låst raden med sitt UPDATE.
-- När A körde COMMIT genomfördes B:s UPDATE.

-- Fråga: Hur mycket har tagits ut, och vad är saldot nu? Vad kallas problemet?
-- Svar: 300 kr har tagits ut men saldot är 50. B skrev över A:s ändring
-- med ett värde räknat från gammal data. Det kallas lost update.
-- "Sara got 300 kr from a 200 kr account. Sara is now a magician. 🎩"


-- round 2 · med FOR UPDATE
-- Steg 2
START TRANSACTION;

-- Steg 4
SELECT balance FROM account WHERE accountId = 3 FOR UPDATE;

-- Resultat när låset släpps: 50.00
-- "This time Bob has to wait BEFORE he even looks. Smart bank."

-- Steg 7
ROLLBACK;
-- "Bob sees 50. 50 < 150. Bob gives up. Sara keeps her 50. Justice."

-- Fråga: Vad hände nu i steg 4?
-- Svar: B väntade, eftersom A hade låst raden med FOR UPDATE.

-- Fråga: Vilket saldo såg B när låset släpptes? Uttag eller ROLLBACK?
-- Svar: 50.00. Det räcker inte till 150 kr, så B kör ROLLBACK.

-- round 3 · låt CHECK stoppa uttaget

-- Steg 2
START TRANSACTION;

-- Steg 4
UPDATE account SET balance = balance - 150 WHERE accountId = 3;

-- När A har committat: ERROR 3819, Check constraint 'chk_balance' is violated
-- "Bob's math starts from 50 this time: 50 - 150 = -100. The guard says NOPE. 🛡️"

-- Steg 6
ROLLBACK;

-- Fråga: Finns det ett annat sätt att skriva UPDATE så att CHECK-regeln
-- stoppar det andra uttaget?
-- Svar: Ja, räkna i databasen: balance = balance - 150.
-- Då utgår B från saldot efter A:s commit, 50 - 150 = -100,
-- och CHECK-regeln stoppar uttaget med fel 3819.


-- ============================================================
-- Del D · Diskutera
-- ============================================================

-- 1. Para ihop varje del (A, B, C) med en bokstav i ACID och förklara varför.
-- Del A, B och C handlar alla om Isolation: hur mycket samtidiga
-- transaktioner ser av varandra. Del A visar också Atomicity
-- (ROLLBACK ångrade allt). Varv 3 i del C visar Consistency
-- (CHECK stoppade ett negativt saldo).

-- 2. Ge ett exempel från en riktig app där del C hade kunnat hända.
-- Två kunder köper det sista exemplaret av en vara samtidigt,
-- eller två personer bokar samma plats på en konsert.

-- 3. Varför är SERIALIZABLE inte standardnivån i MySQL?
-- Den låser mycket mer, så transaktioner väntar oftare och det blir
-- fler låsningsfel. REPEATABLE READ är en balans mellan säkerhet och hastighet.

-- ============================================================
-- GAME OVER: Sam and Bob are fired. The database kept its job. 😄
