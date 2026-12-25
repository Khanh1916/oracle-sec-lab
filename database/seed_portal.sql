-- ============================================================
-- OracleSecLab - Vulnerable Oracle Web Application
-- database/seed_portal.sql
-- Rows for the notification, exam and attendance pages
-- ============================================================
-- Called by seed.sql, and by upgrade_v1.0.0.sql. The caller commits.
-- ============================================================

-- ============================================================
-- NOTIFICATIONS  (portal announcements - cosmetic, no flags)
-- ============================================================
INSERT INTO NOTIFICATIONS (category, title, body, audience, created_at) VALUES
  ('notice', 'Final Defense Schedule for DBS401 (Database Security) Released',
   'All project groups must submit their final documentation, demonstration environment, and slide deck by Friday. Presentations take place in Building Alpha, Room AL-204.',
   'all', SYSTIMESTAMP - NUMTODSINTERVAL(2, 'HOUR'));
INSERT INTO NOTIFICATIONS (category, title, body, audience, created_at) VALUES
  ('academic', 'Summer 2024 Course Add/Drop Period Extended',
   'The Office of Academic Affairs has extended the course registration window by 48 hours. Adjust your enrollments from the Course Catalog module.',
   'all', SYSTIMESTAMP - NUMTODSINTERVAL(8, 'HOUR'));
INSERT INTO NOTIFICATIONS (category, title, body, audience, created_at) VALUES
  ('exam', 'Mid-term Examination Timetable Published',
   'The mid-term examination timetable for Summer 2024 is now available. Check your seat number and room assignment before the first exam day.',
   'student', SYSTIMESTAMP - NUMTODSINTERVAL(1, 'DAY'));
INSERT INTO NOTIFICATIONS (category, title, body, audience, created_at) VALUES
  ('finance', 'Tuition Payment Reminder - Installment 2',
   'Installment 2 of your Summer 2024 tuition is due by the end of this month. Settle outstanding balances via the Tuition and Fees module to avoid a late fee.',
   'student', SYSTIMESTAMP - NUMTODSINTERVAL(2, 'DAY'));
INSERT INTO NOTIFICATIONS (category, title, body, audience, created_at) VALUES
  ('notice', 'Grade Submission Window Opens for Summer 2024',
   'Faculty may now enter and finalize grades for assigned course rosters. The submission window closes two weeks after the last examination.',
   'teacher', SYSTIMESTAMP - NUMTODSINTERVAL(3, 'DAY'));
INSERT INTO NOTIFICATIONS (category, title, body, audience, created_at) VALUES
  ('system', 'Oracle Database Maintenance Window - Sunday 02:00-04:00',
   'Routine database backup and index optimization will occur this Sunday. Portal services may experience brief latency during this interval.',
   'all', SYSTIMESTAMP - NUMTODSINTERVAL(4, 'DAY'));
INSERT INTO NOTIFICATIONS (category, title, body, audience, created_at) VALUES
  ('system', 'New Portal Features: Notification Center and Full Profile',
   'You can now manage all campus announcements from the Notification Center and update your contact details and password from My Profile.',
   'all', SYSTIMESTAMP - NUMTODSINTERVAL(5, 'DAY'));
INSERT INTO NOTIFICATIONS (category, title, body, audience, created_at) VALUES
  ('notice', 'Library Extended Opening Hours During Examination Period',
   'The campus library will remain open until 23:00 on weekdays throughout the examination period to support student revision.',
   'all', SYSTIMESTAMP - NUMTODSINTERVAL(6, 'DAY'));

-- ============================================================
-- EXAMS  (examination timetable - cosmetic, no flags)
-- Dates are relative to SYSDATE: Progress Tests already sat, Final Exams ahead.
-- ============================================================
INSERT INTO EXAMS (course_id, exam_type, exam_date, start_time, duration_min, room, exam_form)
  SELECT course_id, 'Progress Test', TRUNC(SYSDATE) - 14, '07:30',  60, 'LAB-401', 'On computer' FROM COURSES WHERE course_code = 'DBS401';
INSERT INTO EXAMS (course_id, exam_type, exam_date, start_time, duration_min, room, exam_form)
  SELECT course_id, 'Final Exam',    TRUNC(SYSDATE) +  7, '07:30', 120, 'BE-302',  'On paper'    FROM COURSES WHERE course_code = 'DBS401';
INSERT INTO EXAMS (course_id, exam_type, exam_date, start_time, duration_min, room, exam_form)
  SELECT course_id, 'Progress Test', TRUNC(SYSDATE) - 12, '10:00',  60, 'CS-202',  'On computer' FROM COURSES WHERE course_code = 'PRJ401';
INSERT INTO EXAMS (course_id, exam_type, exam_date, start_time, duration_min, room, exam_form)
  SELECT course_id, 'Final Exam',    TRUNC(SYSDATE) +  9, '10:00',  90, 'AL-204',  'On paper'    FROM COURSES WHERE course_code = 'PRJ401';
INSERT INTO EXAMS (course_id, exam_type, exam_date, start_time, duration_min, room, exam_form)
  SELECT course_id, 'Progress Test', TRUNC(SYSDATE) - 10, '12:50',  60, 'NV-205',  'On paper'    FROM COURSES WHERE course_code = 'SWD392';
INSERT INTO EXAMS (course_id, exam_type, exam_date, start_time, duration_min, room, exam_form)
  SELECT course_id, 'Final Exam',    TRUNC(SYSDATE) + 11, '12:50',  90, 'DE-101',  'On paper'    FROM COURSES WHERE course_code = 'SWD392';
INSERT INTO EXAMS (course_id, exam_type, exam_date, start_time, duration_min, room, exam_form)
  SELECT course_id, 'Progress Test', TRUNC(SYSDATE) -  9, '15:20',  60, 'LAB-401', 'On computer' FROM COURSES WHERE course_code = 'NET201';
INSERT INTO EXAMS (course_id, exam_type, exam_date, start_time, duration_min, room, exam_form)
  SELECT course_id, 'Final Exam',    TRUNC(SYSDATE) + 14, '07:30',  90, 'BE-302',  'On computer' FROM COURSES WHERE course_code = 'NET201';
INSERT INTO EXAMS (course_id, exam_type, exam_date, start_time, duration_min, room, exam_form)
  SELECT course_id, 'Progress Test', TRUNC(SYSDATE) -  7, '07:30',  60, 'CS-202',  'On computer' FROM COURSES WHERE course_code = 'CSD201';
INSERT INTO EXAMS (course_id, exam_type, exam_date, start_time, duration_min, room, exam_form)
  SELECT course_id, 'Final Exam',    TRUNC(SYSDATE) + 16, '10:00', 120, 'AL-204',  'On paper'    FROM COURSES WHERE course_code = 'CSD201';
INSERT INTO EXAMS (course_id, exam_type, exam_date, start_time, duration_min, room, exam_form)
  SELECT course_id, 'Progress Test', TRUNC(SYSDATE) -  5, '10:00',  60, 'DE-101',  'On paper'    FROM COURSES WHERE course_code = 'MAS291';
INSERT INTO EXAMS (course_id, exam_type, exam_date, start_time, duration_min, room, exam_form)
  SELECT course_id, 'Final Exam',    TRUNC(SYSDATE) + 18, '12:50',  90, 'NV-205',  'On paper'    FROM COURSES WHERE course_code = 'MAS291';

-- ============================================================
-- ATTENDANCE  (per-student class attendance - cosmetic, no flags)
-- 6 weekly sessions per enrolled course; one course dips below the 80% rule.
-- ============================================================
-- student1 - DBS401 (5/6 attended)
INSERT INTO ATTENDANCE (student_id, course_id, session_date, slot, status) SELECT s.student_id, c.course_id, TRUNC(SYSDATE) - 42, 'Slot 2', 'present' FROM STUDENTS s, COURSES c WHERE s.user_id = (SELECT user_id FROM USERS WHERE username = 'student1') AND c.course_code = 'DBS401';
INSERT INTO ATTENDANCE (student_id, course_id, session_date, slot, status) SELECT s.student_id, c.course_id, TRUNC(SYSDATE) - 35, 'Slot 2', 'present' FROM STUDENTS s, COURSES c WHERE s.user_id = (SELECT user_id FROM USERS WHERE username = 'student1') AND c.course_code = 'DBS401';
INSERT INTO ATTENDANCE (student_id, course_id, session_date, slot, status) SELECT s.student_id, c.course_id, TRUNC(SYSDATE) - 28, 'Slot 2', 'present' FROM STUDENTS s, COURSES c WHERE s.user_id = (SELECT user_id FROM USERS WHERE username = 'student1') AND c.course_code = 'DBS401';
INSERT INTO ATTENDANCE (student_id, course_id, session_date, slot, status) SELECT s.student_id, c.course_id, TRUNC(SYSDATE) - 21, 'Slot 2', 'present' FROM STUDENTS s, COURSES c WHERE s.user_id = (SELECT user_id FROM USERS WHERE username = 'student1') AND c.course_code = 'DBS401';
INSERT INTO ATTENDANCE (student_id, course_id, session_date, slot, status) SELECT s.student_id, c.course_id, TRUNC(SYSDATE) - 14, 'Slot 2', 'present' FROM STUDENTS s, COURSES c WHERE s.user_id = (SELECT user_id FROM USERS WHERE username = 'student1') AND c.course_code = 'DBS401';
INSERT INTO ATTENDANCE (student_id, course_id, session_date, slot, status) SELECT s.student_id, c.course_id, TRUNC(SYSDATE) - 7, 'Slot 2', 'absent' FROM STUDENTS s, COURSES c WHERE s.user_id = (SELECT user_id FROM USERS WHERE username = 'student1') AND c.course_code = 'DBS401';

-- student1 - PRJ401 (4/6 attended - below threshold)
INSERT INTO ATTENDANCE (student_id, course_id, session_date, slot, status) SELECT s.student_id, c.course_id, TRUNC(SYSDATE) - 42, 'Slot 3', 'present' FROM STUDENTS s, COURSES c WHERE s.user_id = (SELECT user_id FROM USERS WHERE username = 'student1') AND c.course_code = 'PRJ401';
INSERT INTO ATTENDANCE (student_id, course_id, session_date, slot, status) SELECT s.student_id, c.course_id, TRUNC(SYSDATE) - 35, 'Slot 3', 'present' FROM STUDENTS s, COURSES c WHERE s.user_id = (SELECT user_id FROM USERS WHERE username = 'student1') AND c.course_code = 'PRJ401';
INSERT INTO ATTENDANCE (student_id, course_id, session_date, slot, status) SELECT s.student_id, c.course_id, TRUNC(SYSDATE) - 28, 'Slot 3', 'present' FROM STUDENTS s, COURSES c WHERE s.user_id = (SELECT user_id FROM USERS WHERE username = 'student1') AND c.course_code = 'PRJ401';
INSERT INTO ATTENDANCE (student_id, course_id, session_date, slot, status) SELECT s.student_id, c.course_id, TRUNC(SYSDATE) - 21, 'Slot 3', 'late' FROM STUDENTS s, COURSES c WHERE s.user_id = (SELECT user_id FROM USERS WHERE username = 'student1') AND c.course_code = 'PRJ401';
INSERT INTO ATTENDANCE (student_id, course_id, session_date, slot, status) SELECT s.student_id, c.course_id, TRUNC(SYSDATE) - 14, 'Slot 3', 'absent' FROM STUDENTS s, COURSES c WHERE s.user_id = (SELECT user_id FROM USERS WHERE username = 'student1') AND c.course_code = 'PRJ401';
INSERT INTO ATTENDANCE (student_id, course_id, session_date, slot, status) SELECT s.student_id, c.course_id, TRUNC(SYSDATE) - 7, 'Slot 3', 'absent' FROM STUDENTS s, COURSES c WHERE s.user_id = (SELECT user_id FROM USERS WHERE username = 'student1') AND c.course_code = 'PRJ401';

-- student2 - DBS401 (6/6 attended)
INSERT INTO ATTENDANCE (student_id, course_id, session_date, slot, status) SELECT s.student_id, c.course_id, TRUNC(SYSDATE) - 42, 'Slot 2', 'present' FROM STUDENTS s, COURSES c WHERE s.user_id = (SELECT user_id FROM USERS WHERE username = 'student2') AND c.course_code = 'DBS401';
INSERT INTO ATTENDANCE (student_id, course_id, session_date, slot, status) SELECT s.student_id, c.course_id, TRUNC(SYSDATE) - 35, 'Slot 2', 'present' FROM STUDENTS s, COURSES c WHERE s.user_id = (SELECT user_id FROM USERS WHERE username = 'student2') AND c.course_code = 'DBS401';
INSERT INTO ATTENDANCE (student_id, course_id, session_date, slot, status) SELECT s.student_id, c.course_id, TRUNC(SYSDATE) - 28, 'Slot 2', 'present' FROM STUDENTS s, COURSES c WHERE s.user_id = (SELECT user_id FROM USERS WHERE username = 'student2') AND c.course_code = 'DBS401';
INSERT INTO ATTENDANCE (student_id, course_id, session_date, slot, status) SELECT s.student_id, c.course_id, TRUNC(SYSDATE) - 21, 'Slot 2', 'present' FROM STUDENTS s, COURSES c WHERE s.user_id = (SELECT user_id FROM USERS WHERE username = 'student2') AND c.course_code = 'DBS401';
INSERT INTO ATTENDANCE (student_id, course_id, session_date, slot, status) SELECT s.student_id, c.course_id, TRUNC(SYSDATE) - 14, 'Slot 2', 'present' FROM STUDENTS s, COURSES c WHERE s.user_id = (SELECT user_id FROM USERS WHERE username = 'student2') AND c.course_code = 'DBS401';
INSERT INTO ATTENDANCE (student_id, course_id, session_date, slot, status) SELECT s.student_id, c.course_id, TRUNC(SYSDATE) - 7, 'Slot 2', 'present' FROM STUDENTS s, COURSES c WHERE s.user_id = (SELECT user_id FROM USERS WHERE username = 'student2') AND c.course_code = 'DBS401';

-- student2 - SWD392 (5/6 attended)
INSERT INTO ATTENDANCE (student_id, course_id, session_date, slot, status) SELECT s.student_id, c.course_id, TRUNC(SYSDATE) - 42, 'Slot 1', 'present' FROM STUDENTS s, COURSES c WHERE s.user_id = (SELECT user_id FROM USERS WHERE username = 'student2') AND c.course_code = 'SWD392';
INSERT INTO ATTENDANCE (student_id, course_id, session_date, slot, status) SELECT s.student_id, c.course_id, TRUNC(SYSDATE) - 35, 'Slot 1', 'present' FROM STUDENTS s, COURSES c WHERE s.user_id = (SELECT user_id FROM USERS WHERE username = 'student2') AND c.course_code = 'SWD392';
INSERT INTO ATTENDANCE (student_id, course_id, session_date, slot, status) SELECT s.student_id, c.course_id, TRUNC(SYSDATE) - 28, 'Slot 1', 'present' FROM STUDENTS s, COURSES c WHERE s.user_id = (SELECT user_id FROM USERS WHERE username = 'student2') AND c.course_code = 'SWD392';
INSERT INTO ATTENDANCE (student_id, course_id, session_date, slot, status) SELECT s.student_id, c.course_id, TRUNC(SYSDATE) - 21, 'Slot 1', 'present' FROM STUDENTS s, COURSES c WHERE s.user_id = (SELECT user_id FROM USERS WHERE username = 'student2') AND c.course_code = 'SWD392';
INSERT INTO ATTENDANCE (student_id, course_id, session_date, slot, status) SELECT s.student_id, c.course_id, TRUNC(SYSDATE) - 14, 'Slot 1', 'late' FROM STUDENTS s, COURSES c WHERE s.user_id = (SELECT user_id FROM USERS WHERE username = 'student2') AND c.course_code = 'SWD392';
INSERT INTO ATTENDANCE (student_id, course_id, session_date, slot, status) SELECT s.student_id, c.course_id, TRUNC(SYSDATE) - 7, 'Slot 1', 'absent' FROM STUDENTS s, COURSES c WHERE s.user_id = (SELECT user_id FROM USERS WHERE username = 'student2') AND c.course_code = 'SWD392';

-- student3 - NET201 (5/6 attended)
INSERT INTO ATTENDANCE (student_id, course_id, session_date, slot, status) SELECT s.student_id, c.course_id, TRUNC(SYSDATE) - 42, 'Slot 4', 'present' FROM STUDENTS s, COURSES c WHERE s.user_id = (SELECT user_id FROM USERS WHERE username = 'student3') AND c.course_code = 'NET201';
INSERT INTO ATTENDANCE (student_id, course_id, session_date, slot, status) SELECT s.student_id, c.course_id, TRUNC(SYSDATE) - 35, 'Slot 4', 'present' FROM STUDENTS s, COURSES c WHERE s.user_id = (SELECT user_id FROM USERS WHERE username = 'student3') AND c.course_code = 'NET201';
INSERT INTO ATTENDANCE (student_id, course_id, session_date, slot, status) SELECT s.student_id, c.course_id, TRUNC(SYSDATE) - 28, 'Slot 4', 'late' FROM STUDENTS s, COURSES c WHERE s.user_id = (SELECT user_id FROM USERS WHERE username = 'student3') AND c.course_code = 'NET201';
INSERT INTO ATTENDANCE (student_id, course_id, session_date, slot, status) SELECT s.student_id, c.course_id, TRUNC(SYSDATE) - 21, 'Slot 4', 'present' FROM STUDENTS s, COURSES c WHERE s.user_id = (SELECT user_id FROM USERS WHERE username = 'student3') AND c.course_code = 'NET201';
INSERT INTO ATTENDANCE (student_id, course_id, session_date, slot, status) SELECT s.student_id, c.course_id, TRUNC(SYSDATE) - 14, 'Slot 4', 'present' FROM STUDENTS s, COURSES c WHERE s.user_id = (SELECT user_id FROM USERS WHERE username = 'student3') AND c.course_code = 'NET201';
INSERT INTO ATTENDANCE (student_id, course_id, session_date, slot, status) SELECT s.student_id, c.course_id, TRUNC(SYSDATE) - 7, 'Slot 4', 'absent' FROM STUDENTS s, COURSES c WHERE s.user_id = (SELECT user_id FROM USERS WHERE username = 'student3') AND c.course_code = 'NET201';

-- additional EXAMS for new courses
INSERT INTO EXAMS (course_id, exam_type, exam_date, start_time, duration_min, room, exam_form)
  SELECT course_id, 'Progress Test', TRUNC(SYSDATE) - 13, '07:30', 60, 'LAB-401', 'On computer' FROM COURSES WHERE course_code = 'PRF192';
INSERT INTO EXAMS (course_id, exam_type, exam_date, start_time, duration_min, room, exam_form)
  SELECT course_id, 'Final Exam', TRUNC(SYSDATE) + 6, '10:00', 90, 'AL-204', 'On paper' FROM COURSES WHERE course_code = 'PRF192';
INSERT INTO EXAMS (course_id, exam_type, exam_date, start_time, duration_min, room, exam_form)
  SELECT course_id, 'Progress Test', TRUNC(SYSDATE) - 12, '10:00', 60, 'CS-202', 'On computer' FROM COURSES WHERE course_code = 'MAD101';
INSERT INTO EXAMS (course_id, exam_type, exam_date, start_time, duration_min, room, exam_form)
  SELECT course_id, 'Final Exam', TRUNC(SYSDATE) + 7, '12:50', 90, 'BE-302', 'On paper' FROM COURSES WHERE course_code = 'MAD101';
INSERT INTO EXAMS (course_id, exam_type, exam_date, start_time, duration_min, room, exam_form)
  SELECT course_id, 'Progress Test', TRUNC(SYSDATE) - 11, '12:50', 60, 'AL-204', 'On computer' FROM COURSES WHERE course_code = 'PRO192';
INSERT INTO EXAMS (course_id, exam_type, exam_date, start_time, duration_min, room, exam_form)
  SELECT course_id, 'Final Exam', TRUNC(SYSDATE) + 8, '15:20', 90, 'NV-205', 'On paper' FROM COURSES WHERE course_code = 'PRO192';
INSERT INTO EXAMS (course_id, exam_type, exam_date, start_time, duration_min, room, exam_form)
  SELECT course_id, 'Progress Test', TRUNC(SYSDATE) - 10, '15:20', 60, 'BE-302', 'On computer' FROM COURSES WHERE course_code = 'DBI202';
INSERT INTO EXAMS (course_id, exam_type, exam_date, start_time, duration_min, room, exam_form)
  SELECT course_id, 'Final Exam', TRUNC(SYSDATE) + 9, '07:30', 90, 'DE-101', 'On paper' FROM COURSES WHERE course_code = 'DBI202';
INSERT INTO EXAMS (course_id, exam_type, exam_date, start_time, duration_min, room, exam_form)
  SELECT course_id, 'Progress Test', TRUNC(SYSDATE) - 9, '07:30', 60, 'NV-205', 'On computer' FROM COURSES WHERE course_code = 'WED201';
INSERT INTO EXAMS (course_id, exam_type, exam_date, start_time, duration_min, room, exam_form)
  SELECT course_id, 'Final Exam', TRUNC(SYSDATE) + 10, '10:00', 90, 'LAB-401', 'On paper' FROM COURSES WHERE course_code = 'WED201';
INSERT INTO EXAMS (course_id, exam_type, exam_date, start_time, duration_min, room, exam_form)
  SELECT course_id, 'Progress Test', TRUNC(SYSDATE) - 8, '10:00', 60, 'DE-101', 'On computer' FROM COURSES WHERE course_code = 'LAB211';
INSERT INTO EXAMS (course_id, exam_type, exam_date, start_time, duration_min, room, exam_form)
  SELECT course_id, 'Final Exam', TRUNC(SYSDATE) + 11, '12:50', 90, 'CS-202', 'On paper' FROM COURSES WHERE course_code = 'LAB211';
INSERT INTO EXAMS (course_id, exam_type, exam_date, start_time, duration_min, room, exam_form)
  SELECT course_id, 'Progress Test', TRUNC(SYSDATE) - 7, '12:50', 60, 'LAB-401', 'On computer' FROM COURSES WHERE course_code = 'JPD113';
INSERT INTO EXAMS (course_id, exam_type, exam_date, start_time, duration_min, room, exam_form)
  SELECT course_id, 'Final Exam', TRUNC(SYSDATE) + 12, '15:20', 90, 'AL-204', 'On paper' FROM COURSES WHERE course_code = 'JPD113';
INSERT INTO EXAMS (course_id, exam_type, exam_date, start_time, duration_min, room, exam_form)
  SELECT course_id, 'Progress Test', TRUNC(SYSDATE) - 6, '15:20', 60, 'CS-202', 'On computer' FROM COURSES WHERE course_code = 'SSL101';
INSERT INTO EXAMS (course_id, exam_type, exam_date, start_time, duration_min, room, exam_form)
  SELECT course_id, 'Final Exam', TRUNC(SYSDATE) + 13, '07:30', 90, 'BE-302', 'On paper' FROM COURSES WHERE course_code = 'SSL101';
INSERT INTO EXAMS (course_id, exam_type, exam_date, start_time, duration_min, room, exam_form)
  SELECT course_id, 'Progress Test', TRUNC(SYSDATE) - 5, '07:30', 60, 'AL-204', 'On computer' FROM COURSES WHERE course_code = 'IOT102';
INSERT INTO EXAMS (course_id, exam_type, exam_date, start_time, duration_min, room, exam_form)
  SELECT course_id, 'Final Exam', TRUNC(SYSDATE) + 14, '10:00', 90, 'NV-205', 'On paper' FROM COURSES WHERE course_code = 'IOT102';
INSERT INTO EXAMS (course_id, exam_type, exam_date, start_time, duration_min, room, exam_form)
  SELECT course_id, 'Progress Test', TRUNC(SYSDATE) - 13, '10:00', 60, 'BE-302', 'On computer' FROM COURSES WHERE course_code = 'AIG202';
INSERT INTO EXAMS (course_id, exam_type, exam_date, start_time, duration_min, room, exam_form)
  SELECT course_id, 'Final Exam', TRUNC(SYSDATE) + 15, '12:50', 90, 'DE-101', 'On paper' FROM COURSES WHERE course_code = 'AIG202';
INSERT INTO EXAMS (course_id, exam_type, exam_date, start_time, duration_min, room, exam_form)
  SELECT course_id, 'Progress Test', TRUNC(SYSDATE) - 12, '12:50', 60, 'NV-205', 'On computer' FROM COURSES WHERE course_code = 'MKT205';
INSERT INTO EXAMS (course_id, exam_type, exam_date, start_time, duration_min, room, exam_form)
  SELECT course_id, 'Final Exam', TRUNC(SYSDATE) + 16, '15:20', 90, 'LAB-401', 'On paper' FROM COURSES WHERE course_code = 'MKT205';
INSERT INTO EXAMS (course_id, exam_type, exam_date, start_time, duration_min, room, exam_form)
  SELECT course_id, 'Progress Test', TRUNC(SYSDATE) - 11, '15:20', 60, 'DE-101', 'On computer' FROM COURSES WHERE course_code = 'ENW302';
INSERT INTO EXAMS (course_id, exam_type, exam_date, start_time, duration_min, room, exam_form)
  SELECT course_id, 'Final Exam', TRUNC(SYSDATE) + 17, '07:30', 90, 'CS-202', 'On paper' FROM COURSES WHERE course_code = 'ENW302';

-- additional ATTENDANCE for student1 new courses (6 weekly sessions)
INSERT INTO ATTENDANCE (student_id, course_id, session_date, slot, status) SELECT s.student_id, c.course_id, TRUNC(SYSDATE) - 42, 'Slot 1', 'present' FROM STUDENTS s, COURSES c WHERE s.user_id = (SELECT user_id FROM USERS WHERE username = 'student1') AND c.course_code = 'CSD201';
INSERT INTO ATTENDANCE (student_id, course_id, session_date, slot, status) SELECT s.student_id, c.course_id, TRUNC(SYSDATE) - 35, 'Slot 1', 'present' FROM STUDENTS s, COURSES c WHERE s.user_id = (SELECT user_id FROM USERS WHERE username = 'student1') AND c.course_code = 'CSD201';
INSERT INTO ATTENDANCE (student_id, course_id, session_date, slot, status) SELECT s.student_id, c.course_id, TRUNC(SYSDATE) - 28, 'Slot 1', 'present' FROM STUDENTS s, COURSES c WHERE s.user_id = (SELECT user_id FROM USERS WHERE username = 'student1') AND c.course_code = 'CSD201';
INSERT INTO ATTENDANCE (student_id, course_id, session_date, slot, status) SELECT s.student_id, c.course_id, TRUNC(SYSDATE) - 21, 'Slot 1', 'late' FROM STUDENTS s, COURSES c WHERE s.user_id = (SELECT user_id FROM USERS WHERE username = 'student1') AND c.course_code = 'CSD201';
INSERT INTO ATTENDANCE (student_id, course_id, session_date, slot, status) SELECT s.student_id, c.course_id, TRUNC(SYSDATE) - 14, 'Slot 1', 'present' FROM STUDENTS s, COURSES c WHERE s.user_id = (SELECT user_id FROM USERS WHERE username = 'student1') AND c.course_code = 'CSD201';
INSERT INTO ATTENDANCE (student_id, course_id, session_date, slot, status) SELECT s.student_id, c.course_id, TRUNC(SYSDATE) - 7, 'Slot 1', 'present' FROM STUDENTS s, COURSES c WHERE s.user_id = (SELECT user_id FROM USERS WHERE username = 'student1') AND c.course_code = 'CSD201';
INSERT INTO ATTENDANCE (student_id, course_id, session_date, slot, status) SELECT s.student_id, c.course_id, TRUNC(SYSDATE) - 42, 'Slot 5', 'present' FROM STUDENTS s, COURSES c WHERE s.user_id = (SELECT user_id FROM USERS WHERE username = 'student1') AND c.course_code = 'MLN122';
INSERT INTO ATTENDANCE (student_id, course_id, session_date, slot, status) SELECT s.student_id, c.course_id, TRUNC(SYSDATE) - 35, 'Slot 5', 'present' FROM STUDENTS s, COURSES c WHERE s.user_id = (SELECT user_id FROM USERS WHERE username = 'student1') AND c.course_code = 'MLN122';
INSERT INTO ATTENDANCE (student_id, course_id, session_date, slot, status) SELECT s.student_id, c.course_id, TRUNC(SYSDATE) - 28, 'Slot 5', 'present' FROM STUDENTS s, COURSES c WHERE s.user_id = (SELECT user_id FROM USERS WHERE username = 'student1') AND c.course_code = 'MLN122';
INSERT INTO ATTENDANCE (student_id, course_id, session_date, slot, status) SELECT s.student_id, c.course_id, TRUNC(SYSDATE) - 21, 'Slot 5', 'late' FROM STUDENTS s, COURSES c WHERE s.user_id = (SELECT user_id FROM USERS WHERE username = 'student1') AND c.course_code = 'MLN122';
INSERT INTO ATTENDANCE (student_id, course_id, session_date, slot, status) SELECT s.student_id, c.course_id, TRUNC(SYSDATE) - 14, 'Slot 5', 'present' FROM STUDENTS s, COURSES c WHERE s.user_id = (SELECT user_id FROM USERS WHERE username = 'student1') AND c.course_code = 'MLN122';
INSERT INTO ATTENDANCE (student_id, course_id, session_date, slot, status) SELECT s.student_id, c.course_id, TRUNC(SYSDATE) - 7, 'Slot 5', 'present' FROM STUDENTS s, COURSES c WHERE s.user_id = (SELECT user_id FROM USERS WHERE username = 'student1') AND c.course_code = 'MLN122';
INSERT INTO ATTENDANCE (student_id, course_id, session_date, slot, status) SELECT s.student_id, c.course_id, TRUNC(SYSDATE) - 42, 'Slot 2', 'present' FROM STUDENTS s, COURSES c WHERE s.user_id = (SELECT user_id FROM USERS WHERE username = 'student1') AND c.course_code = 'DBI202';
INSERT INTO ATTENDANCE (student_id, course_id, session_date, slot, status) SELECT s.student_id, c.course_id, TRUNC(SYSDATE) - 35, 'Slot 2', 'present' FROM STUDENTS s, COURSES c WHERE s.user_id = (SELECT user_id FROM USERS WHERE username = 'student1') AND c.course_code = 'DBI202';
INSERT INTO ATTENDANCE (student_id, course_id, session_date, slot, status) SELECT s.student_id, c.course_id, TRUNC(SYSDATE) - 28, 'Slot 2', 'present' FROM STUDENTS s, COURSES c WHERE s.user_id = (SELECT user_id FROM USERS WHERE username = 'student1') AND c.course_code = 'DBI202';
INSERT INTO ATTENDANCE (student_id, course_id, session_date, slot, status) SELECT s.student_id, c.course_id, TRUNC(SYSDATE) - 21, 'Slot 2', 'late' FROM STUDENTS s, COURSES c WHERE s.user_id = (SELECT user_id FROM USERS WHERE username = 'student1') AND c.course_code = 'DBI202';
INSERT INTO ATTENDANCE (student_id, course_id, session_date, slot, status) SELECT s.student_id, c.course_id, TRUNC(SYSDATE) - 14, 'Slot 2', 'present' FROM STUDENTS s, COURSES c WHERE s.user_id = (SELECT user_id FROM USERS WHERE username = 'student1') AND c.course_code = 'DBI202';
INSERT INTO ATTENDANCE (student_id, course_id, session_date, slot, status) SELECT s.student_id, c.course_id, TRUNC(SYSDATE) - 7, 'Slot 2', 'present' FROM STUDENTS s, COURSES c WHERE s.user_id = (SELECT user_id FROM USERS WHERE username = 'student1') AND c.course_code = 'DBI202';

-- additional NOTIFICATIONS (campus news)
INSERT INTO NOTIFICATIONS (category, title, body, audience, created_at) VALUES
  ('academic', 'Scholarship Applications Open for Fall 2024', 'The Academic Excellence Scholarship is now accepting applications. Students with a GPA above 3.2 may apply through the Student Services portal before the end of the month.', 'student', SYSTIMESTAMP - NUMTODSINTERVAL(12, 'HOUR'));
INSERT INTO NOTIFICATIONS (category, title, body, audience, created_at) VALUES
  ('notice', 'Spring Career Fair - 40+ Partner Companies', 'The annual Career Fair returns to Building Alpha with recruiters from leading technology and finance firms. Bring printed CVs and student ID for entry.', 'all', SYSTIMESTAMP - NUMTODSINTERVAL(30, 'HOUR'));
INSERT INTO NOTIFICATIONS (category, title, body, audience, created_at) VALUES
  ('exam', 'Final Exam Seating Arrangements Published', 'Seat numbers and room assignments for the Summer 2024 final examinations are now available. Please arrive 15 minutes before your scheduled start time.', 'student', SYSTIMESTAMP - NUMTODSINTERVAL(36, 'HOUR'));
INSERT INTO NOTIFICATIONS (category, title, body, audience, created_at) VALUES
  ('system', 'Single Sign-On Upgrade This Weekend', 'The identity service will be upgraded on Saturday night. You may be asked to sign in again on Monday. No action is required beforehand.', 'all', SYSTIMESTAMP - NUMTODSINTERVAL(50, 'HOUR'));
INSERT INTO NOTIFICATIONS (category, title, body, audience, created_at) VALUES
  ('academic', 'English Placement Test for New Intake', 'Newly admitted students must complete the English placement test before course registration. Check your email for your assigned time slot.', 'student', SYSTIMESTAMP - NUMTODSINTERVAL(62, 'HOUR'));
INSERT INTO NOTIFICATIONS (category, title, body, audience, created_at) VALUES
  ('notice', 'Student Club Recruitment Week', 'Over 20 student clubs from the Coding Club to the Music Society are recruiting new members this week at the main hall.', 'all', SYSTIMESTAMP - NUMTODSINTERVAL(74, 'HOUR'));

-- A database upgraded from v1.0.0 has fewer enrollments than a new one:
-- drop the sessions of courses the student is not enrolled in.
DELETE FROM ATTENDANCE a
 WHERE NOT EXISTS (SELECT 1 FROM ENROLLMENTS e
                    WHERE e.student_id = a.student_id AND e.course_id = a.course_id);
