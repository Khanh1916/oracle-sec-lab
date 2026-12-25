#!/usr/bin/env python3
"""
End-to-end regression test for the ordinary portal pages (LAB / CI ONLY).

e2e_challenges.py proves the four intended vulnerabilities stay solvable. This
one covers page behaviour that broke before and that no challenge exercises:

  audit.php       users can open their own log entries, but nobody else's; a
                  very long User-Agent does not keep a login out of the log
  transcript.php  a self-enrolled course has a working transcript link
  schedule.php    the staff timetable shows every course, even on shared slots
  courses.php     enrolling stops at 24 credits per semester
  grades.php      class lists include students without a login; scores are checked
  profile.php     contact details that do not fit are refused
  login.php       spaces around a password count
  admin.php       deactivating a user works at once; admins cannot lock themselves out
  all pages       array parameters (?q[]=x) do no harm; internal files are not served

Usage and TARGET_BASE / *_USER / *_PASS overrides: see e2e_challenges.py.
Every enrollment, score and account it creates or changes is put back, so it is
safe to rerun.
"""
from __future__ import annotations

import html
import os
import re
import sys
import time
from collections.abc import Iterator
from contextlib import contextmanager

import requests

from e2e_challenges import (ADMIN_PASS, ADMIN_USER, STUDENT_PASS, STUDENT_USER,
                            TARGET, TIMEOUT, log, login, union_cell, wait_for_stack)

TEACHER_USER = os.environ.get("TEACHER_USER", "teacher1")
TEACHER_PASS = os.environ.get("TEACHER_PASS", "Teacher@123")
# student1 is close to the credit limit, this one still has room to enroll.
FREE_USER = os.environ.get("FREE_USER", "student3")


def signed_in(user: str, password: str) -> requests.Session:
    s = requests.Session()
    assert login(s, user, password), f"login failed for {user}"
    return s


def page(s: requests.Session, name: str, **params: str) -> requests.Response:
    return s.get(f"{TARGET}/{name}.php", params=params, timeout=TIMEOUT)


def submit(s: requests.Session, name: str, **data: str) -> requests.Response:
    return s.post(f"{TARGET}/{name}.php", data=data, timeout=TIMEOUT)


# ---- audit.php ---------------------------------------------------------------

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


def test_long_user_agent_is_logged() -> None:
    def newest(s: requests.Session) -> int:
        return max(int(log_id) for log_id, _ in audit_rows(s))

    before = newest(signed_in(STUDENT_USER, STUDENT_PASS))
    student = requests.Session()
    student.headers["User-Agent"] = "x" * 3000
    assert login(student, STUDENT_USER, STUDENT_PASS), "login failed"
    assert newest(student) > before, "the login is missing in the audit log"


# ---- courses.php, transcript.php, schedule.php -------------------------------

def open_courses(s: requests.Session) -> list[str]:
    return re.findall(r'name="course_id" value="(\d+)"', page(s, "courses").text)


def enrollments(s: requests.Session) -> set[str]:
    """The enrollments that the student may drop again."""
    return set(re.findall(r'name="enrollment_id" value="(\d+)"', page(s, "courses").text))


@contextmanager
def enrollments_restored(s: requests.Session) -> Iterator[None]:
    before = enrollments(s)
    try:
        yield
    finally:
        for enrollment in enrollments(s) - before:
            submit(s, "courses", action="drop", enrollment_id=enrollment)


def test_self_enrolled_transcript() -> None:
    student = signed_in(FREE_USER, STUDENT_PASS)
    courses = open_courses(student)
    assert courses, "no course left to enroll in"
    with enrollments_restored(student):
        before = enrollments(student)
        submit(student, "courses", action="enroll", course_id=courses[0])
        assert len(enrollments(student) - before) == 1, "enrolling did not add exactly one enrollment"
        m = re.search(rf"ref=(TXN-[\w-]+-C{courses[0]})\"", page(student, "dashboard").text)
        assert m, "the dashboard has no transcript link for the new course"
        assert "transcript-card" in page(student, "transcript", ref=m.group(1)).text, \
            f"transcript {m.group(1)} does not open"


def test_credit_limit() -> None:
    student = signed_in(FREE_USER, STUDENT_PASS)
    with enrollments_restored(student):
        before = enrollments(student)
        for course in open_courses(student):
            submit(student, "courses", action="enroll", course_id=course)
        assert enrollments(student) - before, "no enrollment was accepted"
        total = int(re.search(r'badge-student">(\d+) / 24', page(student, "courses").text)[1])
        assert total <= 24, f"{total} credits were accepted"


def test_staff_timetable_complete() -> None:
    teacher = signed_in(TEACHER_USER, TEACHER_PASS)
    catalog = set(re.findall(r"<td><strong>([A-Z]{3}\d{3})</strong></td>", page(teacher, "courses").text))
    shown = set(re.findall(r'class="class-code">([^<]+)<', page(teacher, "schedule").text))
    assert catalog, "the course catalog is empty"
    assert shown == catalog, f"missing from the timetable: {sorted(catalog - shown)}"


# ---- grades.php --------------------------------------------------------------

def class_lists(teacher: requests.Session) -> dict[str, dict[str, str]]:
    """The scores of every course: {course_id: {enrollment_id: score}}"""
    courses = re.findall(r'<option value="(\d+)"', page(teacher, "grades").text)
    return {c: dict(re.findall(r'name="scores\[(\d+)\]"\s+value="([^"]*)"',
                               page(teacher, "grades", course_id=c).text)) for c in courses}


def test_class_lists_complete() -> None:
    listed = sum(len(scores) for scores in class_lists(signed_in(TEACHER_USER, TEACHER_PASS)).values())
    # Challenge 1 is a handy way to ask the database.
    total = union_cell(signed_in(STUDENT_USER, STUDENT_PASS), "'n='||COUNT(*)", "ENROLLMENTS")
    assert total == f"n={listed}", f"the class lists show {listed} enrollments, the database has {total[2:]}"


def test_scores_are_checked() -> None:
    teacher = signed_in(TEACHER_USER, TEACHER_PASS)
    rows = [(c, e, score) for c, scores in class_lists(teacher).items() for e, score in scores.items()]
    assert rows, "no class list shows a student"
    course, enrollment, before = rows[0]

    def save(value: str) -> tuple[str, str]:
        r = teacher.post(f"{TARGET}/grades.php", params={"course_id": course}, timeout=TIMEOUT,
                         data={"save_grades": "1", f"scores[{enrollment}]": value})
        return class_lists(teacher)[course][enrollment], r.text

    try:
        assert save("8,25")[0] == "8.25", "a score with two decimals is not kept"
        for wrong in ("abc", "11", "-1"):
            score, text = save(wrong)
            assert score == "8.25", f"{wrong!r} changed the score to {score!r}"
            assert "not saved" in text, f"{wrong!r} is ignored without a message"
    finally:
        save(before)


# ---- profile.php, login.php, admin.php ---------------------------------------

def test_profile_checks_lengths() -> None:
    student = signed_in(STUDENT_USER, STUDENT_PASS)

    def contact() -> dict[str, str]:
        text = page(student, "profile").text
        return {f: html.unescape(re.search(rf'name="{f}"[^>]* value="([^"]*)"', text)[1])
                for f in ("email", "phone", "address")}

    before = contact()
    # 200 characters fit into the form field, but their 400 bytes not into the column.
    r = submit(student, "profile", action="update_contact", **{**before, "address": "đ" * 200})
    assert "too long" in r.text, "no message about the long address"
    assert contact() == before, "the contact details changed"
    r = submit(student, "profile", action="update_contact", **before)
    assert "Contact information updated" in r.text, "valid contact details are refused"


def user_id(admin: requests.Session, name: str) -> str:
    m = re.search(rf"<td>(\d+)</td>\s*<td>{re.escape(name)}</td>", page(admin, "admin").text)
    assert m, f"the admin panel does not list {name}"
    return m[1]


@contextmanager
def temporary_user(admin: requests.Session, password: str) -> Iterator[str]:
    name = f"e2e_{time.time_ns()}"
    submit(admin, "admin", action="create_user", username=name, password=password, role="student")
    uid = user_id(admin, name)
    try:
        yield name
    finally:
        submit(admin, "admin", action="delete_user", user_id=uid)


def test_password_spaces_count() -> None:
    admin = signed_in(ADMIN_USER, ADMIN_PASS)
    with temporary_user(admin, " with spaces ") as name:
        assert login(requests.Session(), name, " with spaces "), "the right password is refused"
        assert not login(requests.Session(), name, "with spaces"), "a wrong password is accepted"


def test_deactivated_user_is_logged_out() -> None:
    admin = signed_in(ADMIN_USER, ADMIN_PASS)
    with temporary_user(admin, "Temp@12345") as name:
        user = signed_in(name, "Temp@12345")
        assert page(user, "dashboard").url.endswith("/dashboard.php"), "the new user cannot log in"
        submit(admin, "admin", action="update_status", user_id=user_id(admin, name), status="active")
        assert page(user, "dashboard").url.endswith("/login.php"), "a deactivated user stays logged in"


def test_admin_cannot_lock_itself_out() -> None:
    admin = signed_in(ADMIN_USER, ADMIN_PASS)
    submit(admin, "admin", action="update_status", user_id=user_id(admin, ADMIN_USER), status="active")
    assert login(requests.Session(), ADMIN_USER, ADMIN_PASS), "the admin account is deactivated now"


# ---- all pages ---------------------------------------------------------------

def test_array_parameters() -> None:
    student = signed_in(STUDENT_USER, STUDENT_PASS)
    for name, key in (("search", "q"), ("course_lookup", "code"), ("transcript", "ref"), ("audit", "log_id")):
        r = page(student, name, **{f"{key}[]": "x"})
        assert r.status_code == 200, f"{name}.php?{key}[]=x answers with status {r.status_code}"
    r = submit(requests.Session(), "login", **{"username[]": "x", "password[]": "x"})
    assert r.status_code == 200, f"login.php answers with status {r.status_code}"


def test_internal_files_are_not_served() -> None:
    for path in ("config.php", "lang.php", "inc_head.php", "README.md", "docs/ANSWER_KEY.md",
                 "docker-compose.yml", "database/seed.sql", "secure_versions/store_secure.php",
                 ".htaccess", ".git/HEAD"):
        status = requests.get(f"{TARGET}/{path}", timeout=TIMEOUT).status_code
        assert status in (403, 404), f"{path} is served (status {status})"


def main() -> int:
    wait_for_stack()
    failed = 0
    for name, test in list(globals().items()):
        if not name.startswith("test_"):
            continue
        try:
            test()
            log(f"  PASS  {name}")
        except Exception as e:  # noqa: BLE001
            failed += 1
            log(f"  FAIL  {name}: {e}")
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main())
