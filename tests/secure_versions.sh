#!/usr/bin/env bash
# =============================================================
# Checks the pages of secure_versions/ against a running Compose stack. Apache
# refuses to serve that folder, so PHP runs them on the command line, as student1.
#   bash tests/secure_versions.sh
# Side effect: student1 spends 100 credits in the store. A fresh lab has enough for
# one run, and e2e_challenges.py refills the account.
# =============================================================
set -euo pipefail

docker compose exec -T web bash -s <<'INNER'
set -euo pipefail
cd /var/www/html/dbs401-oracle-app
CONN="${DB_USER}/${DB_PASS}@//${DB_HOST}:${DB_PORT}/${DB_SERVICE}"

cat > /tmp/render.php <<'PHP'
<?php
[, $page, $method, $query] = $argv;
$_SERVER['REQUEST_METHOD'] = $method;
require 'config.php';
parse_str($query, $params);
$method === 'GET' ? $_GET = $params : $_POST = $params;
$stmt = oci_parse(getDbConnection(), "SELECT user_id FROM USERS WHERE username = 'student1'");
oci_execute($stmt);
$_SESSION = ['user_id' => oci_fetch_row($stmt)[0], 'username' => 'student1', 'role' => 'student'];
include "secure_versions/$page.php";
PHP

expect() {   # expect <text on the page> <page> <GET|POST> <parameters>
    php /tmp/render.php "$2" "$3" "$4" >/tmp/page.html
    grep -qF -- "$1" /tmp/page.html || {
        echo "FAIL  $2 with $4: no \"$1\", but:"; grep -oE '<div class="(alert|info-card)[^>]*>[^<]+' /tmp/page.html; exit 1; }
    echo "PASS  $2 with $4"
}

expect '<td>Nguyen Van An</td>'                       search_secure     GET  'q=Van An'
expect '>Search keyword contains invalid characters'  search_secure     GET  "q=zzz' OR '1'='1"
expect 'alert-success">Purchase successful'           store_secure      POST 'buy=1&quantity=1'
expect 'alert-danger">Quantity must be a positive'    store_secure      POST 'buy=1&quantity=-10000'
expect 'Transcript Record'                            transcript_secure GET  'ref=TXN-001-2024-S1'
expect 'not found or access denied'                   transcript_secure GET  'ref=TXN-002-2024-S1'

# The lab has no FN_COURSE_LOOKUP_SECURE: install it for this check only.
trap 'echo "DROP FUNCTION FN_COURSE_LOOKUP_SECURE;" | sqlplus -s -L "$CONN" >/dev/null' EXIT
sqlplus -s -L "$CONN" @secure_versions/course_lookup_secure.sql >/dev/null </dev/null
expect '</strong> Database Security'                  course_lookup_secure GET 'code=DBS401'
expect '</strong> Invalid course code format'         course_lookup_secure GET "code=zzz' UNION SELECT 1 FROM DUAL--"
INNER
