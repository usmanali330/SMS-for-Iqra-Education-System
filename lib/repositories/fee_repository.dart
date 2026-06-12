import 'package:sqflite/sqflite.dart';
import '../database/database_helper.dart';
import '../database/database_constants.dart';
import '../models/fee_model.dart';
import '../utils/pagination.dart';

class FeeRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  Future<int> insertFee(FeeModel fee) async {
    final db = await _dbHelper.database;
    final data = Map<String, dynamic>.from(fee.toMap())..remove('id');
    return await db.insert(DatabaseConstants.tableFees, data);
  }

  Future<int> getPendingFeeCount() async {
    final db = await _dbHelper.database;
    final result = await db.rawQuery(
      "SELECT COUNT(*) as count FROM ${DatabaseConstants.tableFees} "
      "WHERE ${DatabaseConstants.colFeePaymentStatus} IN ('Pending', 'Unpaid', 'Partial')",
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<double> getPaidFeesTotal() async {
    final db = await _dbHelper.database;
    final result = await db.rawQuery(
      "SELECT SUM(${DatabaseConstants.colFeeAmount}) as total "
      "FROM ${DatabaseConstants.tableFees} "
      "WHERE ${DatabaseConstants.colFeePaymentStatus} = 'Paid'",
    );
    return (result.first['total'] as num?)?.toDouble() ?? 0;
  }

  Future<int> getFeeCount({String? status, String? query}) async {
    final db = await _dbHelper.database;
    final parts = <String>[];
    final args = <Object?>[];
    _applyFilters(parts, args, status: status, query: query);
    final where = parts.isEmpty ? null : parts.join(' AND ');
    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM ${DatabaseConstants.tableFees}'
      '${where != null ? ' WHERE $where' : ''}',
      args,
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<List<FeeModel>> getFeesPage({
    int limit = kPageSize,
    int offset = 0,
    String? status,
    String? query,
  }) async {
    final db = await _dbHelper.database;
    final parts = <String>[];
    final args = <Object?>[];
    _applyFilters(parts, args, status: status, query: query);
    final List<Map<String, dynamic>> maps = await db.query(
      DatabaseConstants.tableFees,
      where: parts.isEmpty ? null : parts.join(' AND '),
      whereArgs: args.isEmpty ? null : args,
      orderBy: '${DatabaseConstants.colId} DESC',
      limit: limit,
      offset: offset,
    );
    return List.generate(maps.length, (i) => FeeModel.fromMap(maps[i]));
  }

  Future<List<FeeModel>> getFeesByStudent(int studentId, {int? limit, int? offset}) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      DatabaseConstants.tableFees,
      where: '${DatabaseConstants.colFeeStudentId} = ?',
      whereArgs: [studentId],
      orderBy: '${DatabaseConstants.colFeeDueDate} DESC',
      limit: limit,
      offset: offset,
    );
    return List.generate(maps.length, (i) => FeeModel.fromMap(maps[i]));
  }

  Future<List<FeeModel>> getPendingFees({int limit = kPageSize, int offset = 0}) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      DatabaseConstants.tableFees,
      where:
          "${DatabaseConstants.colFeePaymentStatus} IN ('Pending', 'Unpaid', 'Partial')",
      orderBy: '${DatabaseConstants.colFeeDueDate} ASC',
      limit: limit,
      offset: offset,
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

  Future<List<FeeModel>> getAllFees({int? limit, int? offset}) =>
      getFeesPage(limit: limit ?? kPageSize, offset: offset ?? 0);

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

  void _applyFilters(
    List<String> parts,
    List<Object?> args, {
    String? status,
    String? query,
  }) {
    if (status != null && status.isNotEmpty) {
      parts.add('${DatabaseConstants.colFeePaymentStatus} = ?');
      args.add(status);
    }
    final trimmed = query?.trim();
    if (trimmed != null && trimmed.isNotEmpty) {
      parts.add(
        '(${DatabaseConstants.colFeeType} LIKE ? OR '
        '${DatabaseConstants.colFeeStudentId} IN ('
        'SELECT ${DatabaseConstants.colId} FROM ${DatabaseConstants.tableStudents} '
        'WHERE ${DatabaseConstants.colStudentFirstName} LIKE ? OR '
        '${DatabaseConstants.colStudentLastName} LIKE ?))',
      );
      final q = '%$trimmed%';
      args.addAll([q, q, q]);
    }
  }
}
