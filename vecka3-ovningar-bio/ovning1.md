# 🎬 Cinema Ljuset – Episode 1
**Övning 1 – ER-diagram, JOIN och transaktioner** · Databas: `bio`

> 🍿 Welcome to Cinema Ljuset! The popcorn is stale, the seats are sticky, and the database doesn't exist yet.
> You're the new database manager. Your job: draw the plans, test the rules, find out who booked what,
> and make sure nobody pays for a seat they never got.
> Easy, right? It's only money and angry customers. 😌

---

## 🗺️ Del A · Behind the Scenes (ER-diagram)

> 🎬 *The owner storms in:* "We have movies, halls and customers, but no database! Just draw something before the premiere."
> Sure. Because nothing says "well planned" like "just draw something". 🙄

**Uppgift (från PDF):** Biografen Ljuset ska få en databas. Läs ägarens beskrivning och gör uppgift 1–5.

### A1 · Entiteter och attribut
**Uppgift:** Lista entiteterna. Tumregel: entiteter är ofta substantiv. Vilka attribut har var och en?

**Mitt test:** *"Sparar vi flera fakta om det?"* Ja → entitet. Nej, bara ett värde → attribut.

| Entitet | Attribut |
|---|---|
| **movie** (film) | movieId (PK), movieTitle, movieMinutes, movieAgeLimit |
| **genre** | genreId (PK), genreName |
| **hall** (salong) | hallId (PK), hallName, hallSeats |
| **screening** (visning) | screeningId (PK), screeningMovieId (FK), screeningHallId (FK), screeningStart, screeningPrice, screeningSeatsLeft |
| **customer** (kund) | customerId (PK), customerName, customerEmail, customerBalance |
| **booking** (bokning) | bookingId (PK), bookingCustomerId (FK), bookingScreeningId (FK), bookingSeats, bookingCreatedAt |

> 💳 *"Presentkort" is not a table. Each customer has one gift card with one number on it.
> Building a whole table for one number is like building a whole cinema for one guest.
> Oh wait, Lilla salongen has 12 seats. Close enough. 🙃*

---

### A2 · Samband
**Uppgift:** Fyll i tabellen. Vilken sorts samband är det, och hur vet du det?

**Mitt test:** *"Kan en X ha många Y?"* och *"Kan en Y ha många X?"* Båda ja → N:M. Bara en ja → 1:N.

| Samband | Typ | Varför? |
|---|---|---|
| Film – Genre | **N:M** | En film kan ha flera genrer. En genre har många filmer. |
| Salong – Visning | **1:N** | En salong har många visningar. En visning sker i bara en salong. |
| Film – Visning | **1:N** | En film kan visas många gånger. En visning visar bara en film. |
| Kund – Visning | **N:M** | En kund kan boka många visningar. En visning kan bokas av många kunder. Löses med `booking`. |

> 🍿 *N:M needs a table in the middle, because the two sides can't store a list of each other.
> Just like real relationships: they only work with someone in between. 😮‍💨*

---

### A3 · ER-diagram
**Uppgift:** Rita ER-diagrammet: en ruta per tabell, PK och FK utmärkta, 1 och N vid linjerna.

![ER-diagram Cinema Ljuset](images/ovning1.drawio.png)

*Ritat i app.diagrams.net. N:M-sambanden (Film–Genre, Kund–Visning) är uppdelade i två 1:N via `movie_genre` och `booking`. N står alltid vid tabellen som har FK.*

---

### A4 · Kopplingstabell
**Uppgift:** Vilket samband behöver en kopplingstabell? Vad ska den heta och vilka kolumner får den?

**Svar:** Film – Genre (N:M). Tabellen heter **`movie_genre`**:

| Kolumn | Nyckel | Pekar på |
|---|---|---|
| `mgMovieId` | PK + FK | `movie(movieId)` |
| `mgGenreId` | PK + FK | `genre(genreId)` |

Primärnyckeln är **sammansatt** `(mgMovieId, mgGenreId)`, så samma film kan inte få samma genre två gånger.

> 🎭 *movie_genre is the matchmaker: it just pairs two IDs and stays out of the drama.
> Funny, since half the movies ARE drama. 🙄*

---

### A5 · Varför booking och inte en ren kopplingstabell?
**Uppgift:** Vad har en bokning som en ren kopplingstabell saknar? Varför får booking ett eget bookingId i stället för den sammansatta nyckeln (kund, visning)?

**Svar:**
1. **Egna fakta:** `bookingSeats` och `bookingCreatedAt`. En ren kopplingstabell sparar bara paret av id:n.
2. **Samma kund kan boka samma visning flera gånger.** Med nyckeln (kund, visning) skulle bokning nummer två stoppas med "duplicate key". Med eget `bookingId` blir varje bokning unik.
3. **Lätt att peka på en bokning:** ett nummer räcker för kvitto eller avbokning.

> 🎟️ *Every ticket needs its own number, because Anna WILL come back with six more friends.
> She always does. And she never brings popcorn for anyone. 🙄*

---

## 🔎 Söklogg
| Vad jag sökte | Var | Vad jag lärde mig |
|---|---|---|
| what is an entity in ER diagram | [Lucidchart – ER diagrams](https://www.lucidchart.com/pages/er-diagrams) | Entitet = sak vi sparar data om, attribut = en egenskap |
| primary key | [W3Schools – PRIMARY KEY](https://www.w3schools.com/sql/sql_primarykey.asp) | En PK kan bestå av flera kolumner (sammansatt) |
| foreign key | [W3Schools – FOREIGN KEY](https://www.w3schools.com/sql/sql_foreignkey.asp) | FK pekar på PK i en annan tabell |
| many to many junction table | [Wikipedia – Associative entity](https://en.wikipedia.org/wiki/Associative_entity) | N:M löses med en tabell i mitten |


