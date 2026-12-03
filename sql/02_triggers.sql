-- =====================================================================
-- Triggers: keep available_copies in sync and write an audit trail
-- =====================================================================
USE library_db;
DROP TRIGGER IF EXISTS trg_loans_before_insert;
DROP TRIGGER IF EXISTS trg_loans_after_insert;
DROP TRIGGER IF EXISTS trg_loans_after_update;

DELIMITER $$

-- Defence in depth: refuse a new open loan if no copy is available
CREATE TRIGGER trg_loans_before_insert
BEFORE INSERT ON loans FOR EACH ROW
BEGIN
    IF NEW.returned_on IS NULL THEN
        IF (SELECT available_copies FROM books WHERE book_id = NEW.book_id) < 1 THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'No copies available for this book';
        END IF;
    END IF;
END$$

CREATE TRIGGER trg_loans_after_insert
AFTER INSERT ON loans FOR EACH ROW
BEGIN
    IF NEW.returned_on IS NULL THEN
        UPDATE books SET available_copies = available_copies - 1 WHERE book_id = NEW.book_id;
    END IF;
    INSERT INTO audit_log (table_name, action, record_id, details)
    VALUES ('loans', 'BORROW', NEW.loan_id,
            CONCAT('member ', NEW.member_id, ' borrowed book ', NEW.book_id));
END$$

CREATE TRIGGER trg_loans_after_update
AFTER UPDATE ON loans FOR EACH ROW
BEGIN
    IF OLD.returned_on IS NULL AND NEW.returned_on IS NOT NULL THEN
        UPDATE books SET available_copies = available_copies + 1 WHERE book_id = NEW.book_id;
        INSERT INTO audit_log (table_name, action, record_id, details)
        VALUES ('loans', 'RETURN', NEW.loan_id,
                CONCAT('book ', NEW.book_id, ' returned, fine ', NEW.fine_amount));
    END IF;
END$$

DELIMITER ;
