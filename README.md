# MySQL Library Management System

A complete relational database project in **pure SQL**: normalized schema, constraints, triggers,
stored procedures, views, least-privilege access and analytical queries, with automated tests and a
one-command Docker setup.

## Concepts demonstrated
| Area | Where |
|------|-------|
| Normalized design (3NF), M:N relationship, PK/FK/UNIQUE/CHECK constraints, indexes | `sql/01_schema.sql` |
| Triggers (stock sync, audit trail, defence-in-depth validation) | `sql/02_triggers.sql` |
| Seed data with relative dates | `sql/03_seed.sql` |
| Views (catalog, active & overdue loans, member summary) | `sql/04_views.sql` |
| Transactions, row locking (`FOR UPDATE`), error handling (`SIGNAL`, `RESIGNAL`) | `sql/05_procedures.sql` |
| Least-privilege user (`GRANT`) | `sql/06_security.sql` |
| Joins, CTEs, window functions (`RANK`, `SUM() OVER`), `NOT EXISTS` | `queries/analytics.sql` |
| Integration tests | `tests/run_tests.sh` |

## ER diagram
```mermaid
erDiagram
    MEMBERS ||--o{ LOANS : borrows
    BOOKS ||--o{ LOANS : "is loaned in"
    CATEGORIES ||--o{ BOOKS : classifies
    BOOKS ||--o{ BOOK_AUTHORS : has
    AUTHORS ||--o{ BOOK_AUTHORS : writes
    LOANS ||--o{ AUDIT_LOG : "logged by triggers"

    MEMBERS { int member_id PK
              varchar email UK
              enum status }
    BOOKS { int book_id PK
            char isbn UK
            int category_id FK
            smallint total_copies
            smallint available_copies }
    LOANS { int loan_id PK
            int book_id FK
            int member_id FK
            date due_on
            date returned_on
            decimal fine_amount }
```

## Business rules
- Loan period 14 days; max **3 active loans** per member; only **active** members can borrow
- Fine of **2.00 per day** overdue, calculated on return
- `available_copies` is maintained **only by triggers**, and a CHECK constraint keeps it <= `total_copies`
- Every borrow/return is written to `audit_log`

## Quick start

### Option A: Docker (no local MySQL needed)
```bash
docker compose up -d        # loads everything in ./sql on first start
docker exec -i library-mysql mysql -uroot -pexample library_db < queries/analytics.sql
```

### Option B: Local MySQL 8+
```bash
./setup.sh root              # prompts for the password for each file
mysql -u root -p library_db < queries/analytics.sql
```

### Try the procedures
```sql
USE library_db;
CALL sp_borrow_book(1, 4, @loan_id);   SELECT @loan_id;
CALL sp_return_book(@loan_id, @fine);  SELECT @fine;
CALL sp_borrow_book(2, 7, @x);         -- ERROR: No copies available for this book
SELECT * FROM audit_log ORDER BY log_id DESC LIMIT 5;
```

## Tests
```bash
MYSQL="mysql -u root -p'yourpassword'" ./tests/run_tests.sh
```
Covers: stock decrement/increment, unavailable book, suspended member, loan limit, fine
calculation, double-return, overdue view, audit trail and CHECK constraints (10 assertions).
The suite was run against MariaDB 10.11; the SQL uses standard MySQL 8 features, but run the tests on
your own MySQL to confirm.

## Security notes
- `docker-compose.yml` and `06_security.sql` contain **demo passwords**. Change them for any real use.
- The `library_app` user can `SELECT` and `EXECUTE` the two procedures, but cannot change data directly.

## Project structure
```
sql/         schema, triggers, seed, views, procedures, security (run in order)
queries/     analytics.sql
tests/       run_tests.sh
setup.sh     load all SQL files into a local server
docker-compose.yml
```

## Ideas for extension
- Reservations/holds queue, renewals, and per-category loan periods
- Partition `audit_log` by month; add full-text search on titles
- A small REST API (Flask/Express) that calls only the stored procedures

## License
MIT
