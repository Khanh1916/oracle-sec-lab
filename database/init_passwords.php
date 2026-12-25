#!/usr/bin/env php
<?php
/**
 * OracleSecLab - Vulnerable Oracle Web Application
 * database/init_passwords.php
 * Run ONCE after importing schema.sql and seed.sql.
 * Updates password_hash for all demo users using PHP password_hash() (bcrypt cost 12).
 *
 * Usage: php init_passwords.php
 */

/** Print an error and exit with a failure status, so that the caller notices. */
function fail(string $message): never {
    fwrite(STDERR, "ERROR: $message\n");
    exit(1);
}

// Honour env vars when present (Docker), else original VM defaults.
$tns = sprintf(
    '(DESCRIPTION=(ADDRESS=(PROTOCOL=TCP)(HOST=%s)(PORT=%s))(CONNECT_DATA=(SERVICE_NAME=%s)))',
    getenv('DB_HOST') ?: 'localhost',
    getenv('DB_PORT') ?: '1539',
    getenv('DB_SERVICE') ?: 'XEPDB1'
);
$dbUser = getenv('DB_USER') ?: 'dbs401_user';
$dbPass = getenv('DB_PASS') ?: 'dbs401_pass';

$conn = @oci_connect($dbUser, $dbPass, $tns, 'AL32UTF8');
if (!$conn) {
    fail('connection failed: ' . oci_error()['message']);
}

$accounts = [
    'admin'    => 'Admin@DBS401!2024',
    'teacher1' => 'Teacher@123',
    'student1' => 'Student@123',
    'student2' => 'Student@123',
    'student3' => 'Student@123',
];

$updated = 0;
foreach ($accounts as $username => $plainPassword) {
    $hash = password_hash($plainPassword, PASSWORD_BCRYPT, ['cost' => 12]);
    $sql  = "UPDATE USERS SET password_hash = :h WHERE username = :u";
    $stmt = oci_parse($conn, $sql);
    oci_bind_by_name($stmt, ':h', $hash);
    oci_bind_by_name($stmt, ':u', $username);
    if (!@oci_execute($stmt, OCI_NO_AUTO_COMMIT)) {   // commit all accounts together
        fail("cannot update $username: " . oci_error($stmt)['message']);
    }
    if (oci_num_rows($stmt) === 0) {
        echo "Skipped, no such account: $username\n";
        continue;
    }
    echo "Updated password for: $username\n";
    $updated++;
}
if ($updated === 0) {
    fail('no demo account found. Import database/seed.sql first.');
}

oci_commit($conn);
oci_close($conn);
echo "Done. $updated passwords updated.\n";
