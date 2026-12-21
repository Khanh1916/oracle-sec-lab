#!/usr/bin/env python3
"""
End-to-end regression test for the ordinary portal pages (LAB / CI ONLY).

e2e_challenges.py proves the four intended vulnerabilities stay solvable. This
one covers page behaviour that broke before and that no challenge exercises:

  audit.php       users can open their own log entries, but nobody else's
  transcript.php  a self-enrolled course has a working transcript link
  schedule.php    the staff timetable shows every course, even on shared slots

It also checks that Challenge 1 is not a shortcut to Flag 4: the injection in
search.php must not reach the vault that Challenge 4 protects.

Usage and TARGET_BASE / *_USER / *_PASS overrides: see e2e_challenges.py.
The enrollment it creates is dropped again, so it is safe to rerun.
"""
from __future__ import annotations

import os
import re
import sys

import requests

from e2e_challenges import (ADMIN_PASS, ADMIN_USER, STUDENT_PASS, STUDENT_USER,
                            TARGET, TIMEOUT, challenge4, log, login, union_cell,
                            wait_for_stack)

TEACHER_USER = os.environ.get("TEACHER_USER", "teacher1")
TEACHER_PASS = os.environ.get("TEACHER_PASS", "Teacher@123")


def signed_in(user: str, password: str) -> requests.Session:
    s = requests.Session()
    assert login(s, user, password), f"login failed for {user}"
    return s


def page(s: requests.Session, name: str, **params: str) -> requests.Response:
    return s.get(f"{TARGET}/{name}.php", params=params, timeout=TIMEOUT)


def audit_rows(s: requests.Session) -> list[tuple[str, str]]:
    """(log_id, user_id) of every row in the audit list."""
    return re.findall(r"<td>(\d+)</td>\s*<td>(\w+)</td>\s*<td><code>", page(s, "audit").text)


def test_audit_ownership() -> None:
    student = signed_in(STUDENT_USER, STUDENT_PASS)
    admin = signed_in(ADMIN_USER, ADMIN_PASS)
    own = audit_rows(student)
    assert own, "the student has no audit entries"
    own_log, student_id = own[0]
    assert page(student, "audit", log_id=own_log).status_code == 200, "own log entry is denied"

    foreign = [log_id for log_id, uid in audit_rows(admin) if uid != student_id]
    assert foreign, "no log entry of another user to test with"
    assert page(student, "audit", log_id=foreign[0]).status_code == 403, \
        "a student can read another user's log entry"


def test_self_enrolled_transcript() -> None:
    student = signed_in(STUDENT_USER, STUDENT_PASS)
    enrollment_ids = lambda t: set(re.findall(r'name="enrollment_id" value="(\d+)"', t))  # noqa: E731
    before = page(student, "courses").text
    open_courses = re.findall(r'name="course_id" value="(\d+)"', before)
    assert open_courses, "no course left to enroll in"
    course = open_courses[0]
    student.post(f"{TARGET}/courses.php", data={"action": "enroll", "course_id": course}, timeout=TIMEOUT)
    added = enrollment_ids(page(student, "courses").text) - enrollment_ids(before)
    assert len(added) == 1, "enrolling did not add exactly one enrollment"
    try:
        m = re.search(rf"ref=(TXN-[\w-]+-C{course})\"", page(student, "dashboard").text)
        assert m, "the dashboard has no transcript link for the new course"
        assert "transcript-card" in page(student, "transcript", ref=m.group(1)).text, \
            f"transcript {m.group(1)} does not open"
    finally:
        student.post(f"{TARGET}/courses.php",
                     data={"action": "drop", "enrollment_id": added.pop()}, timeout=TIMEOUT)


def test_staff_timetable_complete() -> None:
    teacher = signed_in(TEACHER_USER, TEACHER_PASS)
    catalog = set(re.findall(r"<td><strong>([A-Z]{3}\d{3})</strong></td>", page(teacher, "courses").text))
    shown = set(re.findall(r'class="class-code">([^<]+)<', page(teacher, "schedule").text))
    assert catalog, "the course catalog is empty"
    assert shown == catalog, f"missing from the timetable: {sorted(catalog - shown)}"


def test_flag4_needs_challenge4() -> None:
    student = signed_in(STUDENT_USER, STUDENT_PASS)
    flag4 = challenge4(student)
    everything = union_cell(student, "LISTAGG(config_key||'='||config_value, ' ')", "CONFIG_STORE")
    assert "sys_alpha_marker" in everything, "the search.php injection no longer works"
    assert flag4 not in everything, "CONFIG_STORE leaks Flag 4 to the search.php injection"

    # Zero rows would look like a pass too, so count: a readable table returns a number.
    for table in ("PLSQL_VAULT", "DBS401_VAULT.PLSQL_VAULT"):
        try:
            got = union_cell(student, "'rows='||COUNT(*)", table)
        except (AssertionError, requests.HTTPError):
            continue
        assert "rows=" not in got, f"search.php can read {table}"


def main() -> int:
    wait_for_stack()
    failed = 0
    for test in (test_audit_ownership, test_self_enrolled_transcript, test_staff_timetable_complete,
                 test_flag4_needs_challenge4):
        try:
            test()
            log(f"  PASS  {test.__name__}")
        except Exception as e:  # noqa: BLE001
            failed += 1
            log(f"  FAIL  {test.__name__}: {e}")
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main())
