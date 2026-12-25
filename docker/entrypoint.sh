#!/usr/bin/env bash
# =============================================================
# OracleSecLab - web container entrypoint
# Waits for Oracle, imports schema + seed on first run, then
# generates bcrypt password hashes. Idempotent: existing data
# (and student progress) is preserved across restarts.
# An import that was cut short is started over, and a database
# from an older version gets the tables it lacks.
# =============================================================
set -e

DB_HOST=${DB_HOST:-oracle}
DB_PORT=${DB_PORT:-1521}
DB_SERVICE=${DB_SERVICE:-FREEPDB1}
DB_USER=${DB_USER:-dbs401_user}
DB_PASS=${DB_PASS:-dbs401_pass}
export DB_HOST DB_PORT DB_SERVICE DB_USER DB_PASS   # PHP must see the defaults too
export ORACLE_PASSWORD=${ORACLE_PASSWORD:-oracle}   # SYSTEM password, for the Challenge 4 vault and random flags

APP_DIR=/var/www/html/dbs401-oracle-app
DB="//${DB_HOST}:${DB_PORT}/${DB_SERVICE}"
CONN="${DB_USER}/${DB_PASS}@${DB}"

echo "[entrypoint] Waiting for Oracle at ${DB_HOST}:${DB_PORT}/${DB_SERVICE} ..."
until echo "SELECT 1 FROM DUAL;" | sqlplus -s -L "$CONN" >/dev/null 2>&1; do
    echo "[entrypoint] ... database not ready yet, retrying in 5s"
    sleep 5
done
echo "[entrypoint] Database reachable."

# Run SQL from stdin as the app user. The first error stops the container.
run_sql() {
    { printf 'WHENEVER OSERROR EXIT FAILURE ROLLBACK\nWHENEVER SQLERROR EXIT FAILURE ROLLBACK\n'; cat; } \
        | sqlplus -s -L "$CONN" \
        || { echo "[entrypoint] ERROR: the SQL above failed. Start the container again to retry."; exit 1; }
}
import() {
    echo "[entrypoint] Importing $1 ..."
    run_sql <<< "@${APP_DIR}/database/$1"
}

# Print the number that a query of the app user returns.
number() {
    local n
    n=$(printf 'SET HEADING OFF FEEDBACK OFF PAGESIZE 0\n%s;\n' "$1" | sqlplus -s -L "$CONN" \
        | grep -xE '[[:space:]]*[0-9]+[[:space:]]*' | tail -n 1 | tr -d '[:space:]')
    [ -n "$n" ] || { echo "[entrypoint] ERROR: the database did not answer: $1" >&2; exit 1; }
    echo "$n"
}
has_table() {
    local n
    n=$(number "SELECT COUNT(*) FROM USER_TABLES WHERE TABLE_NAME = '$1'") || exit 1
    [ "$n" != "0" ]
}

# How many accounts can somebody log in with? The passwords are the last step of the
# import, so 0 means that it never ran or never finished.
ACCOUNTS=0
if has_table USERS; then
    ACCOUNTS=$(number "SELECT COUNT(*) FROM USERS WHERE password_hash NOT LIKE '%placeholder%'")
fi

if [ "$ACCOUNTS" = "0" ]; then
    if has_table USERS; then
        echo "[entrypoint] Tables found, but no usable account (interrupted import?). Importing again ..."
        TABLES=$(sed -n "s/^CREATE TABLE \([A-Z_]*\).*/'\1'/p" "${APP_DIR}"/database/schema*.sql | paste -sd,)
        # The session of a killed container can hold its locks for a few more seconds.
        run_sql <<SQL
ALTER SESSION SET DDL_LOCK_TIMEOUT = 60;
BEGIN
    FOR t IN (SELECT table_name FROM USER_TABLES WHERE table_name IN (${TABLES})) LOOP
        EXECUTE IMMEDIATE 'DROP TABLE ' || t.table_name || ' CASCADE CONSTRAINTS PURGE';
    END LOOP;
END;
/
SQL
    fi
    import schema.sql
    import seed.sql
    echo "[entrypoint] Generating bcrypt password hashes ..."
    php "${APP_DIR}/database/init_passwords.php"
    echo "[entrypoint] Database initialization complete."
else
    echo "[entrypoint] Database already initialized - skipping import."
    # The upgrade commits its rows at the very end: without rows it never ran or was cut short.
    if ! has_table NOTIFICATIONS || [ "$(number "SELECT COUNT(*) FROM NOTIFICATIONS")" = "0" ]; then
        echo "[entrypoint] This database was created by v1.0.0. Adding the tables it lacks ..."
        import upgrade_v1.0.0.sql
    fi
fi

# Challenge 4 lives in its own schema, so the app user cannot read Flag 4 directly.
# Databases created before vault.sql existed are migrated here.
VAULT=$(number "SELECT COUNT(*) FROM USER_SYNONYMS WHERE SYNONYM_NAME = 'FN_COURSE_LOOKUP'")

if [ "$ACCOUNTS" = "0" ] || [ "$VAULT" = "0" ]; then
    echo "[entrypoint] Creating the Challenge 4 vault ..."
    if ! sqlplus -s -L "SYSTEM/${ORACLE_PASSWORD}@${DB}" @"${APP_DIR}/database/vault.sql" "$DB_USER"; then
        echo "[entrypoint] ERROR: could not create the Challenge 4 vault. ORACLE_PASSWORD on the"
        echo "[entrypoint] web container must match ORACLE_PASSWORD on the oracle container."
        exit 1
    fi
fi

# Per-instance flags (no-op unless RANDOMIZE_FLAGS=1). Prints shell `export`
# lines for the flag values that live in PHP source; eval them so Apache - and
# therefore store.php / admin.php via getenv() - sees this instance's flags.
if ! FLAG_ENV="$(php "${APP_DIR}/database/apply_dynamic_flags.php")"; then
    echo "[entrypoint] ERROR: could not load this instance's flags (see the message above)."
    exit 1
fi
if [ -n "$FLAG_ENV" ]; then
    eval "$FLAG_ENV"
    echo "[entrypoint] Applied per-instance flag values."
fi

unset ORACLE_PASSWORD   # Apache and PHP have no use for it

echo "[entrypoint] Starting Apache (app :80, partner manifest :8081) ..."
exec apache2-foreground
