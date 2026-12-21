#!/usr/bin/env bash
# =============================================================
# Checks database/reset_db.sql against a running Compose stack,
# then reseeds it. DESTROYS the lab data of that stack.
#   bash tests/reset_db.sh
# Afterwards `docker compose restart web` reapplies random flags.
# =============================================================
set -euo pipefail

docker compose exec -T web bash -s <<'INNER'
set -euo pipefail
cd /var/www/html/dbs401-oracle-app/database
CONN="${DB_USER}/${DB_PASS}@//${DB_HOST}:${DB_PORT}/${DB_SERVICE}"

run() {   # run a script and fail on the first SQL error
    printf 'WHENEVER SQLERROR EXIT FAILURE\n@%s\n' "$1" | sqlplus -s -L "$CONN" >/tmp/sql.log \
        || { cat /tmp/sql.log; echo "FAIL: $1"; exit 1; }
}
query() { printf 'SET HEADING OFF FEEDBACK OFF PAGESIZE 0\n%s\n' "$1" | sqlplus -s -L "$CONN" | tr -d '[:space:]'; }

run reset_db.sql
for t in $(printf 'SET HEADING OFF FEEDBACK OFF PAGESIZE 0\nSELECT table_name FROM user_tables;\n' | sqlplus -s -L "$CONN"); do
    n=$(query "SELECT COUNT(*) FROM $t;")
    [ "$n" = "0" ] || { echo "FAIL: $t still has $n rows after the reset"; exit 1; }
done

run seed.sql
sqlplus -s -L "SYSTEM/${ORACLE_PASSWORD}@//${DB_HOST}:${DB_PORT}/${DB_SERVICE}" @vault.sql "$DB_USER"
php init_passwords.php >/dev/null
owner=$(query "SELECT username FROM users WHERE user_id = 1;")
[ "$owner" = "admin" ] || { echo "FAIL: user_id 1 is '$owner', expected admin"; exit 1; }
echo "PASS  reset_db.sql clears every table and identities restart at 1"
INNER
