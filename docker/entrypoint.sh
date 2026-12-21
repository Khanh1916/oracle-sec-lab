#!/usr/bin/env bash
# =============================================================
# OracleSecLab - web container entrypoint
# Waits for Oracle, imports schema + seed on first run, then
# generates bcrypt password hashes. Idempotent: existing data
# (and student progress) is preserved across restarts.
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

# Does the schema already exist? (USERS table owned by the app user)
EXISTS=$(echo "SET HEADING OFF FEEDBACK OFF PAGESIZE 0;
SELECT COUNT(*) FROM USER_TABLES WHERE TABLE_NAME='USERS';" \
    | sqlplus -s -L "$CONN" | tr -d '[:space:]')

if [ "$EXISTS" = "0" ]; then
    echo "[entrypoint] First run: importing schema.sql ..."
    sqlplus -s -L "$CONN" @"${APP_DIR}/database/schema.sql"
    echo "[entrypoint] Importing seed.sql ..."
    sqlplus -s -L "$CONN" @"${APP_DIR}/database/seed.sql"
    echo "[entrypoint] Generating bcrypt password hashes ..."
    php "${APP_DIR}/database/init_passwords.php"
    echo "[entrypoint] Database initialization complete."
else
    echo "[entrypoint] Schema already present (USERS table found) - skipping import."
fi

# Challenge 4 lives in its own schema, so the app user cannot read Flag 4 directly.
# Databases created before vault.sql existed are migrated here.
VAULT=$(echo "SET HEADING OFF FEEDBACK OFF PAGESIZE 0;
SELECT COUNT(*) FROM USER_SYNONYMS WHERE SYNONYM_NAME='FN_COURSE_LOOKUP';" \
    | sqlplus -s -L "$CONN" | tr -d '[:space:]')

if [ "$EXISTS" = "0" ] || [ "$VAULT" = "0" ]; then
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
