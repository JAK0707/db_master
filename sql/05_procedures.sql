-- =====================================================================
-- Stored procedures (business rules)
--   * max 3 active loans per member, 14-day loan period
--   * fine of 2.00 per day overdue
--   * only active members may borrow
-- =====================================================================
USE library_db;
DROP PROCEDURE IF EXISTS sp_borrow_book;
DROP PROCEDURE IF EXISTS sp_return_book;

DELIMITER $$

CREATE PROCEDURE sp_borrow_book(
    IN  p_member_id INT UNSIGNED,
    IN  p_book_id   INT UNSIGNED,
    OUT p_loan_id   INT UNSIGNED)
BEGIN
    DECLARE v_status VARCHAR(20);
    DECLARE v_active INT;
    DECLARE v_avail  INT;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    SELECT status INTO v_status FROM members WHERE member_id = p_member_id FOR UPDATE;
    IF v_status IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Member not found';
    ELSEIF v_status <> 'active' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Member is suspended';
    END IF;

    SELECT COUNT(*) INTO v_active FROM loans
     WHERE member_id = p_member_id AND returned_on IS NULL;
    IF v_active >= 3 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Loan limit reached (max 3 active loans)';
    END IF;

    SELECT available_copies INTO v_avail FROM books WHERE book_id = p_book_id FOR UPDATE;
    IF v_avail IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Book not found';
    ELSEIF v_avail < 1 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'No copies available for this book';
    END IF;

    INSERT INTO loans (book_id, member_id, loaned_on, due_on)
    VALUES (p_book_id, p_member_id, CURDATE(), DATE_ADD(CURDATE(), INTERVAL 14 DAY));
    SET p_loan_id = LAST_INSERT_ID();

    COMMIT;
END$$

CREATE PROCEDURE sp_return_book(
    IN  p_loan_id INT UNSIGNED,
    OUT p_fine    DECIMAL(8,2))
BEGIN
    DECLARE v_due DATE;
    DECLARE v_returned DATE;
    DECLARE v_found INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    SELECT COUNT(*), MAX(due_on), MAX(returned_on)
      INTO v_found, v_due, v_returned
      FROM loans WHERE loan_id = p_loan_id FOR UPDATE;

    IF v_found = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Loan not found';
    ELSEIF v_returned IS NOT NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Book already returned';
    END IF;

    SET p_fine = GREATEST(DATEDIFF(CURDATE(), v_due), 0) * 2.00;

    UPDATE loans SET returned_on = CURDATE(), fine_amount = p_fine
     WHERE loan_id = p_loan_id;

    COMMIT;
END$$

DELIMITER ;
