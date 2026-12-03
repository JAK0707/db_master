-- =====================================================================
-- Views
-- =====================================================================
USE library_db;

CREATE OR REPLACE VIEW v_book_catalog AS
SELECT b.book_id, b.isbn, b.title, c.name AS category,
       GROUP_CONCAT(a.full_name ORDER BY a.full_name SEPARATOR ', ') AS authors,
       b.total_copies, b.available_copies
FROM books b
JOIN categories c         ON c.category_id = b.category_id
LEFT JOIN book_authors ba ON ba.book_id = b.book_id
LEFT JOIN authors a       ON a.author_id = ba.author_id
GROUP BY b.book_id, b.isbn, b.title, c.name, b.total_copies, b.available_copies;

CREATE OR REPLACE VIEW v_active_loans AS
SELECT l.loan_id, m.full_name AS member, m.email, b.title, l.loaned_on, l.due_on
FROM loans l
JOIN members m ON m.member_id = l.member_id
JOIN books b   ON b.book_id   = l.book_id
WHERE l.returned_on IS NULL;

CREATE OR REPLACE VIEW v_overdue_loans AS
SELECT l.loan_id, m.full_name AS member, m.email, b.title, l.due_on,
       DATEDIFF(CURDATE(), l.due_on)        AS days_overdue,
       DATEDIFF(CURDATE(), l.due_on) * 2.00 AS fine_so_far
FROM loans l
JOIN members m ON m.member_id = l.member_id
JOIN books b   ON b.book_id   = l.book_id
WHERE l.returned_on IS NULL AND l.due_on < CURDATE();

CREATE OR REPLACE VIEW v_member_summary AS
SELECT m.member_id, m.full_name, m.status,
       COUNT(l.loan_id)                  AS total_loans,
       COALESCE(SUM(l.returned_on IS NULL), 0) AS active_loans,
       COALESCE(SUM(l.fine_amount), 0)   AS fines_paid_or_due
FROM members m
LEFT JOIN loans l ON l.member_id = m.member_id
GROUP BY m.member_id, m.full_name, m.status;
