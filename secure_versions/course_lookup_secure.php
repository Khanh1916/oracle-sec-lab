<?php
/**
 * DBS401 - Group 02
 * secure_versions/course_lookup_secure.php
 *
 * SECURE VERSION of course_lookup.php (Vulnerability 4 Fix)
 *
 * ROOT CAUSE:
 *   Binding the argument at the PHP call site is NOT enough. The vulnerable
 *   stored function FN_COURSE_LOOKUP builds its query by string concatenation
 *   inside EXECUTE IMMEDIATE, so the injection happens in PL/SQL regardless of
 *   how carefully the caller binds.
 *
 * FIXES APPLIED:
 *   1. Fix the stored program, not just the call site. Prefer static SQL so no
 *      dynamic query is built from user input: see FN_COURSE_LOOKUP_SECURE in
 *      course_lookup_secure.sql. Run that file once before you open this page.
 *
 *      If dynamic SQL is genuinely required, bind the value with USING:
 *        EXECUTE IMMEDIATE
 *          'SELECT course_name FROM COURSES WHERE course_code = :c'
 *          INTO v_result USING p_code;                  -- bound, not concatenated
 *
 *   2. Use AUTHID CURRENT_USER (invoker's rights) so the function cannot read
 *      objects the caller is not entitled to, and grant EXECUTE narrowly.
 *   3. Keep secrets away from the function's owner: the app user already cannot
 *      read PLSQL_VAULT, but with definer's rights the owner's access is what counts.
 *
 * This PHP simply calls the fixed function; the security lives in the database.
 */

require_once dirname(__DIR__) . '/config.php';
if (empty($_SESSION['user_id'])) {
    header('Location: ' . APP_BASE . '/login.php'); exit;
}

$code     = '';
$info     = null;
$searched = false;

if (isset($_GET['code'])) {
    $code     = trim($_GET['code']);
    $searched = true;

    // Optional defence-in-depth: course codes are short and alphanumeric.
    if (!preg_match('/^[A-Za-z0-9]{1,16}$/', $code)) {
        $info = 'Invalid course code format.';
    } else {
        $conn = getDbConnection();
        $sql  = "SELECT FN_COURSE_LOOKUP_SECURE(:code) AS info FROM DUAL";
        $stmt = oci_parse($conn, $sql);
        oci_bind_by_name($stmt, ':code', $code);
        if (@oci_execute($stmt)) {
            $info = oci_fetch_assoc($stmt)['INFO'];
        } else {
            error_log('[DBS401] FN_COURSE_LOOKUP_SECURE: ' . oci_error($stmt)['message']);
            $info = 'Lookup failed. Has course_lookup_secure.sql been run?';
        }
    }
}
?>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Course Info (Secure) – FPT Student Portal</title>
    <link rel="stylesheet" href="<?= APP_BASE ?>/style.css">
</head>
<body>
<?php include dirname(__DIR__) . '/inc_navbar.php'; ?>
<div class="container">
    <h2>Course Information Lookup (Secure)</h2>
    <form method="GET" action="">
        <div class="search-bar">
            <input type="text" name="code" value="<?= htmlspecialchars($code) ?>"
                   placeholder="Enter course code..." class="search-input">
            <button type="submit" class="btn btn-primary">Look up</button>
        </div>
    </form>
    <?php if ($searched): ?>
        <div class="info-card">
            <strong>Course Name:</strong> <?= htmlspecialchars($info ?? '') ?>
        </div>
    <?php endif; ?>
</div>
</body>
</html>
