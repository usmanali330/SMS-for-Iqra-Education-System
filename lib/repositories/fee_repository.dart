import 'package:sqflite/sqflite.dart';
import '../database/database_helper.dart';
import '../database/database_constants.dart';
import '../models/fee_model.dart';

class FeeRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  Future<int> insertFee(FeeModel fee) async {
    final db = await _dbHelper.database;
    return await db.insert(DatabaseConstants.tableFees, fee.toMap());
  }

  Future<List<FeeModel>> getFeesByStudent(int studentId) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      DatabaseConstants.tableFees,
      where: '${DatabaseConstants.colFeeStudentId} = ?',
      orderBy: '${DatabaseConstants.colFeeDueDate} DESC',
    );
    return List.generate(maps.length, (i) => FeeModel.fromMap(maps[i]));
  }

  Future<List<FeeModel>> getAllFees() async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(DatabaseConstants.tableFees);
    return List.generate(maps.length, (i) => FeeModel.fromMap(maps[i]));
  }

  Future<int> updateFee(FeeModel fee) async {
    final db = await _dbHelper.database;
    return await db.update(
      DatabaseConstants.tableFees,
      fee.toMap(),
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
