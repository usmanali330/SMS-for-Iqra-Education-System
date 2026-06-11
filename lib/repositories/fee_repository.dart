import 'package:sqflite/sqflite.dart';
import '../database/database_helper.dart';
import '../database/database_constants.dart';
import '../models/fee_model.dart';

class FeeRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  Future<int> insertFee(FeeModel fee) async {
    final db = await _dbHelper.database;
    final data = Map<String, dynamic>.from(fee.toMap())..remove('id');
    return await db.insert(DatabaseConstants.tableFees, data);
  }

  Future<List<FeeModel>> getFeesByStudent(int studentId) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      DatabaseConstants.tableFees,
      where: '${DatabaseConstants.colFeeStudentId} = ?',
      whereArgs: [studentId],
      orderBy: '${DatabaseConstants.colFeeDueDate} DESC',
    );
    return List.generate(maps.length, (i) => FeeModel.fromMap(maps[i]));
  }

  Future<List<FeeModel>> getPendingFees() async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      DatabaseConstants.tableFees,
      where:
          "${DatabaseConstants.colFeePaymentStatus} IN ('Pending', 'Unpaid', 'Partial')",
      orderBy: '${DatabaseConstants.colFeeDueDate} ASC',
    );
    return List.generate(maps.length, (i) => FeeModel.fromMap(maps[i]));
  }

  Future<FeeModel?> getFeeById(int id) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      DatabaseConstants.tableFees,
      where: '${DatabaseConstants.colId} = ?',
      whereArgs: [id],
    );
    if (maps.isEmpty) return null;
    return FeeModel.fromMap(maps.first);
  }

  Future<List<FeeModel>> getAllFees() async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(DatabaseConstants.tableFees);
    return List.generate(maps.length, (i) => FeeModel.fromMap(maps[i]));
  }

  Future<int> updateFee(FeeModel fee) async {
    final db = await _dbHelper.database;
    final data = Map<String, dynamic>.from(fee.toMap())..remove('id');
    return await db.update(
      DatabaseConstants.tableFees,
      data,
      where: '${DatabaseConstants.colId} = ?',
      whereArgs: [fee.id],
    );
  }

  Future<int> deleteFee(int id) async {
    final db = await _dbHelper.database;
    return await db.delete(
      DatabaseConstants.tableFees,
      where: '${DatabaseConstants.colId} = ?',
      whereArgs: [id],
    );
  }
}
