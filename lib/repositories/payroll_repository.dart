import 'package:sqflite/sqflite.dart';
import '../database/database_constants.dart';
import '../database/database_helper.dart';
import '../models/payroll_model.dart';

class PayrollRepository {
  final _helper = DatabaseHelper();
  Future<List<PayrollRecord>> list({String? month}) async {
    final db = await _helper.database;
    if (db == null) return [];
    final rows = await db.rawQuery(
      'SELECT p.*, t.name AS staff_name FROM ${DatabaseConstants.tablePayroll} p JOIN ${DatabaseConstants.tableTeachers} t ON t.id=p.staff_id ${month == null ? '' : 'WHERE p.month=?'} ORDER BY p.month DESC,staff_name',
      [if (month != null) month],
    );
    return rows.map(PayrollRecord.fromMap).toList();
  }

  Future<List<PayrollAdjustment>> adjustments(int payrollId) async {
    final db = await _helper.database;
    if (db == null) return [];
    final rows = await db.query(
      DatabaseConstants.tablePayrollAdjustments,
      where: 'payroll_id=?',
      whereArgs: [payrollId],
      orderBy: 'id',
    );
    return rows.map(PayrollAdjustment.fromMap).toList();
  }

  Future<Map<String, Object?>?> setup(int staffId) async {
    final db = await _helper.database;
    if (db == null) return null;
    final rows = await db.query(
      DatabaseConstants.tablePayrollSetup,
      where: 'staff_id=?',
      whereArgs: [staffId],
      limit: 1,
    );
    return rows.isEmpty ? null : rows.first;
  }

  Future<void> saveSetup({
    required int staffId,
    required int basicPay,
    required int allowances,
    required int deductions,
  }) async {
    final db = await _helper.database;
    if (db == null) throw StateError('Database unavailable');
    await db.insert(DatabaseConstants.tablePayrollSetup, {
      'staff_id': staffId,
      'basic_pay': basicPay,
      'allowances': allowances,
      'deductions': deductions,
      'updated_at': DateTime.now().toIso8601String(),
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }
}
