# Övning 4 – Normalisering (spelbutik)

## Part A – Anomalies (task 1)
- **Update:** Anna's email is on several rows (1001, 1003). If we forget one, the data contradicts itself.
- **Insert:** a new game can't be added until someone buys it, because games only exist inside orders.
- **Delete:** deleting order 1002 also deletes the fact that Erik Lund is a customer.

## Part B – 1NF (tasks 2–3)
**Why it breaks 1NF:** the columns Produkter, Priser, Antal and Kategori hold several values in one cell.

**New table:** one row per order + product.
**Primary key = (OrderID, Produkt)**

| OrderID | Orderdatum | Kund | Epost | Stad | Postnr | Produkt | Pris | Antal | Kategori |
|---|---|---|---|---|---|---|---|---|---|
| 1001 | 2025-03-01 | Anna Svensson | anna@mail.se | Stockholm | 11122 | Zelda | 599 | 1 | Äventyr |
| 1001 | 2025-03-01 | Anna Svensson | anna@mail.se | Stockholm | 11122 | FIFA 25 | 699 | 2 | Sport |
| 1002 | 2025-03-02 | Erik Lund | erik@mail.se | Malmö | 21145 | FIFA 25 | 699 | 1 | Sport |
| 1003 | 2025-03-05 | Anna Svensson | anna@mail.se | Stockholm | 11122 | Minecraft | 299 | 3 | Sandlåda |
| 1004 | 2025-03-07 | Sara Ali | sara@mail.se | Malmö | 21145 | Zelda | 599 | 1 | Äventyr |
| 1004 | 2025-03-07 | Sara Ali | sara@mail.se | Malmö | 21145 | Minecraft | 299 | 1 | Sandlåda |
| 1004 | 2025-03-07 | Sara Ali | sara@mail.se | Malmö | 21145 | Tetris | 99 | 2 | Pussel |

## Part C – 2NF (tasks 4–5)
- **Depends only on OrderID:** Orderdatum, Kund, Epost, Stad, Postnr
- **Depends only on Produkt:** Pris, Kategori
- **Depends on both:** Antal

**2NF tables:**
- `ordrar` (**OrderID**, Orderdatum, Kund, Epost, Stad, Postnr)
- `produkter` (**Produkt**, Pris, Kategori)
- `orderrader` (**OrderID, Produkt**, Antal)

## Part D – 3NF (tasks 6–7)
**Transitive dependencies left:**
- OrderID → Kund → Epost, Stad, Postnr (customer info belongs to the customer, not the order)
- Postnr → Stad (the same postcode always gives the same city)
- Kategori is moved out so it can't be spelled differently

**3NF tables:**
| Table | Columns |
|---|---|
| postorter | **postnr**, stad |
| kunder | **id**, namn, epost, postnr (FK) |
| ordrar | **id**, orderdatum, kund_id (FK) |
| kategorier | **id**, namn |
| produkter | **id**, namn, pris, kategori_id (FK) |
| orderrader | **order_id, produkt_id** (both FK), antal |

## ER diagram
```mermaid
erDiagram
  POSTORTER ||--o{ KUNDER : "has"
  KUNDER ||--o{ ORDRAR : "places"
  ORDRAR ||--|{ ORDERRADER : "contains"
  PRODUKTER ||--o{ ORDERRADER : "appears in"
  KATEGORIER ||--o{ PRODUKTER : "groups"
```

## Task 11 – Anna's email
Before: change it on every row with Anna (2+ rows). After: change it on **1 row** in `kunder`.

## Task 13 – Discussion: price in orderrader?
If the price is only in `produkter` and a game gets cheaper, old orders suddenly show a lower total. That's wrong for history and bookkeeping. Real shops save the **price at the time of purchase** in `orderrader` (for example `pris_vid_kop`). It looks like repetition, but it's a different fact: *what it costs now* vs *what the customer paid then*.