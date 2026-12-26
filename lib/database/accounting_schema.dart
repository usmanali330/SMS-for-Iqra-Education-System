import 'package:sqflite/sqflite.dart';

import 'database_constants.dart';

/// Shared DDL for accounting-related tables (used in onCreate and migrations).
class AccountingSchema {
  static Future<void> createTables(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS ${DatabaseConstants.tablePayments} (
        ${DatabaseConstants.colId} INTEGER PRIMARY KEY AUTOINCREMENT,
        ${DatabaseConstants.colPaymentFeeId} INTEGER,
        ${DatabaseConstants.colPaymentStudentId} INTEGER NOT NULL,
        ${DatabaseConstants.colPaymentAmount} REAL NOT NULL,
        ${DatabaseConstants.colPaymentMethod} TEXT,
        ${DatabaseConstants.colPaymentReference} TEXT,
        ${DatabaseConstants.colPaymentRemarks} TEXT,
        ${DatabaseConstants.colPaymentReceivedBy} TEXT,
        ${DatabaseConstants.colPaymentDate} TEXT,
        ${DatabaseConstants.colCreatedAt} TEXT,
        ${DatabaseConstants.colPaymentIsVoided} INTEGER NOT NULL DEFAULT 0,
        ${DatabaseConstants.colPaymentVoidedAt} TEXT,
        ${DatabaseConstants.colPaymentVoidReason} TEXT,
        FOREIGN KEY (${DatabaseConstants.colPaymentFeeId}) REFERENCES ${DatabaseConstants.tableFees} (${DatabaseConstants.colId}) ON DELETE SET NULL,
        FOREIGN KEY (${DatabaseConstants.colPaymentStudentId}) REFERENCES ${DatabaseConstants.tableStudents} (${DatabaseConstants.colId}) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS ${DatabaseConstants.tableSalaryPayouts} (
        ${DatabaseConstants.colId} INTEGER PRIMARY KEY AUTOINCREMENT,
        ${DatabaseConstants.colSalaryPayoutTeacherId} INTEGER NOT NULL,
        ${DatabaseConstants.colSalaryPayoutAmount} REAL NOT NULL,
        ${DatabaseConstants.colSalaryPayoutMonth} TEXT NOT NULL,
        ${DatabaseConstants.colSalaryPayoutPaymentDate} TEXT,
        ${DatabaseConstants.colSalaryPayoutStatus} TEXT DEFAULT 'Paid',
        ${DatabaseConstants.colSalaryPayoutMethod} TEXT,
        ${DatabaseConstants.colSalaryPayoutReference} TEXT,
        ${DatabaseConstants.colSalaryPayoutRemarks} TEXT,
        ${DatabaseConstants.colCreatedAt} TEXT,
        FOREIGN KEY (${DatabaseConstants.colSalaryPayoutTeacherId}) REFERENCES ${DatabaseConstants.tableTeachers} (${DatabaseConstants.colId}) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS ${DatabaseConstants.tableWarningLetters} (
        ${DatabaseConstants.colId} INTEGER PRIMARY KEY AUTOINCREMENT,
        ${DatabaseConstants.colWarningStudentId} INTEGER NOT NULL,
        ${DatabaseConstants.colWarningSubject} TEXT,
        ${DatabaseConstants.colWarningContent} TEXT,
        ${DatabaseConstants.colWarningOverdueAmount} REAL,
        ${DatabaseConstants.colWarningGeneratedDate} TEXT,
        FOREIGN KEY (${DatabaseConstants.colWarningStudentId}) REFERENCES ${DatabaseConstants.tableStudents} (${DatabaseConstants.colId}) ON DELETE CASCADE
      )
    ''');

    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_payments_student ON ${DatabaseConstants.tablePayments} (${DatabaseConstants.colPaymentStudentId})',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_payments_fee ON ${DatabaseConstants.tablePayments} (${DatabaseConstants.colPaymentFeeId})',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_salary_payouts_teacher ON ${DatabaseConstants.tableSalaryPayouts} (${DatabaseConstants.colSalaryPayoutTeacherId})',
    );
  }
}
