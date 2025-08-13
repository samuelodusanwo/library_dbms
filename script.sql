-- Library Management Database Schema (MySQL 8+)
-- Demonstrates:
-- - 1:1  -> members ↔ library_cards
-- - 1:M  -> branches → members, branches → staff, books → copies
-- - M:N  -> books ↔ authors (book_authors), books ↔ categories (book_categories)

-- (Optional) create & use a database
CREATE DATABASE IF NOT EXISTS LibraryDB
  DEFAULT CHARACTER SET utf8mb4
  DEFAULT COLLATE utf8mb4_0900_ai_ci;
USE LibraryDB;

-- 1) Branches (library locations)
CREATE TABLE branches (
  branch_id     INT AUTO_INCREMENT PRIMARY KEY,
  name          VARCHAR(100) NOT NULL UNIQUE,
  address       VARCHAR(200) NOT NULL,
  phone         VARCHAR(30),
  created_at    TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- 2) Members (patrons)
CREATE TABLE members (
  member_id     INT AUTO_INCREMENT PRIMARY KEY,
  branch_id     INT NOT NULL,
  first_name    VARCHAR(60) NOT NULL,
  last_name     VARCHAR(60) NOT NULL,
  email         VARCHAR(120) NOT NULL UNIQUE,
  phone         VARCHAR(30),
  joined_at     DATE NOT NULL,
  status        ENUM('active','suspended','inactive') NOT NULL DEFAULT 'active',
  CONSTRAINT fk_members_branch
    FOREIGN KEY (branch_id) REFERENCES branches(branch_id)
    ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- 3) Library Cards (1:1 with members)
CREATE TABLE library_cards (
  card_id       INT AUTO_INCREMENT PRIMARY KEY,
  member_id     INT NOT NULL UNIQUE,   -- UNIQUE enforces 1:1
  issued_at     DATE NOT NULL,
  expires_at    DATE,
  CONSTRAINT fk_cards_member
    FOREIGN KEY (member_id) REFERENCES members(member_id)
    ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB;

-- 4) Staff (employees; each belongs to a branch)
CREATE TABLE staff (
  staff_id      INT AUTO_INCREMENT PRIMARY KEY,
  branch_id     INT NOT NULL,
  first_name    VARCHAR(60) NOT NULL,
  last_name     VARCHAR(60) NOT NULL,
  email         VARCHAR(120) NOT NULL UNIQUE,
  role          ENUM('librarian','assistant','manager','admin') NOT NULL,
  hired_at      DATE NOT NULL,
  CONSTRAINT fk_staff_branch
    FOREIGN KEY (branch_id) REFERENCES branches(branch_id)
    ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- 5) Publishers
CREATE TABLE publishers (
  publisher_id  INT AUTO_INCREMENT PRIMARY KEY,
  name          VARCHAR(150) NOT NULL UNIQUE
) ENGINE=InnoDB;

-- 6) Authors
CREATE TABLE authors (
  author_id     INT AUTO_INCREMENT PRIMARY KEY,
  first_name    VARCHAR(80) NOT NULL,
  last_name     VARCHAR(80) NOT NULL,
  -- Avoid exact-duplicate author rows
  CONSTRAINT uq_author_name UNIQUE (first_name, last_name)
) ENGINE=InnoDB;

-- 7) Categories (subjects/genres)
CREATE TABLE categories (
  category_id   INT AUTO_INCREMENT PRIMARY KEY,
  name          VARCHAR(80) NOT NULL UNIQUE
) ENGINE=InnoDB;

-- 8) Books (logical titles, not physical copies)
CREATE TABLE books (
  book_id           INT AUTO_INCREMENT PRIMARY KEY,
  isbn              VARCHAR(20) NOT NULL UNIQUE,
  title             VARCHAR(200) NOT NULL,
  publisher_id      INT,
  publication_year  YEAR,
  edition           VARCHAR(30),
  CONSTRAINT fk_books_publisher
    FOREIGN KEY (publisher_id) REFERENCES publishers(publisher_id)
    ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE=InnoDB;

-- 9) M:N Books ↔ Authors
CREATE TABLE book_authors (
  book_id      INT NOT NULL,
  author_id    INT NOT NULL,
  PRIMARY KEY (book_id, author_id),
  CONSTRAINT fk_ba_book
    FOREIGN KEY (book_id) REFERENCES books(book_id)
    ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT fk_ba_author
    FOREIGN KEY (author_id) REFERENCES authors(author_id)
    ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- 10) M:N Books ↔ Categories
CREATE TABLE book_categories (
  book_id      INT NOT NULL,
  category_id  INT NOT NULL,
  PRIMARY KEY (book_id, category_id),
  CONSTRAINT fk_bc_book
    FOREIGN KEY (book_id) REFERENCES books(book_id)
    ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT fk_bc_category
    FOREIGN KEY (category_id) REFERENCES categories(category_id)
    ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- 11) Copies (physical items of a book at a branch)
CREATE TABLE copies (
  copy_id      INT AUTO_INCREMENT PRIMARY KEY,
  book_id      INT NOT NULL,
  branch_id    INT NOT NULL,
  barcode      VARCHAR(40) NOT NULL UNIQUE,
  status       ENUM('available','on_loan','reserved','lost','damaged') NOT NULL DEFAULT 'available',
  acquired_at  DATE,
  CONSTRAINT fk_copies_book
    FOREIGN KEY (book_id) REFERENCES books(book_id)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT fk_copies_branch
    FOREIGN KEY (branch_id) REFERENCES branches(branch_id)
    ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- 12) Loans (who borrowed which copy)
CREATE TABLE loans (
  loan_id      INT AUTO_INCREMENT PRIMARY KEY,
  copy_id      INT NOT NULL,
  member_id    INT NOT NULL,
  loaned_at    DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  due_at       DATETIME NOT NULL,
  returned_at  DATETIME NULL,
  fine_amount  DECIMAL(8,2) NOT NULL DEFAULT 0.00,
  CONSTRAINT fk_loans_copy
    FOREIGN KEY (copy_id) REFERENCES copies(copy_id)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT fk_loans_member
    FOREIGN KEY (member_id) REFERENCES members(member_id)
    ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- 13) Reservations (holds on a title by member)
CREATE TABLE reservations (
  reservation_id  INT AUTO_INCREMENT PRIMARY KEY,
  book_id         INT NOT NULL,
  member_id       INT NOT NULL,
  status          ENUM('active','fulfilled','cancelled') NOT NULL DEFAULT 'active',
  reserved_at     DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  fulfilled_at    DATETIME NULL,
  CONSTRAINT fk_res_book
    FOREIGN KEY (book_id) REFERENCES books(book_id)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT fk_res_member
    FOREIGN KEY (member_id) REFERENCES members(member_id)
    ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- 14) Payments (settling fines)
CREATE TABLE payments (
  payment_id   INT AUTO_INCREMENT PRIMARY KEY,
  member_id    INT NOT NULL,
  amount       DECIMAL(8,2) NOT NULL,
  method       ENUM('cash','card','transfer') NOT NULL,
  paid_at      DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_pay_member
    FOREIGN KEY (member_id) REFERENCES members(member_id)
    ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;
