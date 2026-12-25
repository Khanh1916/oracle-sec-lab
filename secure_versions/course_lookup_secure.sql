-- ============================================================
-- OracleSecLab - Vulnerable Oracle Web Application
-- secure_versions/course_lookup_secure.sql
-- The fixed function behind course_lookup_secure.php (Vulnerability 4)
-- ============================================================
-- The lab does not install it: a function called "SECURE" next to the vulnerable
-- one would give Challenge 4 away. To try the page, run this as the app user:
--   sqlplus dbs401_user/dbs401_pass@localhost:1539/XEPDB1 @secure_versions/course_lookup_secure.sql
-- ============================================================
CREATE OR REPLACE FUNCTION FN_COURSE_LOOKUP_SECURE(p_code IN VARCHAR2)
    RETURN VARCHAR2
    AUTHID CURRENT_USER                  -- runs with the caller's rights, not the owner's
AS
    v_result VARCHAR2(4000);
BEGIN
    SELECT course_name INTO v_result
      FROM COURSES
     WHERE course_code = p_code;         -- static SQL: the input is only ever a value
    RETURN v_result;
EXCEPTION
    WHEN NO_DATA_FOUND THEN RETURN 'No course found for that code.';
END;
/
SHOW ERRORS
