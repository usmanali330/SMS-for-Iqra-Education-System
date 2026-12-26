import 'package:sqflite/sqflite.dart';

/// Tables for the fee register, which mirrors the school's fee workbook:
/// Settings, Students, Bills and Payments. Amounts are whole rupees.
class FeeRegisterSchema {
  const FeeRegisterSchema._();

  static const settingsTable = 'fee_register_settings';
  static const studentsTable = 'fee_register_students';
  static const billsTable = 'fee_register_bills';
  static const paymentsTable = 'fee_register_payments';

  /// Net amount of one Bills row (the sheet's "Total" column).
  static const billTotalSql =
      '(monthly_fee + admission_fee + exam_fee + transport + copies + others - discount)';

  /// Current balance of a student: opening + all billed - all paid.
  static String balanceSql(String studentId) =>
      '''
    (COALESCE((SELECT opening_balance FROM $studentsTable
        WHERE student_id = $studentId), 0)
     + COALESCE((SELECT SUM($billTotalSql) FROM $billsTable
        WHERE student_id = $studentId), 0)
     - COALESCE((SELECT SUM(amount) FROM $paymentsTable
        WHERE student_id = $studentId AND voided_at IS NULL), 0))''';

  static Future<void> createTables(DatabaseExecutor db) async {
    const statements = [
      '''
      CREATE TABLE IF NOT EXISTS $settingsTable (
        id INTEGER PRIMARY KEY CHECK (id = 1),
        school_name TEXT,
        address TEXT,
        mobile TEXT,
        due_note TEXT NOT NULL DEFAULT 'Fee 10 tareekh tak jama karayein.',
        session_start_month INTEGER NOT NULL DEFAULT 4
          CHECK (session_start_month BETWEEN 1 AND 12),
        first_session_year INTEGER
      )
      ''',
      '''
      CREATE TABLE IF NOT EXISTS $studentsTable (
        student_id INTEGER PRIMARY KEY,
        monthly_fee INTEGER NOT NULL DEFAULT 0 CHECK (monthly_fee >= 0),
        transport_fee INTEGER NOT NULL DEFAULT 0 CHECK (transport_fee >= 0),
        discount INTEGER NOT NULL DEFAULT 0 CHECK (discount >= 0),
        opening_balance INTEGER NOT NULL DEFAULT 0,
        remarks TEXT,
        FOREIGN KEY (student_id) REFERENCES students(id) ON DELETE CASCADE
      )
      ''',
      '''
      CREATE TABLE IF NOT EXISTS $billsTable (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        student_id INTEGER NOT NULL,
        month TEXT NOT NULL,
        bill_date TEXT NOT NULL,
        class_name TEXT,
        monthly_fee INTEGER NOT NULL DEFAULT 0 CHECK (monthly_fee >= 0),
        admission_fee INTEGER NOT NULL DEFAULT 0 CHECK (admission_fee >= 0),
        exam_fee INTEGER NOT NULL DEFAULT 0 CHECK (exam_fee >= 0),
        transport INTEGER NOT NULL DEFAULT 0 CHECK (transport >= 0),
        copies INTEGER NOT NULL DEFAULT 0 CHECK (copies >= 0),
        others INTEGER NOT NULL DEFAULT 0 CHECK (others >= 0),
        discount INTEGER NOT NULL DEFAULT 0 CHECK (discount >= 0),
        remarks TEXT,
        UNIQUE (student_id, month),
        FOREIGN KEY (student_id) REFERENCES students(id) ON DELETE RESTRICT
      )
      ''',
      '''
      CREATE TABLE IF NOT EXISTS $paymentsTable (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        student_id INTEGER NOT NULL,
        payment_date TEXT NOT NULL,
        receipt_no TEXT NOT NULL,
        for_month TEXT NOT NULL,
        amount INTEGER NOT NULL CHECK (amount > 0),
        remarks TEXT,
        voided_at TEXT,
        void_reason TEXT,
        created_at TEXT NOT NULL,
        FOREIGN KEY (student_id) REFERENCES students(id) ON DELETE RESTRICT
      )
      ''',
      'CREATE UNIQUE INDEX IF NOT EXISTS uq_fee_register_receipt '
          'ON $paymentsTable(receipt_no) WHERE voided_at IS NULL',
      'CREATE INDEX IF NOT EXISTS idx_fee_register_payments_student '
          'ON $paymentsTable(student_id, for_month)',
      'CREATE INDEX IF NOT EXISTS idx_fee_register_bills_month '
          'ON $billsTable(month)',
      'INSERT OR IGNORE INTO $settingsTable (id) VALUES (1)',
    ];
    for (final statement in statements) {
      await db.execute(statement);
    }
  }

  /// Creates the tables and carries each student's unpaid amount from the old
  /// `fees`/`payments` tables into Opening Balance. The old rows are kept.
  static Future<void> migrate(DatabaseExecutor db) async {
    await createTables(db);
    await db.execute('''
      INSERT OR IGNORE INTO $studentsTable (student_id, opening_balance, remarks)
      SELECT student_id, due, 'Unpaid fee carried from the old fee records'
      FROM (
        SELECT f.student_id, CAST(ROUND(SUM(MAX(
          f.amount - COALESCE(f.discount_amount, 0) - COALESCE((
            SELECT SUM(p.amount) FROM payments p
            WHERE p.fee_id = f.id AND COALESCE(p.is_voided, 0) = 0), 0),
          0))) AS INTEGER) AS due
        FROM fees f JOIN students s ON s.id = f.student_id
        GROUP BY f.student_id
      ) WHERE due > 0
    ''');
  }
}
