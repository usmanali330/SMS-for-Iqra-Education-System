import 'package:sqflite/sqflite.dart';
import 'database_constants.dart';

class PayrollSchema {
  static Future<void> createTables(DatabaseExecutor db) async {
    await db.execute('''CREATE TABLE IF NOT EXISTS ${DatabaseConstants.tablePayrollSetup} (
      staff_id INTEGER PRIMARY KEY,
      basic_pay INTEGER NOT NULL DEFAULT 0,
      allowances INTEGER NOT NULL DEFAULT 0,
      deductions INTEGER NOT NULL DEFAULT 0,
      updated_at TEXT NOT NULL,
      FOREIGN KEY(staff_id) REFERENCES ${DatabaseConstants.tableTeachers}(id)
    )''');
    await db.execute('''CREATE TABLE IF NOT EXISTS ${DatabaseConstants.tablePayroll} (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      staff_id INTEGER NOT NULL,
      month TEXT NOT NULL,
      basic_pay INTEGER NOT NULL,
      allowances INTEGER NOT NULL DEFAULT 0,
      deductions INTEGER NOT NULL DEFAULT 0,
      gross_pay INTEGER NOT NULL,
      net_pay INTEGER NOT NULL,
      paid_amount INTEGER NOT NULL DEFAULT 0,
      status TEXT NOT NULL DEFAULT 'Draft' CHECK(status IN ('Draft','Approved','Partially Paid','Paid')),
      approved_at TEXT,
      notes TEXT,
      created_at TEXT NOT NULL,
      UNIQUE(staff_id,month),
      FOREIGN KEY(staff_id) REFERENCES ${DatabaseConstants.tableTeachers}(id)
    )''');
    await db.execute('''CREATE TABLE IF NOT EXISTS ${DatabaseConstants.tablePayrollAdjustments} (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      payroll_id INTEGER NOT NULL,
      type TEXT NOT NULL CHECK(type IN ('Absence','Advance','Loan','Bonus','Fine')),
      description TEXT,
      amount INTEGER NOT NULL CHECK(amount >= 0),
      FOREIGN KEY(payroll_id) REFERENCES ${DatabaseConstants.tablePayroll}(id)
    )''');
    await db.execute('''CREATE TABLE IF NOT EXISTS ${DatabaseConstants.tablePayrollPayments} (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      payroll_id INTEGER NOT NULL,
      payment_date TEXT NOT NULL,
      amount INTEGER NOT NULL CHECK(amount > 0),
      method TEXT NOT NULL,
      reference TEXT,
      cashbook_entry_id INTEGER UNIQUE,
      created_at TEXT NOT NULL,
      FOREIGN KEY(payroll_id) REFERENCES ${DatabaseConstants.tablePayroll}(id),
      FOREIGN KEY(cashbook_entry_id) REFERENCES ${DatabaseConstants.tableCashbookEntries}(id)
    )''');
    await db.execute('CREATE INDEX IF NOT EXISTS idx_payroll_month ON ${DatabaseConstants.tablePayroll}(month,status)');
    await db.execute('CREATE INDEX IF NOT EXISTS idx_payroll_staff ON ${DatabaseConstants.tablePayroll}(staff_id,month)');
  }
}
