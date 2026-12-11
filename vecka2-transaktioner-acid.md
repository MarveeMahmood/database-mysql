#  | Vecka 2: constraints, transaktioner och ACID 🎮 |

## `vecka2-transaktioner-acid.sql` – gamified 🎮

To make the rules easier to remember, I turned the Vecka 2 tasks into a game:

- **Del A – Build the castle:** every table is a room, and every constraint is a guard.
- **Del B – The hacker attacks:** I try to break every rule, and each guard stops me with an error code.
- **Del C – The order:** Anna's order goes through with COMMIT, and Erik's fails and is undone with ROLLBACK.
- **Uppgift 2 – Two cash desks:** two sessions work at the same time to show isolation, locks and lost update.

The comments in the code are in Swedish (instructions from the task) and English (the game story).

### Guards and error codes

| Guard | Constraint | Felkod |
| --- | --- | --- |
| Name Guard | NOT NULL | 1048 |
| Twin Hunter | UNIQUE | 1062 |
| Price Inspector, Stock Counter, Status Police, Quantity Judge | CHECK | 3819 |
| Guest List Bouncer | FOREIGN KEY | 1452 |
| The BOSS (History Keeper) | ON DELETE RESTRICT | 1451 |

*Nice try, but constraints have ruined all fun.* 😄

## Problemlösning 🔧

### The forgetful waiter 🤵
DataGrip-tillägget i VS Code håller inte samma session mellan satserna.
Test: `SET @x = 5;` och sedan `SELECT @x;` gav **NULL**.

> "Every line gets a new waiter who doesn't remember anything."

| Problem | Hur jag hittade det | Lösning |
| --- | --- | --- |
| `@testId` blev NULL i del B, så testordern togs inte bort | `SELECT * FROM orders;` visade att testordern (orderId 2) låg kvar | Tog bort den för hand: `DELETE FROM orders WHERE orderId = 2;` |
| Anna försvann i del B | Annas order i del C gav fel **1452** (kund 1 fanns inte) | BOSS-raden kördes igen när Anna inte hade någon order, så RESTRICT skyddade henne inte. Anna lades in igen med `customerId = 1`. |
| `@orderId` blev NULL för Erik i del C (fel **1048**) | `SET @x = 5;` + `SELECT @x;` gav NULL | Eriks transaktion kördes i **DataGrip-appen**, som håller en session per konsol. |
| `CREATE DATABASE` gav fel **1064** | Flera satser kördes samtidigt | En sats i taget, med tomma rader emellan. |
| Fel **1049** "Unknown database 'shop'" | Filen var kopplad till `shop`, som just raderats | Bytte till `@localhost`, skapade `shop` igen, kopplade tillbaka. |

### Vad jag lärde mig 🧠
- RESTRICT skyddar bara en kund som **har** ordrar.
- Variabler (`@...`) och transaktioner kräver **samma session**.
- Ett nummer skrivet för hand fungerar alltid, men läs det från din egen `SELECT`, inte från facit.
- Kontrollera **alla tabeller** efter ett test.

## Verktyg

MySQL · DataGrip · VS Code · Git/GitHub