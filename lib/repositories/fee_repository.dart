import 'package:sqflite/sqflite.dart';
import '../database/database_helper.dart';
import '../database/database_constants.dart';
import '../models/fee_model.dart';
import '../utils/pagination.dart';

class FeeRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  Future<int> insertFee(FeeModel fee) async {
    final db = await _dbHelper.database;
    if (db == null) return 0;
    final data = Map<String, dynamic>.from(fee.toMap())..remove('id');
    return await db.insert(DatabaseConstants.tableFees, data);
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
      for (final student in students) {
        final id = await txn.insert(
          DatabaseConstants.tableFees,
          {
            DatabaseConstants.colFeeStudentId: student[DatabaseConstants.colId],
            DatabaseConstants.colFeeType: 'Tuition Fee',
            DatabaseConstants.colFeeAmount: amount,
            DatabaseConstants.colFeeDueDate: dueDate,
            DatabaseConstants.colFeePaymentDate: null,
            DatabaseConstants.colFeePaymentStatus: 'Pending',
            DatabaseConstants.colFeeVoucherMonth: month,
          },
          conflictAlgorithm: ConflictAlgorithm.ignore,
        );
        if (id > 0) created++;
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
    final result = await db.rawQuery(
      "SELECT COUNT(*) as count FROM ${DatabaseConstants.tableFees} "
      "WHERE ${DatabaseConstants.colFeePaymentStatus} IN ('Pending', 'Unpaid', 'Partial')",
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<double> getPaidFeesTotal() async {
    final db = await _dbHelper.database;
    if (db == null) return 0;
    final result = await db.rawQuery(
      "SELECT SUM(${DatabaseConstants.colFeeAmount}) as total "
      "FROM ${DatabaseConstants.tableFees} "
      "WHERE ${DatabaseConstants.colFeePaymentStatus} = 'Paid'",
    );
    return (result.first['total'] as num?)?.toDouble() ?? 0;
  }

  Future<int> getFeeCount({String? status, String? query}) async {
    final db = await _dbHelper.database;
    if (db == null) return 0;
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
    if (db == null) return [];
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
      where:
          '${DatabaseConstants.colFeeStudentId} = ? AND '
          "${DatabaseConstants.colFeePaymentStatus} IN ('Pending', 'Unpaid', 'Partial')",
      whereArgs: [studentId],
      orderBy: '${DatabaseConstants.colFeeDueDate} ASC',
    );
    return maps.map(FeeModel.fromMap).toList();
  }

  Future<List<Map<String, dynamic>>> getStudentDueAggregates({String? query}) async {
    final db = await _dbHelper.database;
    if (db == null) return [];
    final args = <Object?>[];
    var studentFilter = '';

    final trimmed = query?.trim();
    if (trimmed != null && trimmed.isNotEmpty) {
      studentFilter = '''
        AND f.${DatabaseConstants.colFeeStudentId} IN (
          SELECT ${DatabaseConstants.colId} FROM ${DatabaseConstants.tableStudents}
          WHERE ${DatabaseConstants.colStudentFirstName} LIKE ? OR
                ${DatabaseConstants.colStudentLastName} LIKE ? OR
                ${DatabaseConstants.colStudentAdmissionNo} LIKE ? OR
                ${DatabaseConstants.colStudentStudentId} LIKE ?
        )
      ''';
      final q = '%$trimmed%';
      args.addAll([q, q, q, q]);
    }

    return db.rawQuery('''
      SELECT
        f.${DatabaseConstants.colFeeStudentId} as student_id,
        SUM(
          f.${DatabaseConstants.colFeeAmount} - COALESCE((
            SELECT SUM(p.${DatabaseConstants.colPaymentAmount})
            FROM ${DatabaseConstants.tablePayments} p
            WHERE p.${DatabaseConstants.colPaymentFeeId} = f.${DatabaseConstants.colId}
          ), 0)
        ) as total_due,
        COUNT(*) as overdue_count,
        MIN(f.${DatabaseConstants.colFeeDueDate}) as oldest_due_date
      FROM ${DatabaseConstants.tableFees} f
      WHERE f.${DatabaseConstants.colFeePaymentStatus} IN ('Pending', 'Unpaid', 'Partial')
        AND (
          f.${DatabaseConstants.colFeeAmount} - COALESCE((
            SELECT SUM(p.${DatabaseConstants.colPaymentAmount})
            FROM ${DatabaseConstants.tablePayments} p
            WHERE p.${DatabaseConstants.colPaymentFeeId} = f.${DatabaseConstants.colId}
          ), 0)
        ) > 0
        $studentFilter
      GROUP BY f.${DatabaseConstants.colFeeStudentId}
      ORDER BY oldest_due_date ASC
    ''', args);
  }

  Future<List<Map<String, dynamic>>> getCriticallyOverdueStudents({
    required String cutoffDate,
  }) async {
    final db = await _dbHelper.database;
    if (db == null) return [];
    return db.rawQuery('''
      SELECT
        f.${DatabaseConstants.colFeeStudentId} as student_id,
        SUM(
          f.${DatabaseConstants.colFeeAmount} - COALESCE((
            SELECT SUM(p.${DatabaseConstants.colPaymentAmount})
            FROM ${DatabaseConstants.tablePayments} p
            WHERE p.${DatabaseConstants.colPaymentFeeId} = f.${DatabaseConstants.colId}
          ), 0)
        ) as total_due,
        COUNT(*) as overdue_count,
        MIN(f.${DatabaseConstants.colFeeDueDate}) as oldest_due_date
      FROM ${DatabaseConstants.tableFees} f
      WHERE f.${DatabaseConstants.colFeePaymentStatus} IN ('Pending', 'Unpaid', 'Partial')
        AND f.${DatabaseConstants.colFeeDueDate} < ?
        AND (
          f.${DatabaseConstants.colFeeAmount} - COALESCE((
            SELECT SUM(p.${DatabaseConstants.colPaymentAmount})
            FROM ${DatabaseConstants.tablePayments} p
            WHERE p.${DatabaseConstants.colPaymentFeeId} = f.${DatabaseConstants.colId}
          ), 0)
        ) > 0
      GROUP BY f.${DatabaseConstants.colFeeStudentId}
      ORDER BY oldest_due_date ASC
    ''', [cutoffDate]);
  }

  Future<List<FeeModel>> getPendingFees({int limit = kPageSize, int offset = 0}) async {
    final db = await _dbHelper.database;
    if (db == null) return [];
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
    if (db == null) return 0;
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
