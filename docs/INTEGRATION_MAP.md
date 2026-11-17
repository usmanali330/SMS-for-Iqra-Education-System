# Integration map

## Audit findings

- Flutter source count at audit: 171 files under `lib/`. Database version: 13. The committed worktree started clean at `a98c55f`.
- `DatabaseHelper._onConfigure` enables `PRAGMA foreign_keys = ON`. `_backupDatabaseFileBeforeMigration` runs before `openDatabase`, but currently writes to the separate backup directory (`C:\SchoolERP\backups`), not beside the database file. This is a requirement gap to fix before schema work.
- The database has an admin-only login check in `UserProvider.loginFromDatabase`. Parent/student/teacher portal routes have been removed. Legacy `parents.email` and `students.student_phone` declarations remain in the schema.
- `StudentModel.fromMap` was still reading legacy `students.student_phone`. Removed that fallback; the migration continues to copy legacy values into `mobile_no`.
- Audit references to legacy portal fields: parent email and student old phone appear in schema/constants (retained), and student old phone appears in the data migration (required to preserve old values). No portal login username/password fields were found in app models/forms.
- No explicit seed/test data is found in the application database creation path. The app is configured with existing packages only; this work adds none.
- `AdminProvider.fetchSummary` in `lib/providers/providers.dart` contains a TODO and does not query SQLite, so dashboard summary data is not live through that provider.
- No-op controls found: `lib/screens/examination/class_management_screen.dart` (lines 35, 73, 81), `lib/screens/examination/monthly_test_screen.dart` (line 111), `lib/screens/examination/promotion_history_screen.dart` (line 62), and `lib/screens/examination/examination_dashboard_screen.dart` (line 380). These need action-level review before connecting to existing workflows.
- `lib/widgets/notification_center.dart` (line 393) reports “Mark as unread feature coming soon”; the action is not implemented.
- `lib/routes/app_router.dart` exposes `/examination/exclude-subject` as a `PlaceholderScreen`; no real screen is wired to that route.
- `lib/screens/timetable_screen.dart` is no longer routed from the Time Table menu after the Summer/Winter editor was added. It remains in the repository as legacy code. `lib/screens/admin/add_timetable_screen.dart` remains reachable from the Administrator route and writes the legacy timetable table.
- Static search found no TODO/FIXME other than the dashboard summary TODO, no application `print()` calls, and no additional `coming soon` labels besides the notification action and the Accounting fallback. Flutter analysis could not complete in this environment (see final report).

## Entity and relationship inventory

| Entity | Current stored links | Integration gap |
|---|---|---|
| Class | Students use `students.class_id`; Subjects use `subjects.class_id` | Student class is nullable in schema; no `class_subjects` relation table |
| Subject | One `class_id`, optional `teacher_id` | Cannot associate one subject with multiple classes or model teacher/class assignment independently |
| Teacher | Subject `teacher_id`; salary payouts use `teacher_id` | No Staff table or shared teacher/staff identity |
| Student | Optional class and parent IDs | Roll number is not unique per class; status is present as an integer |
| Fee voucher | `fees.student_id`, `voucher_month` | Voucher uniqueness index exists; fee payment records link by `fee_id` and student |
| Exam | One `class_id`, optional `subject_id` | Multi-class exams and separate exam paper entity are not represented |
| Date sheet | `exam_id`, `subject_id` | Serves as paper-like scheduling, but class is inferred from the single-class exam |
| Marks | Student, exam, subject IDs | No `paper_id`; existing uniqueness is student/exam/subject |
| Result | Student and exam IDs plus stored totals/percentage/position | Results are recalculated by marks workflows, but result values are persisted |
| Attendance | Student, class, date, status | No student/date unique constraint is present in the base schema |
| Legacy timetable | Class, subject, teacher IDs | Has teacher clash checking in repository/provider; season was added in version 12 |
| Summer/Winter timetable | Periods and free-text weekday cells | Cells have no class/subject/teacher links; free text is currently the only cell representation |
| Salary | Salary payout `teacher_id` | No separate staff salary configuration/record model |
| Transport | Student/vehicle assignment; vehicle stores route and driver text | No Route entity or route fee link to monthly vouchers |
| Library | Issue links book and optional student ID; also stores student name | No shared Student/Staff member entity; available copies are updated by repository workflows |
| Reminders and notices | Reminder audience/user fields; notice target/category | Voucher/exam/class foreign-key targeting is not consistently modeled |

## Required relationship target

- A class owns many current students. Subjects should be related to classes through `class_subjects`, and teachers should be assigned through a teacher/subject/class relation.
- Roll numbers are unique within a class; students retain historical attendance, marks, and vouchers when their current class changes.
- A student has monthly vouchers; each voucher has payment receipts and is unique per student/month.
- Exams have papers scoped to exam, class, and associated subject. Marks belong to a paper and student; result totals, percentage, and positions derive from marks.
- Attendance has one student/class/date row.
- Timetable cells may use linked class/subject/teacher IDs while retaining free-text entries. Clash detection uses teacher IDs.
- Salary records should point to a single Staff identity; if a teacher also receives staff salary, both records must share an identity instead of duplicating the person.
- Transport assignment should point to a Route, and the route fee should be included in the student's voucher.
- Library issues should point to a member that is either a student or staff member. Available copies should reflect total copies less active issues.
- Reminder and notification targets should link to voucher, exam, or class where applicable. Class notices must be filtered to that class.
- Dashboard counts and totals should use live repository queries and refresh after writes.

## Phase 2 integrity changes and limits

- Database version is now 14. The pre-upgrade backup is created beside the database before `openDatabase` runs; backup failure aborts the open rather than allowing an unbacked schema upgrade.
- Version 14 adds guarded unique indexes for non-empty admission numbers, non-empty roll numbers within a class, attendance student/date, and subject code within a class. The version 14 migration reports duplicate keys and skips the affected index without deleting rows. It runs `PRAGMA foreign_key_check` and logs orphan table/row/parent details without failing startup.
- Existing version 11 voucher uniqueness is now guarded the same way for old databases that may already contain duplicates. Version 9 marks/result uniqueness checks remain duplicate-safe.
- Class deletion is blocked when student, subject, exam, attendance, or legacy timetable rows reference the class. Subject deletion is blocked when exams/date sheets/marks/timetables reference it. Exam deletion removes date sheets, marks, results, and eligibility inside one transaction after confirmation.
- Student and teacher rows with fee/payment/marks/attendance/library or subject/salary/timetable history are marked inactive instead of hard-deleted. Default daily student/teacher queries exclude status `0`; direct ID/history lookups remain available.
- Not yet represented in code: `class_subjects`, normalized `teacher_subject_class`, exam paper IDs, Staff identity/configuration, Route entity/route fees, library members, notice/reminder foreign-key targets, and timetable linked records. The current legacy subject/class/teacher fields and date-sheet model are retained as-is to avoid an unsafe data rewrite in this integration pass. These are explicit relationship gaps, not completed links.

## Delete and edit rules

- Block deletion of classes, subjects, exams, timetables, and teachers while dependent records exist; give a message naming the dependent records.
- Retain students, teachers, and staff with history by marking them inactive/left. Exclude inactive entries from daily pickers while keeping history accessible.
- Delete an exam and its dependent papers/marks in one transaction after confirmation.
- Student class changes affect new records only; historical records remain tied to their original class.
- Resolve current names by ID for related list, report, and print views rather than storing copied names in dependent rows.

## Flows to verify

1. Setup: class → subjects → class association → teacher → teacher assignment → student and roll number.
2. Fees: fee setup → monthly voucher → duplicate check → full/partial collection → receipt → defaulters → student history.
3. Exams: exam → papers → date sheet and attendance sheet → marks/absence → DMC and class positions → student result.
4. Attendance: class/date entry → edit → student summary → report.
5. Time table: Summer/Winter edit → links/clash check → print/PDF/image.
6. Staff and salary: staff → salary configuration → monthly sheet → paid status → slip.
7. Transport: route/vehicle/driver → student assignment → route fee voucher → route roster.
8. Library: books/members → issue → return/fine → overdue and copy count.
9. Notices/reminders: all/class notice → fee and exam reminders.
10. Dashboard: verify live counts after each flow and verify writes refresh without restart.
