import 'package:sqflite/sqflite.dart';
import '../database/database_helper.dart';
import '../database/database_constants.dart';
import '../models/fee_model.dart';
import '../utils/pagination.dart';
import '../services/fee_service.dart';

class FeeRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  Future<int> insertFee(FeeModel fee) async {
    final db = await _dbHelper.database;
    if (db == null) return 0;
    return db.transaction((txn) async {
      final data = Map<String, dynamic>.from(fee.toMap())
        ..remove('id')
        ..remove(DatabaseConstants.colFeePaymentStatus);
      final id = await txn.insert(DatabaseConstants.tableFees, data);
      await FeeService().syncStudentStatuses(txn, fee.studentId);
      return id;
    });
  }

  Future<int> generateMonthlyVouchers({
    required String month,
    required String dueDate,
    required double amount,
    int? classId,
  }) async {
    final db = await _dbHelper.database;
    if (db == null) return 0;
    return db.transaction((txn) async {
      final students = await txn.query(
        DatabaseConstants.tableStudents,
        columns: [DatabaseConstants.colId],
        where: classId == null
            ? '${DatabaseConstants.colStatus} = ?'
            : '${DatabaseConstants.colStatus} = ? AND ${DatabaseConstants.colStudentClassId} = ?',
        whereArgs: classId == null ? [1] : [1, classId],
      );
      var created = 0;
      final affectedStudents = <int>[];
      for (final student in students) {
        final id = await txn.insert(
          DatabaseConstants.tableFees,
          {
            DatabaseConstants.colFeeStudentId: student[DatabaseConstants.colId],
            DatabaseConstants.colFeeType: 'Tuition Fee',
            DatabaseConstants.colFeeAmount: amount,
            DatabaseConstants.colFeeDueDate: dueDate,
            DatabaseConstants.colFeePaymentDate: null,
            DatabaseConstants.colFeeVoucherMonth: month,
          },
          conflictAlgorithm: ConflictAlgorithm.ignore,
        );
        if (id > 0) {
          created++;
          affectedStudents.add(student[DatabaseConstants.colId] as int);
        }
      }
      for (final studentId in affectedStudents) {
        await FeeService().syncStudentStatuses(txn, studentId);
      }
      return created;
    });
  }

  Future<List<FeeModel>> getVouchersByMonth(String month) async {
    final db = await _dbHelper.database;
    if (db == null) return [];
    final rows = await db.query(
      DatabaseConstants.tableFees,
      where: '${DatabaseConstants.colFeeVoucherMonth} = ?',
      whereArgs: [month],
      orderBy: '${DatabaseConstants.colFeeStudentId} ASC',
    );
    return rows.map(FeeModel.fromMap).toList();
  }

  Future<int> getPendingFeeCount() async {
    final db = await _dbHelper.database;
    if (db == null) return 0;
    final rows = await FeeService().getFeesByStatus('Unpaid', limit: 100000);
    return rows.length;
  }

  Future<double> getPaidFeesTotal() async {
    final db = await _dbHelper.database;
    if (db == null) return 0;
    final result = await db.rawQuery(
      'SELECT COALESCE(SUM(amount), 0) AS total FROM payments '
      'WHERE COALESCE(is_voided, 0) = 0',
    );
    return (result.first['total'] as num?)?.toDouble() ?? 0;
  }

  Future<int> getFeeCount({String? status, String? query}) async {
    final db = await _dbHelper.database;
    if (db == null) return 0;
    final parts = <String>[];
    final args = <Object?>[];
    _applyFilters(parts, args, status: null, query: query);
    final where = parts.isEmpty ? null : parts.join(' AND ');
    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM ${DatabaseConstants.tableFees}'
      '${where != null ? ' WHERE $where' : ''}',
      args,
    );
    final rawCount = Sqflite.firstIntValue(result) ?? 0;
    if (status == null) return rawCount;
    final all = await getFeesPage(limit: 100000, query: query);
    return (await FeeService().applyStatuses(all))
        .where((fee) => status == 'Unpaid'
            ? fee.paymentStatus != 'Paid'
            : fee.paymentStatus == status)
        .length;
  }

  Future<List<FeeModel>> getFeesPage({
    int limit = kPageSize,
    int offset = 0,
    String? status,
    String? query,
  }) async {
    final db = await _dbHelper.database;
    if (db == null) return [];
    final parts = <String>[];
    final args = <Object?>[];
    _applyFilters(parts, args, status: null, query: query);
    final List<Map<String, dynamic>> maps = await db.query(
      DatabaseConstants.tableFees,
      where: parts.isEmpty ? null : parts.join(' AND '),
      whereArgs: args.isEmpty ? null : args,
      orderBy: '${DatabaseConstants.colId} DESC',
      limit: limit,
      offset: offset,
    );
    final fees = maps.map(FeeModel.fromMap).toList();
    if (status == null) return FeeService().applyStatuses(fees);
    final all = await db.query(
      DatabaseConstants.tableFees,
      where: parts.isEmpty ? null : parts.join(' AND '),
      whereArgs: args.isEmpty ? null : args,
      orderBy: '${DatabaseConstants.colId} DESC',
    );
    final computed = await FeeService().applyStatuses(all.map(FeeModel.fromMap).toList());
    final matched = computed.where((fee) => status == 'Unpaid'
        ? fee.paymentStatus != 'Paid'
        : fee.paymentStatus == status).toList();
    return matched.skip(offset).take(limit).toList();
  }

  Future<List<FeeModel>> getFeesByStudent(int studentId, {int? limit, int? offset}) async {
    final db = await _dbHelper.database;
    if (db == null) return [];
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

  Future<List<FeeModel>> getPendingFeesByStudent(int studentId) async {
    final db = await _dbHelper.database;
    if (db == null) return [];
    final maps = await db.query(
      DatabaseConstants.tableFees,
      where: '${DatabaseConstants.colFeeStudentId} = ?',
      whereArgs: [studentId],
      orderBy: '${DatabaseConstants.colFeeDueDate} ASC',
    );
    final fees = await FeeService().applyStatuses(maps.map(FeeModel.fromMap).toList());
    return fees.where((fee) => fee.paymentStatus != 'Paid').toList();
  }

  Future<List<Map<String, dynamic>>> getStudentDueAggregates({String? query}) async {
    return FeeService().studentDueAggregates(query: query);
  }

  Future<List<Map<String, dynamic>>> getCriticallyOverdueStudents({
    required String cutoffDate,
  }) async {
    return FeeService().studentDueAggregates(overdueBefore: cutoffDate);
  }

  Future<List<FeeModel>> getPendingFees({int limit = kPageSize, int offset = 0}) async {
    return FeeService().getFeesByStatus('Unpaid', limit: limit, offset: offset);
  }

  Future<FeeModel?> getFeeById(int id) async {
    final db = await _dbHelper.database;
    if (db == null) return null;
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
    if (db == null) return 0;
    return db.transaction((txn) async {
      final data = Map<String, dynamic>.from(fee.toMap())
        ..remove('id')
        ..remove(DatabaseConstants.colFeePaymentStatus);
      final count = await txn.update(
        DatabaseConstants.tableFees,
        data,
        where: '${DatabaseConstants.colId} = ?',
        whereArgs: [fee.id],
      );
      await FeeService().syncStudentStatuses(txn, fee.studentId);
      return count;
    });
  }

  Future<int> deleteFee(int id) async {
    final db = await _dbHelper.database;
    if (db == null) return 0;
    return db.transaction((txn) async {
      final rows = await txn.query(
        DatabaseConstants.tableFees,
        columns: [DatabaseConstants.colFeeStudentId],
        where: '${DatabaseConstants.colId} = ?',
        whereArgs: [id],
        limit: 1,
      );
      if (rows.isEmpty) return 0;
      final studentId = rows.single[DatabaseConstants.colFeeStudentId] as int?;
      final deleted = await txn.delete(
        DatabaseConstants.tableFees,
        where: '${DatabaseConstants.colId} = ?',
        whereArgs: [id],
      );
      if (studentId != null) {
        await FeeService().syncStudentStatuses(txn, studentId);
      }
      return deleted;
    });
  }

  void _applyFilters(
    List<String> parts,
    List<Object?> args, {
    String? status,
    String? query,
  }) {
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
