-- 1. Get all books
SELECT * FROM book;
-- 2. Get only title and price of all books
SELECT bookTitle, bookPrice
FROM book;
-- 3. Get all books written by Astrid Lindgren
SELECT * FROM book
WHERE bookAuthor = 'Lindgren, Astrid';
-- 4. Get all books that cost more than 100 kr
SELECT * FROM book
WHERE bookPrice > 100;
-- 5. Show all books sorted by price, most expensive first
SELECT * FROM book
ORDER BY bookPrice DESC;
-- 6. Show each author once (no duplicates)
SELECT DISTINCT bookAuthor
FROM book;
