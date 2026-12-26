# Current fee features

This inventory records the app's fee behavior before the Excel migration. The workbook findings are documented separately in [excel_analysis.md](./excel_analysis.md).

## Architecture and persistence

- The desktop app initializes SQLite through `sqflite_common_ffi`; the current database version is 27.
- The active fee workflow uses Provider, `FeeRepository`, `FeeService`, `AccountingService`, and `PaymentRepository`.
- The main fee table is reachable at `/fees`; fee assignment/editing is at `/fees/add` and `/fees/edit/:id`. Accounting routes expose payment entry, monthly receipt preview, student dues, and cashbook.
- The active models are `FeeModel`, `PaymentModel`, `StudentDueSummary`, `StudentFinancialSummary`, and `PendingFeeLine`. `StudentModel` also carries a fee-status value for display.
- The `fees` records currently use a floating-point `REAL` amount and discount, plus student, type, due date, payment date/status, and optional `voucher_month`. Migration 11 creates a partial unique index for `(student_id, voucher_month)` when the month is non-null, provided the existing data is clean enough for index creation.
- `payments` use a floating-point `REAL` amount and store student/optional fee, method, reference, remarks, receiver, date, and void metadata (`is_voided`, `voided_at`, `void_reason`). Payment history can be voided with a reason; it is not represented as a separate reversal row.
- Fee and payment money is represented as Dart `double`/SQLite `REAL`; some cashbook entries instead use integer minor units. Fee calculations round to two decimal places.

## Existing fee workflows

### Fee records and vouchers

- The Fees screen lists fee rows with student and class details, type, amount, due/payment dates, and status. It provides text search, a status filter, pagination, refresh, assignment, editing, deletion, payment history, and a mark-as-paid action.
- Manual assignment supports one student, one fee type, amount, discount, and due date. The fee-type choices are a fixed list; the form does not configure a fee structure or multiple fee heads per class.
- Bulk voucher generation creates one flat monthly tuition-fee amount for active students, optionally restricted to a class. It stores the selected `YYYY-MM` as `voucher_month`, uses a due date, and ignores duplicate student/month vouchers.
- Monthly voucher printing fetches records for a selected month and produces an A4 PDF with four vouchers per page, school name/logo, student details, month, due date, amount, and a displayed `V-<fee id>` number. The voucher number is derived from the fee row; it is not a separately stored unique number.
- The Fees list has no class or month filter. Its status filter offers Paid, Pending, and Unpaid; calculated records may also have Partial or Overdue status.

### Balances and payment recording

- The fee calculation is `max(amount - discount, 0) - non-voided payments`, rounded to two decimal places. A non-positive balance is Paid; otherwise an expired due date is Overdue, a positive partial payment is Partial, and no payment is Pending.
- Student fee statuses are populated from these calculated fee statuses.
- Recording a payment looks up a student by student ID/admission number, accepts a payment amount and method/details, and allocates it across outstanding fees. Writes run in a database transaction. The service rejects an amount greater than the student's total outstanding balance, so there is no advance-credit balance.
- Payment history is available from a fee row. A payment can be voided with a reason. Paid fee rows still expose edit and delete actions in the Fees screen.
- Confirming an eligible discipline incident creates a `Discipline fine` fee row in a transaction and links it back to the incident. The fine amount is converted from integer minor units to the fee table's `REAL` amount.
- Cashbook posting is integrated with fee payments when the accounting configuration supports it; the cashbook stores its amount in integer minor units.
- Student financial summaries expose total due, current-month and previous dues, total paid, and pending fee lines. Service queries provide students with balances and critically overdue fees; the default overdue cutoff is 30 days.

### Screens, reports, printing, and export

- **Record Payment**: student lookup, outstanding-balance summary, payment capture, and a generated PDF receipt that can be printed/downloaded. The receipt number is generated for the output and is not stored as a unique receipt record.
- **Monthly Fee Receipt**: student lookup, editable receipt preview fields, and print/download actions. Entering a received amount here changes the preview/PDF; this screen does not record a payment in the payment table.
- **Student Dues**: searchable pending fee rows and a count/summary of students with balances. It has no class or month filter, and its table displays each fee's full amount rather than its calculated remaining balance.
- **Dashboard**: displays a fee revenue figure from the fee provider.
- Existing fee outputs are PDF receipts and batch vouchers. No fee Excel import/export screen or fee-report Excel export was found. No equivalent was found for the workbook's monthly fee-card or student statement. Class-wise/monthly/daily collection reports are also missing; the defaulter workflow is partial as described above. The receipt PDF currently supplies zero for discount and fine.

## Existing code locations reviewed

- Application and dependencies: [main.dart](../lib/main.dart), [pubspec.yaml](../pubspec.yaml)
- Database and migrations: [database_helper.dart](../lib/database/database_helper.dart), [database_constants.dart](../lib/database/database_constants.dart), [accounting_schema.dart](../lib/database/accounting_schema.dart), [migrations.dart](../lib/database/migrations.dart)
- Models: [fee_model.dart](../lib/models/fee_model.dart), [payment_model.dart](../lib/models/payment_model.dart), [student_due_summary.dart](../lib/models/student_due_summary.dart), [student_model.dart](../lib/models/student_model.dart)
- Data/state/services: [fee_provider.dart](../lib/providers/fee_provider.dart), [accounting_provider.dart](../lib/providers/accounting_provider.dart), [student_provider.dart](../lib/providers/student_provider.dart), [fee_repository.dart](../lib/repositories/fee_repository.dart), [payment_repository.dart](../lib/repositories/payment_repository.dart), [fee_service.dart](../lib/services/fee_service.dart), [accounting_service.dart](../lib/services/accounting_service.dart), [cashbook_posting_service.dart](../lib/services/cashbook_posting_service.dart)
- Screens: [fee_management_screen.dart](../lib/screens/fees/fee_management_screen.dart), [fee_form_screen.dart](../lib/screens/fees/fee_form_screen.dart), [record_payment_screen.dart](../lib/screens/accounting/record_payment_screen.dart), [monthly_fee_receipt_screen.dart](../lib/screens/accounting/monthly_fee_receipt_screen.dart), [student_dues_screen.dart](../lib/screens/accounting/student_dues_screen.dart), [accounting_screen.dart](../lib/screens/accounting_screen.dart)
- PDF output: [fee_voucher_pdf_service.dart](../lib/services/fee_voucher_pdf_service.dart), [pdf_helper.dart](../lib/utils/pdf_helper.dart), [pdf_output_service.dart](../lib/services/pdf_output_service.dart)
- The separate [add_fee_screen.dart](../lib/screens/admin/add_fee_screen.dart) has no registered route found and its submit action only displays a success message. The older `Fee` JSON model in `models.dart` is distinct from the active `FeeModel` database flow.
- Existing targeted fee tests are in [fee_status_service_test.dart](../test/fee_status_service_test.dart); they cover fee/student status agreement and selected schema migration cases.

## Phase 2 boundary

No app code or database schema has been changed for the Excel migration. This is an inventory of current behavior, not a proposed design or implementation.
