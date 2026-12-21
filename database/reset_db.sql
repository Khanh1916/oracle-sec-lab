-- ============================================================
-- OracleSecLab - Vulnerable Oracle Web Application
-- database/reset_db.sql
-- Reset all database tables to initial baseline state
-- ============================================================
-- ⚠️  WARNING: This truncates all tables and purges application data!
-- Usage:
--   sqlplus dbs401_user/dbs401_pass@localhost:1539/XEPDB1 @database/reset_db.sql
-- ============================================================

PROMPT ================================================
PROMPT  OracleSecLab - Database Reset Routine
PROMPT  WARNING: This will TRUNCATE and DELETE all lab data!
PROMPT ================================================

-- Content tables. CASCADE is required: Oracle refuses to truncate a table that
-- enabled foreign keys point at (ORA-02266), even when the child is empty.
-- It also clears STUDENTS, ENROLLMENTS, EXAMS and ATTENDANCE.
TRUNCATE TABLE USERS   CASCADE;
TRUNCATE TABLE COURSES CASCADE;
TRUNCATE TABLE NOTIFICATION_READS;
TRUNCATE TABLE NOTIFICATIONS;
TRUNCATE TABLE AUDIT_LOGS;

-- Challenge tables
TRUNCATE TABLE FLAG_ARCHIVE;
TRUNCATE TABLE SYSTEM_HINTS;
TRUNCATE TABLE FAKE_FLAGS;
TRUNCATE TABLE CONFIG_STORE;
TRUNCATE TABLE ADMIN_SECRETS;
TRUNCATE TABLE FLAGS;
-- PLSQL_VAULT belongs to DBS401_VAULT; rerun vault.sql to restore it.

-- Restart every identity column at 1. seed.sql relies on this: the seeded
-- AUDIT_LOGS rows belong to user_id 1, which must be the admin again.
BEGIN
    FOR c IN (SELECT table_name, column_name FROM USER_TAB_IDENTITY_COLS) LOOP
        EXECUTE IMMEDIATE 'ALTER TABLE ' || c.table_name || ' MODIFY ' || c.column_name
                       || ' GENERATED ALWAYS AS IDENTITY (START WITH 1)';
    END LOOP;
END;
/

PROMPT Tables successfully cleared.
PROMPT Next steps:
PROMPT   sqlplus dbs401_user/dbs401_pass@localhost:1539/XEPDB1 @database/seed.sql
PROMPT   sqlplus dbs401_user/dbs401_pass@localhost:1539/XEPDB1 @database/fix_refs.sql
PROMPT   sqlplus sys/YOUR_PASSWORD@localhost:1539/XEPDB1 as sysdba @database/vault.sql dbs401_user
PROMPT   php database/init_passwords.php
PROMPT If RANDOMIZE_FLAGS=1, restart the web container to generate new flags.
