
DROP DATABASE IF EXISTS library;
CREATE DATABASE library CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE library;


CREATE TABLE author (
    author_id   INT AUTO_INCREMENT,
    name        VARCHAR(80) NOT NULL,
    country     VARCHAR(50) NOT NULL,
    PRIMARY KEY (author_id)
) ENGINE = InnoDB;


CREATE TABLE publisher (
    publisher_id INT AUTO_INCREMENT,
    name         VARCHAR(80) NOT NULL,
    country      VARCHAR(50) NOT NULL,
    PRIMARY KEY (publisher_id)
) ENGINE = InnoDB;

CREATE TABLE category (
    category_id INT AUTO_INCREMENT,
    name        VARCHAR(50) NOT NULL,
    PRIMARY KEY (category_id)
) ENGINE = InnoDB;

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

CREATE TABLE member (
    member_id INT AUTO_INCREMENT,
    name      VARCHAR(80)  NOT NULL,
    email     VARCHAR(100) NOT NULL UNIQUE,
    join_date DATE         NOT NULL,
    PRIMARY KEY (member_id)
) ENGINE = InnoDB;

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
