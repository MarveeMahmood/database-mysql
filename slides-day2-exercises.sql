-- 1. All books with title and author's last name
SELECT b.bookTitle, a.authorLastName
FROM book b
Join author a ON b.bookAuthorId = a.authorId;

-- 2. All books with title and category name
-- Expected: 10 rows
SELECT b.bookTitle, c.categoryName
FROM book b
JOIN category c ON b.bookCategoryId = c.categoryId;

-- 2. All books with title and category name

SELECT b.bookTitle, c.categoryName
FROM book b
JOIN category c ON b.bookCategoryId = c.categoryId;


-- 3. Title, author and category for all books (this means two joins and 10 rows 3 columns)
SELECT b.bookTitle, a.authorLastName, c.categoryName
FROM book b
JOIN author a ON b.bookAuthorId = a.authorId
JOIN category c ON b.bookCategoryID = c.categoryId;

-- 4. All books in the Fantasy category
SELECT b.bookTitle
FROM book b
JOIN category c ON b.bookCategoryId = c.categoryId
WHERE c.categoryName = 'Fantasy';

-- 5. Books by Astrid Lindgren that cost under 100 kr
SELECT b.bookTitle
FROM book b
JOIN author a ON b.bookAuthorId = a.authorId
WHERE a.authorLastName = 'Lindgren'
AND b.bookPrice <100;

-- 6. All categories and their books, even empty ones
SELECT c.categoryName, b.bookTitle
FROM category c
LEFT JOIN book b ON b.bookCategoryId = c.categoryId;

-- 7. Authors with no books
SELECT a.authorFirstName, a.authorLastName
FROM author a
LEFT JOIN book b ON b.bookAuthorId = a.authorId
WHERE b.bookId IS NULL;

-- 8. Customers who never ordered
SELECT cu.customerName
FROM customer cu
LEFT JOIN orders o ON o.orderCustomerId = cu.customerId
WHERE o.orderId IS NULL;

-- 9. All orders with customer name and date
SELECT o.orderId, cu.customerName, o.orderDate
FROM orders o
JOIN customer cu ON o.orderCustomerId = cu.customerId;

-- 10. Books that Erik Johansson bought
SELECT b.bookTitle, oi.itemQuantity
FROM customer cu
JOIN orders o ON o.orderCustomerId = cu.customerId
JOIN order_item oi ON oi.itemOrderId = o.orderId
JOIN book b ON b.bookId = oi.itemBookId
WHERE cu.customerName = 'Erik Johansson';

-- 11. Books in Roman or Biografi with IN, sorted by price
SELECT b.bookTitle, b.bookPrice, c.categoryName
FROM book b
JOIN category c ON b.bookCategoryId = c.categoryId
WHERE c.categoryName IN ('Roman', 'Biografi')
ORDER BY b.bookPrice;

-- 12. Add the book Moln by Karin Boye in Poesi
INSERT INTO book (bookTitle, bookPrice, bookAuthorId, bookCategoryId)
VALUES ('Moln', 110, 8, 5);

SELECT * FROM book WHERE bookTitle = 'Moln';
DELETE FROM book WHERE bookId = 12;

-- EXTRA: every order line with date, customer, book and quantity
SELECT o.orderDate, cu.customerName, b.bookTitle, oi.itemQuantity
FROM order_item oi
JOIN orders o ON oi.itemOrderId = o.orderId
JOIN customer cu ON o.orderCustomerId = cu.customerId
JOIN book b ON oi.itemBookId = b.bookId
ORDER BY o.orderDate;