-- =====================================================================
-- Least-privilege application user (change the password before real use!)
-- The app can read tables/views and call procedures, but cannot modify
-- data directly or drop anything.
-- =====================================================================
CREATE USER IF NOT EXISTS 'library_app'@'%' IDENTIFIED BY 'ChangeMe_Str0ng!';
GRANT SELECT  ON library_db.* TO 'library_app'@'%';
GRANT EXECUTE ON PROCEDURE library_db.sp_borrow_book TO 'library_app'@'%';
GRANT EXECUTE ON PROCEDURE library_db.sp_return_book TO 'library_app'@'%';
FLUSH PRIVILEGES;
