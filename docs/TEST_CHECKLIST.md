# Client PC test checklist

Run this checklist against a current backup of the client's database. Confirm the app creates a new backup beside the database before applying version 15 migration.

## Startup and upgrade

- [ ] Start with no existing database; confirm the app opens and the admin setup/login screen appears without sample records.
- [ ] Start with a copy of the previous database; confirm the adjacent `pre_migration_v15_*.db` backup exists before migration completes.
- [ ] Confirm students, fees, payments, marks, attendance, classes, exams, and promotion history remain present after upgrade.
- [ ] Open the app again with the latest database and confirm it starts without another schema migration.
- [ ] Confirm a backup failure prevents the app from proceeding with a schema upgrade.
- [ ] Trigger an application error in a safe test environment and confirm a short message is shown and details are written under `%APPDATA%\CamrodgeSystemSchool\logs\app_errors.log`.

## A. Setup and relationships

- [ ] Create a class, subject, teacher, and student; confirm each appears in its corresponding admin list and counts refresh.
- [ ] Assign a teacher and subject using the currently supported class/subject controls.
- [ ] Try duplicate admission numbers and duplicate roll numbers in the same class; confirm the app blocks them. Confirm equal roll numbers in different classes are accepted.
- [ ] Edit class, subject, teacher, and student names; confirm dependent screens resolve the updated names.
- [ ] Try deleting linked classes, subjects, teachers, and students; confirm the app blocks or archives records with history and explains the reason.

## B. Fees

- [ ] Configure a fee and generate a monthly voucher for one class and then all classes.
- [ ] Generate the same month again and confirm duplicates are reported without duplicate vouchers.
- [ ] Record full and partial payments; confirm the balance and status update.
- [ ] Print/save a receipt and confirm student, school, and payment details are correct.
- [ ] Open the defaulters list and a student's fee history; confirm both reflect the payments.

## C. Exams

- [ ] Create and edit an exam/monthly test; confirm edits preserve the exam class and refresh the list.
- [ ] Open an exam from the examination dashboard and open the subject exclusion screen.
- [ ] Add date-sheet entries and print the date sheet and exam attendance sheet.
- [ ] Enter marks at the total limit and above it; confirm values above the limit are blocked.
- [ ] Mark a student absent and confirm the result/DMC handles it as intended.
- [ ] Open a DMC, class result sheet, positions, and student results; compare totals and ranks to marks.
- [ ] Delete an exam after confirmation and confirm associated date sheets, marks, results, and eligibility are removed together.

## D. Attendance

- [ ] Record attendance for a class/date, edit an entry, and confirm there is only one row per student/date.
- [ ] Open the student attendance summary and class attendance report.

## E. Timetable

- [ ] Edit Summer and Winter timetable periods and cells, then reopen to confirm values persist.
- [ ] Verify teacher clash warnings where supported by the selected timetable screen.
- [ ] Print/export the timetable as PDF/image and confirm school branding.

## F. Staff and salary

- [ ] Add/edit a teacher and record a monthly salary payout.
- [ ] Attempt a second payout for the same teacher/month; confirm it is rejected.
- [ ] Print the salary slip and verify the payout dashboard totals.

## G. Transport

- [ ] Add a vehicle/driver, assign a student, and confirm assignment and route list persist.
- [ ] Confirm the current schema's supported transport fee behavior; route-based voucher fees are not implemented.

## H. Library

- [ ] Add a book with available copies and issue the last copy; confirm available quantity reaches zero.
- [ ] Try issuing again; confirm no issue is created when no copies remain.
- [ ] Return the book and confirm quantity is restored once; repeat return and confirm it is not incremented again.
- [ ] Check fine, overdue list, and issue history.

## I. Notices and reminders

- [ ] Create an all-school notice and confirm it appears for the admin.
- [ ] Create a class-targeted notice and confirm the target class receives it.
- [ ] Mark a notification read, then unread, and confirm unread count and visual state update.
- [ ] Verify fee and exam reminders with the current supported reminder data.

## J. Dashboard and final regression

- [ ] Confirm dashboard student, teacher, class, and revenue totals match the underlying records.
- [ ] Add/edit/delete representative records and confirm dashboard/list values refresh without restarting.
- [ ] Navigate through every admin menu and test each visible button, empty state, validation error, success message, and loading state.
- [ ] Confirm inactive students/teachers are hidden from daily pickers but remain available in historical reports.
- [ ] Confirm no student, teacher, or parent portal login or landing page is reachable.
