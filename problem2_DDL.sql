-- =====================================================================
-- Lab 5 · PART II · Problem 2 — Library: Books, Members, Loans, Reviews
-- problem2_DDL.sql — DDL script (database creation)
-- Team: 2304053 Manuela Kalaydjian, 2304045 Sandra Tobia
-- Run it with the MySQL client:
--     mysql -u root -p < problem2_DDL.sql
-- The script starts with DROP DATABASE, so it can be re-run any time.
-- =====================================================================

DROP DATABASE IF EXISTS library;
CREATE DATABASE library CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE library;

-- ---------------------------------------------------------------------
-- 1) AUTHOR — the writers of the books
-- ---------------------------------------------------------------------
CREATE TABLE author (
    author_id   INT AUTO_INCREMENT,
    name        VARCHAR(80) NOT NULL,
    country     VARCHAR(50) NOT NULL,
    PRIMARY KEY (author_id)
) ENGINE = InnoDB;

-- ---------------------------------------------------------------------
-- 2) PUBLISHER — the companies that print the books
-- ---------------------------------------------------------------------
CREATE TABLE publisher (
    publisher_id INT AUTO_INCREMENT,
    name         VARCHAR(80) NOT NULL,
    country      VARCHAR(50) NOT NULL,
    PRIMARY KEY (publisher_id)
) ENGINE = InnoDB;

-- ---------------------------------------------------------------------
-- 3) CATEGORY — Fiction, Science, ...
-- ---------------------------------------------------------------------
CREATE TABLE category (
    category_id INT AUTO_INCREMENT,
    name        VARCHAR(50) NOT NULL,
    PRIMARY KEY (category_id)
) ENGINE = InnoDB;

-- ---------------------------------------------------------------------
-- 4) BOOK — every book belongs to one author, one publisher, one category
--    (foreign keys of Lab 4 kept, with ON DELETE CASCADE)
-- ---------------------------------------------------------------------
CREATE TABLE book (
    book_id      INT AUTO_INCREMENT,
    title        VARCHAR(120) NOT NULL,
    price        DECIMAL(7,2) NOT NULL,
    publish_year YEAR         NOT NULL,
    author_id    INT NOT NULL,
    publisher_id INT NOT NULL,
    category_id  INT NOT NULL,
    PRIMARY KEY (book_id),
    FOREIGN KEY (author_id)    REFERENCES author (author_id)       ON DELETE CASCADE,
    FOREIGN KEY (publisher_id) REFERENCES publisher (publisher_id) ON DELETE CASCADE,
    FOREIGN KEY (category_id)  REFERENCES category (category_id)   ON DELETE CASCADE
) ENGINE = InnoDB;

-- ---------------------------------------------------------------------
-- 5) MEMBER — the people subscribed to the library
-- ---------------------------------------------------------------------
CREATE TABLE member (
    member_id INT AUTO_INCREMENT,
    name      VARCHAR(80)  NOT NULL,
    email     VARCHAR(100) NOT NULL UNIQUE,
    join_date DATE         NOT NULL,
    PRIMARY KEY (member_id)
) ENGINE = InnoDB;

-- ---------------------------------------------------------------------
-- 6) LOAN — a member borrows a book; return_date NULL = still borrowed
--    (foreign keys of Lab 4 kept, with ON DELETE CASCADE)
-- ---------------------------------------------------------------------
CREATE TABLE loan (
    loan_id     INT AUTO_INCREMENT,
    book_id     INT NOT NULL,
    member_id   INT NOT NULL,
    loan_date   DATE NOT NULL,
    return_date DATE NULL,
    PRIMARY KEY (loan_id),
    FOREIGN KEY (book_id)   REFERENCES book (book_id)     ON DELETE CASCADE,
    FOREIGN KEY (member_id) REFERENCES member (member_id) ON DELETE CASCADE
) ENGINE = InnoDB;

-- ---------------------------------------------------------------------
-- 7) REVIEW — NEW in Lab 5: a member gives a book a rating from 1 to 5
--    - rating must be between 1 and 5            (CHECK)
--    - a member reviews a book at most once      (UNIQUE (book_id, member_id))
--    - deleting a book deletes all its reviews   (ON DELETE CASCADE)
-- ---------------------------------------------------------------------
CREATE TABLE review (
    review_id   INT AUTO_INCREMENT,
    book_id     INT NOT NULL,
    member_id   INT NOT NULL,
    rating      INT  NOT NULL,
    review_date DATE NOT NULL,
    PRIMARY KEY (review_id),
    UNIQUE (book_id, member_id),
    CHECK (rating BETWEEN 1 AND 5),
    FOREIGN KEY (book_id)   REFERENCES book (book_id)     ON DELETE CASCADE,
    FOREIGN KEY (member_id) REFERENCES member (member_id) ON DELETE CASCADE
) ENGINE = InnoDB;

-- ---------------------------------------------------------------------
-- BONUS: the view book_details = the join of BOOK, AUTHOR, PUBLISHER
-- and CATEGORY (the catalogue query of Lab 4, saved under a name).
-- The website pages F2.1 and F2.3 select from this view instead of
-- repeating the four-table join every time.
-- ---------------------------------------------------------------------
CREATE VIEW book_details AS
SELECT b.book_id,
       b.title,
       b.price,
       b.publish_year,
       a.name AS author_name,
       p.name AS publisher_name,
       c.category_id,
       c.name AS category_name
FROM book b
JOIN author    a ON a.author_id    = b.author_id
JOIN publisher p ON p.publisher_id = b.publisher_id
JOIN category  c ON c.category_id  = b.category_id;
