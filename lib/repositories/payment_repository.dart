import 'package:sqflite/sqflite.dart';

import '../database/database_constants.dart';
import '../database/database_helper.dart';
import '../models/payment_model.dart';

class PaymentRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  Future<int> insertPayment(PaymentModel payment, {DatabaseExecutor? executor}) async {
    final db = executor ?? await _dbHelper.database;
    if (db == null) return 0;
    final data = Map<String, dynamic>.from(payment.toMap())..remove('id');
    return await db.insert(DatabaseConstants.tablePayments, data);
  }

  Future<double> getPaidAmountForFee(int feeId, {DatabaseExecutor? executor}) async {
    final db = executor ?? await _dbHelper.database;
    if (db == null) return 0.0;
    final result = await db.rawQuery(
      'SELECT COALESCE(SUM(${DatabaseConstants.colPaymentAmount}), 0) as total '
      'FROM ${DatabaseConstants.tablePayments} '
      'WHERE ${DatabaseConstants.colPaymentFeeId} = ? '
      'AND COALESCE(${DatabaseConstants.colPaymentIsVoided}, 0) = 0',
      [feeId],
    );
    return (result.first['total'] as num?)?.toDouble() ?? 0;
  }

  Future<List<PaymentModel>> getPaymentsByStudent(int studentId, {int limit = 50}) async {
    final db = await _dbHelper.database;
    if (db == null) return [];
    final maps = await db.query(
      DatabaseConstants.tablePayments,
      where: '${DatabaseConstants.colPaymentStudentId} = ?',
      whereArgs: [studentId],
      orderBy: '${DatabaseConstants.colId} DESC',
      limit: limit,
    );
    return maps.map(PaymentModel.fromMap).toList();
  }

  Future<List<PaymentModel>> getPaymentsByFee(int feeId) async {
    final db = await _dbHelper.database;
    if (db == null) return [];
    final rows = await db.query(
      DatabaseConstants.tablePayments,
      where: '${DatabaseConstants.colPaymentFeeId} = ?',
      whereArgs: [feeId],
      orderBy: '${DatabaseConstants.colPaymentDate} DESC, id DESC',
    );
    return rows.map(PaymentModel.fromMap).toList();
  }

  Future<List<PaymentModel>> getRecentPayments({int limit = 10}) async {
    final db = await _dbHelper.database;
    if (db == null) return [];
    final maps = await db.query(
      DatabaseConstants.tablePayments,
      orderBy: '${DatabaseConstants.colId} DESC',
      limit: limit,
    );
    return maps.map(PaymentModel.fromMap).toList();
  }
}
