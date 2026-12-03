-- =====================================================================
-- Example analytical queries: joins, aggregates, CTEs, window functions
-- Run with:  mysql -u root -p library_db < queries/analytics.sql
-- =====================================================================
USE library_db;

-- 1. Book catalog with authors and availability
SELECT * FROM v_book_catalog ORDER BY title;

-- 2. Most borrowed books, ranked (window function)
SELECT title, loan_count,
       RANK() OVER (ORDER BY loan_count DESC) AS popularity_rank
FROM (
    SELECT b.title, COUNT(l.loan_id) AS loan_count
    FROM books b LEFT JOIN loans l ON l.book_id = b.book_id
    GROUP BY b.book_id, b.title
) t
ORDER BY popularity_rank, title;

-- 3. Overdue loans with running fine
SELECT * FROM v_overdue_loans ORDER BY days_overdue DESC;

-- 4. Loans per category (CTE)
WITH category_loans AS (
    SELECT c.name AS category, COUNT(l.loan_id) AS loans
    FROM categories c
    LEFT JOIN books b ON b.category_id = c.category_id
    LEFT JOIN loans l ON l.book_id = b.book_id
    GROUP BY c.category_id, c.name
)
SELECT category, loans,
       ROUND(100 * loans / SUM(loans) OVER (), 1) AS pct_of_all_loans
FROM category_loans
ORDER BY loans DESC;

-- 5. Members with more than one loan and their fines
SELECT * FROM v_member_summary WHERE total_loans > 1 ORDER BY total_loans DESC;

-- 6. Books that have never been borrowed
SELECT b.title
FROM books b
WHERE NOT EXISTS (SELECT 1 FROM loans l WHERE l.book_id = b.book_id);

-- 7. Authors ranked by total loans of their books
SELECT a.full_name, COUNT(l.loan_id) AS loans
FROM authors a
JOIN book_authors ba ON ba.author_id = a.author_id
LEFT JOIN loans l    ON l.book_id = ba.book_id
GROUP BY a.author_id, a.full_name
ORDER BY loans DESC, a.full_name;

-- 8. Try the business procedures (uncomment):
-- CALL sp_borrow_book(1, 4, @loan_id);  SELECT @loan_id;
-- CALL sp_return_book(@loan_id, @fine); SELECT @fine;
-- SELECT * FROM audit_log ORDER BY log_id DESC LIMIT 5;
