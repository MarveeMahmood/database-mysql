# my-practice-db 🏰

Mina övningar i kursen **Backend och databaser (MySQL)**.
Skrivna i DataGrip och VS Code, en övning per fil.

## Övningar

| Fil | Innehåll |
| --- | --- |
| `day1-exercises.sql` | Dag 1: SELECT, INSERT, UPDATE, DELETE |
| `slides-day2-exercises.sql` | Dag 2: övningar från föreläsningen |
| `ovning-1.sql` – `ovning-4.sql` | Övningar 1–4 |
| `ovning-4-normalisering.md` | Normalisering: 1NF, 2NF, 3NF |
| `cinestream.sql` / `cinestream.md` | CineStream: databas för en filmtjänst med JOIN |
| `vecka2-transaktioner-acid.sql` | Vecka 2: constraints, transaktioner och ACID 🎮 |

## Vecka 2 – gamified 🎮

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

## Verktyg

MySQL · DataGrip · VS Code · Git/GitHub