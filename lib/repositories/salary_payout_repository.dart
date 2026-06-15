import 'package:sqflite/sqflite.dart';

import '../database/database_constants.dart';
import '../database/database_helper.dart';
import '../models/salary_payout_model.dart';

class SalaryPayoutRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  Future<int> insertPayout(SalaryPayoutModel payout, {DatabaseExecutor? executor}) async {
    final db = executor ?? await _dbHelper.database;
    if (db == null) return 0;
    final data = Map<String, dynamic>.from(payout.toMap())..remove('id');
    return await db.insert(DatabaseConstants.tableSalaryPayouts, data);
  }

  Future<int> updatePayout(SalaryPayoutModel payout) async {
    final db = await _dbHelper.database;
    if (db == null) return 0;
    final data = Map<String, dynamic>.from(payout.toMap())..remove('id');
    return await db.update(
      DatabaseConstants.tableSalaryPayouts,
      data,
      where: '${DatabaseConstants.colId} = ?',
      whereArgs: [payout.id],
    );
  }

  Future<List<SalaryPayoutModel>> getRecentPayouts({int limit = 10}) async {
    final db = await _dbHelper.database;
    if (db == null) return [];
    final maps = await db.query(
      DatabaseConstants.tableSalaryPayouts,
      orderBy: '${DatabaseConstants.colId} DESC',
      limit: limit,
    );
    return maps.map(SalaryPayoutModel.fromMap).toList();
  }

  Future<List<SalaryPayoutModel>> getPayoutsByTeacher(int teacherId) async {
    final db = await _dbHelper.database;
    if (db == null) return [];
    final maps = await db.query(
      DatabaseConstants.tableSalaryPayouts,
      where: '${DatabaseConstants.colSalaryPayoutTeacherId} = ?',
      whereArgs: [teacherId],
      orderBy: '${DatabaseConstants.colSalaryPayoutMonth} DESC',
    );
    return maps.map(SalaryPayoutModel.fromMap).toList();
  }

  Future<double> getTotalPaidAmount() async {
    final db = await _dbHelper.database;
    if (db == null) return 0.0;
    final result = await db.rawQuery(
      "SELECT COALESCE(SUM(${DatabaseConstants.colSalaryPayoutAmount}), 0) as total "
      "FROM ${DatabaseConstants.tableSalaryPayouts} "
      "WHERE ${DatabaseConstants.colSalaryPayoutStatus} = 'Paid'",
    );
    return (result.first['total'] as num?)?.toDouble() ?? 0;
  }

  Future<double> getPendingSalaryTotal() async {
    final db = await _dbHelper.database;
    if (db == null) return 0.0;
    final now = DateTime.now();
    final currentMonth = '${now.year}-${now.month.toString().padLeft(2, '0')}';

    final result = await db.rawQuery(
      "SELECT COALESCE(SUM(t.${DatabaseConstants.colTeacherSalary}), 0) as total "
      "FROM ${DatabaseConstants.tableTeachers} t "
      "WHERE t.${DatabaseConstants.colStatus} = 1 "
      "AND t.${DatabaseConstants.colTeacherSalary} > 0 "
      "AND t.${DatabaseConstants.colId} NOT IN ("
      "  SELECT ${DatabaseConstants.colSalaryPayoutTeacherId} "
      "  FROM ${DatabaseConstants.tableSalaryPayouts} "
      "  WHERE ${DatabaseConstants.colSalaryPayoutMonth} = ? "
      "  AND ${DatabaseConstants.colSalaryPayoutStatus} = 'Paid'"
      ")",
      [currentMonth],
    );
    return (result.first['total'] as num?)?.toDouble() ?? 0;
  }

  Future<bool> hasPayoutForMonth(int teacherId, String month) async {
    final db = await _dbHelper.database;
    if (db == null) return false;
    final result = await db.rawQuery(
      "SELECT COUNT(*) as count FROM ${DatabaseConstants.tableSalaryPayouts} "
      "WHERE ${DatabaseConstants.colSalaryPayoutTeacherId} = ? "
      "AND ${DatabaseConstants.colSalaryPayoutMonth} = ?",
      [teacherId, month],
    );
    return (Sqflite.firstIntValue(result) ?? 0) > 0;
  }
}
