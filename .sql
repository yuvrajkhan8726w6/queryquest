-- QueryQuest: sample SQLite database for managing a small lending library.
-- Run: sqlite3 queryquest.db < queryquest.sql
PRAGMA foreign_keys = ON;
DROP VIEW IF EXISTS currently_borrowed;
DROP TABLE IF EXISTS loans;
DROP TABLE IF EXISTS books;
DROP TABLE IF EXISTS members;
CREATE TABLE members (
  member_id INTEGER PRIMARY KEY,
  display_name TEXT NOT NULL CHECK(length(trim(display_name)) > 0),
  joined_on TEXT NOT NULL DEFAULT (date('now'))
);
CREATE TABLE books (
  book_id INTEGER PRIMARY KEY,
  title TEXT NOT NULL,
  author TEXT NOT NULL,
  category TEXT NOT NULL,
  published_year INTEGER,
  copies_total INTEGER NOT NULL DEFAULT 1 CHECK(copies_total >= 0)
);
CREATE TABLE loans (
  loan_id INTEGER PRIMARY KEY,
  member_id INTEGER NOT NULL REFERENCES members(member_id),
  book_id INTEGER NOT NULL REFERENCES books(book_id),
  borrowed_on TEXT NOT NULL DEFAULT (date('now')),
  due_on TEXT NOT NULL,
  returned_on TEXT,
  CHECK(due_on >= borrowed_on),
  CHECK(returned_on IS NULL OR returned_on >= borrowed_on)
);
CREATE INDEX idx_loans_member ON loans(member_id);
CREATE INDEX idx_loans_book ON loans(book_id);
INSERT INTO members VALUES
 (1,'Aarav','2026-01-10'),(2,'Mira','2026-02-04'),(3,'Kabir','2026-02-18');
INSERT INTO books VALUES
 (1,'The Secret Garden','Frances Hodgson Burnett','Fiction',1911,3),
 (2,'A Brief History of Time','Stephen Hawking','Science',1988,2),
 (3,'The Blue Umbrella','Ruskin Bond','Fiction',1980,4),
 (4,'The Code Book','Simon Singh','Technology',1999,2),
 (5,'The Story of Maths','Anne Rooney','Mathematics',2013,1);
INSERT INTO loans VALUES
 (1,1,2,'2026-03-01','2026-03-15',NULL),
 (2,2,1,'2026-03-02','2026-03-16','2026-03-10'),
 (3,3,4,'2026-03-05','2026-03-19',NULL),
 (4,1,3,'2026-03-07','2026-03-21',NULL);
CREATE VIEW currently_borrowed AS
 SELECT l.loan_id,m.display_name AS member,b.title AS book_title,l.borrowed_on,l.due_on
 FROM loans l JOIN members m ON m.member_id=l.member_id
 JOIN books b ON b.book_id=l.book_id WHERE l.returned_on IS NULL;
-- Report 1: active loans
SELECT * FROM currently_borrowed ORDER BY due_on;
-- Report 2: loans per member
SELECT m.display_name,COUNT(l.loan_id) AS total_loans
 FROM members m LEFT JOIN loans l ON l.member_id=m.member_id
 GROUP BY m.member_id,m.display_name ORDER BY total_loans DESC;
-- Report 3: most borrowed titles
SELECT b.title,COUNT(l.loan_id) AS times_borrowed
 FROM books b LEFT JOIN loans l ON l.book_id=b.book_id
 GROUP BY b.book_id,b.title ORDER BY times_borrowed DESC;
-- Report 4: copies currently available
SELECT b.title,b.copies_total,
 b.copies_total-COUNT(l.loan_id) AS copies_available
 FROM books b LEFT JOIN loans l ON l.book_id=b.book_id AND l.returned_on IS NULL
 GROUP BY b.book_id,b.title,b.copies_total ORDER BY b.title;
