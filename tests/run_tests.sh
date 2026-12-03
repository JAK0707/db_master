#!/usr/bin/env bash
# Integration tests. Reloads the DB, then checks the business rules.
# Usage: MYSQL="mysql -u root -p'secret'" ./tests/run_tests.sh   (add -h etc. as needed)
cd "$(dirname "$0")/.."
MYSQL="${MYSQL:-mysql -u root}"
pass=0; fail=0

for f in sql/0[1-5]*.sql; do $MYSQL < "$f" || { echo "failed loading $f"; exit 2; }; done

q()   { $MYSQL -N -B library_db -e "$1" 2>&1; }
ok()  { echo "PASS: $1"; pass=$((pass+1)); }
bad() { echo "FAIL: $1  (got: $2)"; fail=$((fail+1)); }
expect_eq()  { [ "$2" = "$3" ] && ok "$1" || bad "$1" "$3"; }
expect_err() { echo "$2" | grep -qiE "$3" && ok "$1" || bad "$1" "$2"; }

# T1: successful borrow reduces available copies
before=$(q "SELECT available_copies FROM books WHERE book_id=4")
q "CALL sp_borrow_book(1,4,@l)" >/dev/null
after=$(q "SELECT available_copies FROM books WHERE book_id=4")
expect_eq "borrow decrements available copies" "$((before-1))" "$after"

# T2: no copies left (book 7 has a single copy on loan)
expect_err "borrowing an unavailable book fails" "$(q 'CALL sp_borrow_book(2,7,@l)')" "No copies available"

# T3: suspended member
expect_err "suspended member cannot borrow" "$(q 'CALL sp_borrow_book(8,1,@l)')" "suspended"

# T4: 3-loan limit (member 3 already has 2 open loans)
q "CALL sp_borrow_book(3,6,@l)" >/dev/null
expect_err "loan limit of 3 is enforced" "$(q 'CALL sp_borrow_book(3,9,@l)')" "Loan limit"

# T5: overdue return computes fine (loan 8 is 6 days overdue => 12.00) and restores the copy
before=$(q "SELECT available_copies FROM books WHERE book_id=3")
q "CALL sp_return_book(8,@f)" >/dev/null
fine=$(q "SELECT fine_amount FROM loans WHERE loan_id=8")
after=$(q "SELECT available_copies FROM books WHERE book_id=3")
expect_eq "overdue fine is 2.00/day" "12.00" "$fine"
expect_eq "return increments available copies" "$((before+1))" "$after"

# T6: double return
expect_err "returning twice fails" "$(q 'CALL sp_return_book(8,@f)')" "already returned"

# T7: overdue view (only loan 9 remains overdue)
expect_eq "overdue view shows remaining overdue loan" "1" "$(q 'SELECT COUNT(*) FROM v_overdue_loans')"

# T8: audit trail written by triggers
expect_eq "audit log has RETURN entry" "1" "$(q "SELECT COUNT(*) FROM audit_log WHERE action='RETURN' AND record_id=8")"

# T9: CHECK constraint stops inconsistent stock
expect_err "available_copies cannot exceed total" "$(q 'UPDATE books SET available_copies=99 WHERE book_id=1')" "check|constraint"

echo "-----"; echo "passed: $pass  failed: $fail"
[ "$fail" -eq 0 ]
