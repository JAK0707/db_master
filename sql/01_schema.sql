-- =====================================================================
-- Library Management System - Schema
-- =====================================================================
DROP DATABASE IF EXISTS library_db;
CREATE DATABASE library_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE library_db;

CREATE TABLE members (
    member_id   INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    full_name   VARCHAR(100) NOT NULL,
    email       VARCHAR(120) NOT NULL,
    phone       VARCHAR(20),
    joined_on   DATE NOT NULL DEFAULT (CURRENT_DATE),
    status      ENUM('active','suspended') NOT NULL DEFAULT 'active',
    CONSTRAINT uq_members_email UNIQUE (email)
) ENGINE=InnoDB;

CREATE TABLE authors (
    author_id   INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    full_name   VARCHAR(100) NOT NULL,
    country     VARCHAR(60)
) ENGINE=InnoDB;

CREATE TABLE categories (
    category_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    name        VARCHAR(60) NOT NULL,
    CONSTRAINT uq_categories_name UNIQUE (name)
) ENGINE=InnoDB;

CREATE TABLE books (
    book_id          INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    isbn             CHAR(13) NOT NULL,
    title            VARCHAR(200) NOT NULL,
    publication_year SMALLINT UNSIGNED,
    category_id      INT UNSIGNED NOT NULL,
    total_copies     SMALLINT UNSIGNED NOT NULL DEFAULT 1,
    available_copies SMALLINT UNSIGNED NOT NULL DEFAULT 1,
    CONSTRAINT uq_books_isbn UNIQUE (isbn),
    CONSTRAINT fk_books_category FOREIGN KEY (category_id) REFERENCES categories(category_id),
    CONSTRAINT chk_books_copies CHECK (available_copies <= total_copies)
) ENGINE=InnoDB;
CREATE INDEX idx_books_title ON books (title);
CREATE INDEX idx_books_category ON books (category_id);

-- Many-to-many: a book can have several authors
CREATE TABLE book_authors (
    book_id   INT UNSIGNED NOT NULL,
    author_id INT UNSIGNED NOT NULL,
    PRIMARY KEY (book_id, author_id),
    CONSTRAINT fk_ba_book   FOREIGN KEY (book_id)   REFERENCES books(book_id)     ON DELETE CASCADE,
    CONSTRAINT fk_ba_author FOREIGN KEY (author_id) REFERENCES authors(author_id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE loans (
    loan_id      INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    book_id      INT UNSIGNED NOT NULL,
    member_id    INT UNSIGNED NOT NULL,
    loaned_on    DATE NOT NULL,
    due_on       DATE NOT NULL,
    returned_on  DATE NULL,
    fine_amount  DECIMAL(8,2) NOT NULL DEFAULT 0.00,
    CONSTRAINT fk_loans_book   FOREIGN KEY (book_id)   REFERENCES books(book_id),
    CONSTRAINT fk_loans_member FOREIGN KEY (member_id) REFERENCES members(member_id),
    CONSTRAINT chk_loans_dates CHECK (due_on >= loaned_on),
    CONSTRAINT chk_loans_fine  CHECK (fine_amount >= 0)
) ENGINE=InnoDB;
CREATE INDEX idx_loans_member_open ON loans (member_id, returned_on);
CREATE INDEX idx_loans_book ON loans (book_id);
CREATE INDEX idx_loans_due ON loans (due_on);

-- Written to by triggers
CREATE TABLE audit_log (
    log_id     BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    table_name VARCHAR(40) NOT NULL,
    action     VARCHAR(20) NOT NULL,
    record_id  INT UNSIGNED NOT NULL,
    details    VARCHAR(255),
    changed_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;
