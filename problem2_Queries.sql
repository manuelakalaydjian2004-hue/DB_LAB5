

USE library;

SELECT bd.title,
       bd.price,
       (SELECT AVG(price) FROM book) AS library_average_price
FROM book_details bd
WHERE bd.price > (SELECT AVG(price) FROM book)
ORDER BY bd.price DESC;


SELECT b.book_id, b.title, b.price
FROM book b
WHERE NOT EXISTS (SELECT *
                  FROM loan l
                  WHERE l.book_id = b.book_id)
ORDER BY b.book_id;


SELECT m.member_id, m.name, m.email
FROM member m
WHERE NOT EXISTS (SELECT *
                  FROM loan l
                  WHERE l.member_id = m.member_id)
ORDER BY m.member_id;


SELECT b.book_id, b.title
FROM book b
LEFT JOIN loan l ON l.book_id = b.book_id
WHERE l.loan_id IS NULL
ORDER BY b.book_id;

SELECT c.name AS category_name,
       bd.title,
       bd.price
FROM book_details bd
JOIN category c ON c.category_id = bd.category_id
WHERE bd.price = (SELECT MAX(x.price)
                  FROM book x
                  WHERE x.category_id = bd.category_id)
ORDER BY c.name;


SELECT c.name AS category_name,
       bd.title,
       bd.price,
       (SELECT ROUND(AVG(x.price), 2)
        FROM book x
        WHERE x.category_id = bd.category_id) AS category_average
FROM book_details bd
JOIN category c ON c.category_id = bd.category_id
WHERE bd.price > (SELECT AVG(x.price)
                  FROM book x
                  WHERE x.category_id = bd.category_id)
ORDER BY c.name, bd.price DESC;

SELECT ROUND(AVG(t.loans), 2) AS average_loans_per_member
FROM (SELECT COUNT(l.loan_id) AS loans
      FROM member m
      LEFT JOIN loan l ON l.member_id = m.member_id
      GROUP BY m.member_id) t;

SELECT m.member_id,
       m.name,
       COUNT(l.loan_id) AS loans
FROM member m
JOIN loan l ON l.member_id = m.member_id
GROUP BY m.member_id, m.name
HAVING COUNT(l.loan_id) > (SELECT AVG(t.loans)
                           FROM (SELECT COUNT(ll.loan_id) AS loans
                                 FROM member mm
                                 LEFT JOIN loan ll ON ll.member_id = mm.member_id
                                 GROUP BY mm.member_id) t)
ORDER BY loans DESC;

-- F2.4 (b) The authors who have at least one book that was borrowed
--          (EXISTS: a book of the author appears in loan).
SELECT a.author_id,
       a.name
FROM author a
WHERE EXISTS (SELECT *
              FROM book b
              JOIN loan l ON l.book_id = b.book_id
              WHERE b.author_id = a.author_id)
ORDER BY a.name;

-- ---------------------------------------------------------------------
-- F2.5 Reviews (LEFT JOIN, CASE, COALESCE, HAVING).
-- ---------------------------------------------------------------------
-- F2.5 (a) Every book with its number of reviews and its average rating
--          (0 if it has no review), and a label:
--          'Excellent' if the average is 4.5 or more,
--          'Good' if it is 3.5 or more, 'Fair' otherwise,
--          'No review' if the book has no review.
SELECT b.book_id,
       b.title,
       COUNT(r.review_id)                                AS num_reviews,
       COALESCE(ROUND(AVG(r.rating), 2), 0)              AS average_rating,
       CASE
           WHEN AVG(r.rating) IS NULL THEN 'No review'
           WHEN AVG(r.rating) >= 4.5  THEN 'Excellent'
           WHEN AVG(r.rating) >= 3.5  THEN 'Good'
           ELSE 'Fair'
       END AS label
FROM book b
LEFT JOIN review r ON r.book_id = b.book_id
GROUP BY b.book_id, b.title
ORDER BY average_rating DESC, b.title;

-- F2.5 (b) The books whose average rating is higher than the average of
--          all the ratings (the inner query is the average of every
--          row of review; HAVING filters the groups).
SELECT b.book_id,
       b.title,
       AVG(r.rating) AS average_rating
FROM book b
JOIN review r ON r.book_id = b.book_id
GROUP BY b.book_id, b.title
HAVING AVG(r.rating) > (SELECT AVG(rating) FROM review)
ORDER BY average_rating DESC;

-- ---------------------------------------------------------------------
-- F2.6 Countries and people (UNION, INTERSECT, EXCEPT).
-- ---------------------------------------------------------------------
-- F2.6 (a) The countries of the authors and of the publishers,
--          each country once.
SELECT country FROM author
UNION
SELECT country FROM publisher
ORDER BY country;

-- F2.6 (b) The countries that have both an author and a publisher.
SELECT country FROM author
INTERSECT
SELECT country FROM publisher
ORDER BY country;

-- F2.6 (c) The countries that have an author but no publisher.
SELECT country FROM author
EXCEPT
SELECT country FROM publisher
ORDER BY country;

-- F2.6 (d) One list with the names of the authors and of the members,
--          with a column type ('Author' or 'Member'), sorted by name.
SELECT name, 'Author' AS type
FROM author
UNION ALL
SELECT name, 'Member' AS type
FROM member
ORDER BY name;
