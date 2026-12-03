-- =====================================================================
-- Sample data (dates are relative to today so overdue demos always work)
-- =====================================================================
USE library_db;

INSERT INTO categories (name) VALUES
 ('Computer Science'), ('Fiction'), ('Science'), ('History'), ('Self-Help');

INSERT INTO authors (full_name, country) VALUES
 ('Abraham Silberschatz', 'USA'),         -- 1
 ('Andrew S. Tanenbaum',  'Netherlands'),  -- 2
 ('George Orwell',        'UK'),           -- 3
 ('Yuval Noah Harari',    'Israel'),       -- 4
 ('Carl Sagan',           'USA'),          -- 5
 ('James Clear',          'USA'),          -- 6
 ('Henry F. Korth',       'USA'),          -- 7
 ('Chetan Bhagat',        'India');        -- 8

INSERT INTO books (isbn, title, publication_year, category_id, total_copies, available_copies) VALUES
 ('9780078022159', 'Database System Concepts',   2019, 1, 3, 3),  -- 1
 ('9780133591620', 'Computer Networks',          2010, 1, 2, 2),  -- 2
 ('9780451524935', '1984',                       1949, 2, 2, 2),  -- 3
 ('9780062316097', 'Sapiens',                    2015, 4, 2, 2),  -- 4
 ('9780345539434', 'Cosmos',                     1980, 3, 2, 2),  -- 5
 ('9780735211292', 'Atomic Habits',              2018, 5, 2, 2),  -- 6
 ('9780136006633', 'Modern Operating Systems',   2014, 1, 1, 1),  -- 7
 ('9788129135520', 'Five Point Someone',         2004, 2, 2, 2),  -- 8
 ('9780321486813', 'Operating System Concepts',  2018, 1, 2, 2);  -- 9

INSERT INTO book_authors (book_id, author_id) VALUES
 (1,1),(1,7),(2,2),(3,3),(4,4),(5,5),(6,6),(7,2),(8,8),(9,1);

INSERT INTO members (full_name, email, phone, joined_on, status) VALUES
 ('Aarav Sharma',   'aarav@example.com',  '9810000001', DATE_SUB(CURDATE(), INTERVAL 400 DAY), 'active'),     -- 1
 ('Priya Singh',    'priya@example.com',  '9810000002', DATE_SUB(CURDATE(), INTERVAL 300 DAY), 'active'),     -- 2
 ('Rohan Gupta',    'rohan@example.com',  '9810000003', DATE_SUB(CURDATE(), INTERVAL 200 DAY), 'active'),     -- 3
 ('Simran Kaur',    'simran@example.com', '9810000004', DATE_SUB(CURDATE(), INTERVAL 150 DAY), 'active'),     -- 4
 ('Vikram Mehta',   'vikram@example.com', '9810000005', DATE_SUB(CURDATE(), INTERVAL 100 DAY), 'active'),     -- 5
 ('Neha Verma',     'neha@example.com',   '9810000006', DATE_SUB(CURDATE(), INTERVAL 90 DAY),  'active'),     -- 6
 ('Karan Malhotra', 'karan@example.com',  '9810000007', DATE_SUB(CURDATE(), INTERVAL 60 DAY),  'active'),     -- 7
 ('Dev Patel',      'dev@example.com',    '9810000008', DATE_SUB(CURDATE(), INTERVAL 30 DAY),  'suspended');  -- 8

-- Returned (historical) loans: ids 1-7
INSERT INTO loans (book_id, member_id, loaned_on, due_on, returned_on, fine_amount) VALUES
 (1, 1, DATE_SUB(CURDATE(), INTERVAL 40 DAY), DATE_SUB(CURDATE(), INTERVAL 26 DAY), DATE_SUB(CURDATE(), INTERVAL 22 DAY), 8.00),
 (2, 2, DATE_SUB(CURDATE(), INTERVAL 35 DAY), DATE_SUB(CURDATE(), INTERVAL 21 DAY), DATE_SUB(CURDATE(), INTERVAL 25 DAY), 0.00),
 (4, 6, DATE_SUB(CURDATE(), INTERVAL 50 DAY), DATE_SUB(CURDATE(), INTERVAL 36 DAY), DATE_SUB(CURDATE(), INTERVAL 40 DAY), 0.00),
 (1, 2, DATE_SUB(CURDATE(), INTERVAL 60 DAY), DATE_SUB(CURDATE(), INTERVAL 46 DAY), DATE_SUB(CURDATE(), INTERVAL 50 DAY), 0.00),
 (3, 1, DATE_SUB(CURDATE(), INTERVAL 70 DAY), DATE_SUB(CURDATE(), INTERVAL 56 DAY), DATE_SUB(CURDATE(), INTERVAL 60 DAY), 0.00),
 (6, 4, DATE_SUB(CURDATE(), INTERVAL 25 DAY), DATE_SUB(CURDATE(), INTERVAL 11 DAY), DATE_SUB(CURDATE(), INTERVAL 15 DAY), 0.00),
 (1, 5, DATE_SUB(CURDATE(), INTERVAL 80 DAY), DATE_SUB(CURDATE(), INTERVAL 66 DAY), DATE_SUB(CURDATE(), INTERVAL 70 DAY), 0.00);

-- Open loans: ids 8-13 (8 and 9 are overdue; book 7 has no copies left)
INSERT INTO loans (book_id, member_id, loaned_on, due_on) VALUES
 (3, 3, DATE_SUB(CURDATE(), INTERVAL 20 DAY), DATE_SUB(CURDATE(), INTERVAL 6 DAY)),
 (7, 5, DATE_SUB(CURDATE(), INTERVAL 30 DAY), DATE_SUB(CURDATE(), INTERVAL 16 DAY)),
 (1, 4, DATE_SUB(CURDATE(), INTERVAL 10 DAY), DATE_ADD(CURDATE(), INTERVAL 4 DAY)),
 (5, 1, DATE_SUB(CURDATE(), INTERVAL 5 DAY),  DATE_ADD(CURDATE(), INTERVAL 9 DAY)),
 (2, 3, DATE_SUB(CURDATE(), INTERVAL 8 DAY),  DATE_ADD(CURDATE(), INTERVAL 6 DAY)),
 (8, 7, DATE_SUB(CURDATE(), INTERVAL 3 DAY),  DATE_ADD(CURDATE(), INTERVAL 11 DAY));
