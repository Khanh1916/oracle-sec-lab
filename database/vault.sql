-- ============================================================
-- OracleSecLab - Vulnerable Oracle Web Application
-- database/vault.sql
-- Challenge 4: creates the DBS401_VAULT schema (flag table + function)
-- ============================================================
-- Run as SYS or SYSTEM, AFTER schema.sql and seed.sql. The argument is the
-- application user:
--   sqlplus sys/YOUR_PASSWORD@localhost:1539/XEPDB1 as sysdba @database/vault.sql dbs401_user
--
-- Why a separate schema: the application user can be made to read any table it
-- owns through the Challenge 1 injection in search.php. It only gets EXECUTE on
-- FN_COURSE_LOOKUP, so Flag 4 is reachable by injecting into that function,
-- which runs with the rights of DBS401_VAULT (definer's rights).
--
-- Safe to rerun: it restores the default Flag 4, unless the instance generated its
-- own flags (RANDOMIZE_FLAGS=1). A database created before this script existed is
-- migrated. In both of these cases Flag 4 keeps the value it already had.
-- ============================================================
WHENEVER SQLERROR EXIT FAILURE ROLLBACK
SET VERIFY OFF
SET FEEDBACK OFF
DEFINE app_user = &1

DECLARE
    app    CONSTANT VARCHAR2(128) := UPPER('&app_user');
    v_flag VARCHAR2(256);
    n      NUMBER;
BEGIN
    -- The account cannot log in: no password and no CREATE SESSION.
    SELECT COUNT(*) INTO n FROM ALL_USERS WHERE username = 'DBS401_VAULT';
    IF n = 0 THEN
        EXECUTE IMMEDIATE 'CREATE USER DBS401_VAULT NO AUTHENTICATION
                           DEFAULT TABLESPACE USERS QUOTA UNLIMITED ON USERS';
    END IF;

    SELECT COUNT(*) INTO n FROM ALL_TABLES
     WHERE owner = 'DBS401_VAULT' AND table_name = 'PLSQL_VAULT';
    IF n = 0 THEN
        EXECUTE IMMEDIATE 'CREATE TABLE DBS401_VAULT.PLSQL_VAULT (
                               vault_id    NUMBER PRIMARY KEY,
                               label       VARCHAR2(64),
                               secret_flag VARCHAR2(256))';
    END IF;

    -- Older databases kept the table and the function in the application schema.
    SELECT COUNT(*) INTO n FROM ALL_TABLES
     WHERE owner = app AND table_name = 'PLSQL_VAULT';
    IF n > 0 THEN
        EXECUTE IMMEDIATE 'SELECT MAX(secret_flag) FROM ' || app || '.PLSQL_VAULT
                            WHERE label = ''CHALLENGE_4''' INTO v_flag;
        EXECUTE IMMEDIATE 'DROP TABLE ' || app || '.PLSQL_VAULT PURGE';
    END IF;
    SELECT COUNT(*) INTO n FROM ALL_OBJECTS
     WHERE owner = app AND object_name = 'FN_COURSE_LOOKUP' AND object_type = 'FUNCTION';
    IF n > 0 THEN
        EXECUTE IMMEDIATE 'DROP FUNCTION ' || app || '.FN_COURSE_LOOKUP';
    END IF;
    EXECUTE IMMEDIATE 'DELETE FROM ' || app || '.CONFIG_STORE WHERE config_key = ''runtime_flag4''';

    -- Generated flags: the organizer's list in DBS401_RUNTIME must stay correct.
    EXECUTE IMMEDIATE 'SELECT COUNT(*) FROM ' || app || '.CONFIG_STORE
                        WHERE config_key = ''runtime_flags_done'' AND config_value = ''1''' INTO n;
    IF n > 0 AND v_flag IS NULL THEN
        EXECUTE IMMEDIATE 'SELECT MAX(secret_flag) FROM DBS401_VAULT.PLSQL_VAULT
                            WHERE label = ''CHALLENGE_4''' INTO v_flag;
    END IF;

    -- The real flag is the CHALLENGE_4 row. The DECOY row has the same shape, so
    -- "UNION SELECT secret_flag FROM PLSQL_VAULT" returns two rows and raises
    -- TOO_MANY_ROWS: the attacker must select a single row.
    EXECUTE IMMEDIATE 'DELETE FROM DBS401_VAULT.PLSQL_VAULT';
    EXECUTE IMMEDIATE 'INSERT INTO DBS401_VAULT.PLSQL_VAULT VALUES (1, ''CHALLENGE_4'', :f)'
        USING NVL(v_flag, 'DBS401{PL5QL_1nj3ct10n_D3f1n3r}');
    EXECUTE IMMEDIATE 'INSERT INTO DBS401_VAULT.PLSQL_VAULT
                       VALUES (2, ''DECOY'', ''DBS401{FAKE_plsql_not_this_row}'')';
    COMMIT;
END;
/

GRANT SELECT ON &app_user..COURSES TO DBS401_VAULT;
CREATE OR REPLACE SYNONYM DBS401_VAULT.COURSES FOR &app_user..COURSES;

-- ============================================================
-- FN_COURSE_LOOKUP  (Challenge 4 - vulnerable stored function)
-- ============================================================
-- Looks up a course name by code. VULNERABLE: it builds the query by string
-- concatenation and runs it with EXECUTE IMMEDIATE (definer's rights), so a
-- crafted course code injects into the PL/SQL dynamic SQL. Note that callers
-- using a bind variable for the argument are NOT protected - the injection
-- happens inside this function, not at the call site.
CREATE OR REPLACE FUNCTION DBS401_VAULT.FN_COURSE_LOOKUP(p_code IN VARCHAR2) RETURN VARCHAR2 AS
    v_result VARCHAR2(4000);
    v_sql    VARCHAR2(4000);
BEGIN
    v_sql := 'SELECT course_name FROM COURSES WHERE course_code = ''' || p_code || '''';
    EXECUTE IMMEDIATE v_sql INTO v_result;
    RETURN v_result;
EXCEPTION
    WHEN NO_DATA_FOUND  THEN RETURN 'No course found for that code.';
    WHEN TOO_MANY_ROWS  THEN RETURN 'Ambiguous result (more than one row).';
    WHEN OTHERS         THEN RETURN 'Lookup error.';
END;
/

GRANT EXECUTE ON DBS401_VAULT.FN_COURSE_LOOKUP TO &app_user;
-- Last on purpose: the container entrypoint takes this synonym as "vault ready".
CREATE OR REPLACE SYNONYM &app_user..FN_COURSE_LOOKUP FOR DBS401_VAULT.FN_COURSE_LOOKUP;

PROMPT Challenge 4 vault ready.
EXIT;
