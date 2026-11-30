-- =====================================================================
-- Lab 5 · PART II · Problem 2 — Library: Books, Members, Loans, Reviews
-- problem2_DML.sql — seed data (INSERT)
-- Team: 2304053 Manuela Kalaydjian, 2304045 Sandra Tobia
-- Run it AFTER problem2_DDL.sql:
--     mysql -u root -p < problem2_DML.sql
-- The script starts with USE library; (run problem2_DDL.sql first).
-- =====================================================================

USE library;

-- ---------------------------------------------------------------------
-- AUTHORS
-- Required case: a country that has an author and no publisher
--                -> Lebanon (Hoda Barakat); there is no Lebanese publisher.
-- ---------------------------------------------------------------------
INSERT INTO author (author_id, name, country) VALUES
(1, 'Naguib Mahfouz',   'Egypt'),
(2, 'Hoda Barakat',     'Lebanon'),
(3, 'Agatha Christie',  'UK'),
(4, 'George Orwell',    'UK'),
(5, 'Carl Sagan',       'USA'),
(6, 'J.K. Rowling',     'UK'),
(7, 'Albert Hourani',   'UK'),
(8, 'Isaac Asimov',     'USA');

-- ---------------------------------------------------------------------
-- PUBLISHERS  (countries: Egypt, UK, USA — no Lebanon)
-- ---------------------------------------------------------------------
INSERT INTO publisher (publisher_id, name, country) VALUES
(1, 'Dar El Shorouk', 'Egypt'),
(2, 'Penguin Books',  'UK'),
(3, 'HarperCollins',  'USA'),
(4, 'Bloomsbury',     'UK');

-- ---------------------------------------------------------------------
-- CATEGORIES
-- ---------------------------------------------------------------------
INSERT INTO category (category_id, name) VALUES
(1, 'Fiction'),
(2, 'Science'),
(3, 'History'),
(4, 'Children');

-- ---------------------------------------------------------------------
-- BOOKS (10 books)
-- Required cases:
--   - a book that costs more than the average price of the library
--     (average = 290.00; Palace Walk 320, Cosmos 400, Pale Blue Dot 380,
--      A History of the Arab Peoples 450 are all above it)
--   - a category that has books with different prices
--     (Fiction: 320 / 250 / 180 / 200 — also Children: 220 / 240)
--   - books that are never borrowed (book 9 and book 10), needed by F2.2
-- ---------------------------------------------------------------------
INSERT INTO book (book_id, title, price, publish_year, author_id, publisher_id, category_id) VALUES
(1,  'Palace Walk',                        320.00, 1956, 1, 1, 1),
(2,  'Murder on the Orient Express',       250.00, 1934, 3, 2, 1),
(3,  'Nineteen Eighty-Four',               180.00, 1949, 4, 2, 1),
(4,  'Cosmos',                             400.00, 1980, 5, 3, 2),
(5,  'Pale Blue Dot',                      380.00, 1994, 5, 3, 2),
(6,  "Harry Potter and the Philosopher's Stone", 220.00, 1997, 6, 4, 4),
(7,  'Harry Potter and the Chamber of Secrets',  240.00, 1998, 6, 4, 4),
(8,  'The Tiller of Waters',               200.00, 1998, 2, 1, 1),
(9,  'A History of the Arab Peoples',      450.00, 1991, 7, 2, 3),
(10, 'The End of Eternity',                260.00, 1955, 8, 3, 2);

-- ---------------------------------------------------------------------
-- MEMBERS
-- Required case (F2.2b): a member who never borrowed a book -> Yousef Adel (5).
-- ---------------------------------------------------------------------
INSERT INTO member (member_id, name, email, join_date) VALUES
(1, 'Ahmed Hassan',   'ahmed.hassan@example.com',   '2024-01-15'),
(2, 'Mariam Ashraf',  'mariam.ashraf@example.com',  '2024-03-02'),
(3, 'Omar Khaled',    'omar.khaled@example.com',    '2024-05-20'),
(4, 'Salma Ibrahim',  'salma.ibrahim@example.com',  '2024-09-10'),
(5, 'Yousef Adel',    'yousef.adel@example.com',    '2025-01-05'),
(6, 'Nour Eldin',     'nour.eldin@example.com',     '2025-02-14');

-- ---------------------------------------------------------------------
-- LOANS (12 loans; return_date NULL = the book is still out)
-- Required case: a member who has more loans than the average member
--   average loans per member = 12 / 6 = 2.00
--   -> Ahmed (3), Mariam (3) and Salma (3) are above the average.
-- Books never borrowed: 9 and 10.
-- ---------------------------------------------------------------------
INSERT INTO loan (loan_id, book_id, member_id, loan_date, return_date) VALUES
(1,  1, 1, '2025-01-10', '2025-01-25'),
(2,  3, 1, '2025-02-01', '2025-02-15'),
(3,  4, 1, '2025-03-05', NULL),
(4,  2, 2, '2025-01-20', '2025-02-02'),
(5,  6, 2, '2025-02-10', '2025-03-01'),
(6,  8, 2, '2025-03-12', NULL),
(7,  4, 3, '2025-04-01', '2025-04-20'),
(8,  7, 3, '2025-05-15', '2025-06-02'),
(9,  2, 4, '2025-06-01', '2025-06-18'),
(10, 5, 4, '2025-07-07', '2025-07-30'),
(11, 1, 4, '2025-08-09', '2025-08-25'),
(12, 7, 6, '2025-09-01', NULL);

-- ---------------------------------------------------------------------
-- REVIEWS (10 reviews — at least 8 required)
-- Required cases:
--   - a book with at least 2 reviews of different ratings
--     -> Palace Walk (book 1): ratings 5 and 4
--   - a book whose average rating is higher than the average of ALL ratings
--     (average of all ratings = 3.9;
--      Palace Walk 4.5, Cosmos 5.0, Philosopher's Stone 4.5, Chamber of Secrets 4.0)
--   - books without review -> Pale Blue Dot, The Tiller of Waters,
--     A History of the Arab Peoples, The End of Eternity (needed by F2.5)
--   - every label of F2.5 appears: Excellent (4.5+), Good (4.0),
--     Fair (2.5, 2.0), No review (books 5, 8, 9, 10)
-- ---------------------------------------------------------------------
INSERT INTO review (review_id, book_id, member_id, rating, review_date) VALUES
(1,  1, 1, 5, '2025-01-26'),
(2,  1, 2, 4, '2025-02-03'),
(3,  2, 2, 3, '2025-02-05'),
(4,  2, 4, 2, '2025-06-20'),
(5,  4, 1, 5, '2025-03-10'),
(6,  4, 3, 5, '2025-04-22'),
(7,  6, 2, 4, '2025-03-03'),
(8,  6, 3, 5, '2025-06-05'),
(9,  3, 1, 2, '2025-02-16'),
(10, 7, 4, 4, '2025-09-15');
