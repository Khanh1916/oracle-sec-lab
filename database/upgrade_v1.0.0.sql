-- ============================================================
-- OracleSecLab - Vulnerable Oracle Web Application
-- database/upgrade_v1.0.0.sql
-- Adds what a database created by v1.0.0 lacks, and keeps its data
-- ============================================================
-- v1.0.0 had no notification, exam and attendance pages and no home campus.
-- The Docker image runs this by itself. On a VM:
--   sqlplus dbs401_user/dbs401_pass@localhost:1539/XEPDB1 @database/upgrade_v1.0.0.sql
-- Challenge 4 is newer than v1.0.0 too: run vault.sql afterwards.
-- ============================================================
WHENEVER SQLERROR EXIT FAILURE ROLLBACK

DECLARE
    n NUMBER := 0;
BEGIN
    -- This script commits its rows at the very end, so if there are any, it is done.
    FOR t IN (SELECT table_name FROM USER_TABLES WHERE table_name = 'NOTIFICATIONS') LOOP
        EXECUTE IMMEDIATE 'SELECT COUNT(*) FROM NOTIFICATIONS' INTO n;
    END LOOP;
    IF n > 0 THEN
        RAISE_APPLICATION_ERROR(-20000, 'This database already has the portal tables.');
    END IF;

    SELECT COUNT(*) INTO n FROM USER_TAB_COLUMNS
     WHERE table_name = 'STUDENTS' AND column_name = 'CAMPUS';
    IF n = 0 THEN
        EXECUTE IMMEDIATE 'ALTER TABLE STUDENTS ADD (campus VARCHAR2(8) DEFAULT ''HN'')';
    END IF;

    -- Left behind when an earlier run of this script was interrupted.
    FOR t IN (SELECT table_name FROM USER_TABLES
               WHERE table_name IN ('NOTIFICATIONS', 'NOTIFICATION_READS', 'EXAMS', 'ATTENDANCE')) LOOP
        EXECUTE IMMEDIATE 'DROP TABLE ' || t.table_name || ' CASCADE CONSTRAINTS PURGE';
    END LOOP;
END;
/

@@schema_portal.sql
@@seed_portal.sql
COMMIT;

PROMPT Database upgraded from v1.0.0.
