import 'package:sqflite/sqflite.dart';

import '../database/database_constants.dart';
import '../database/database_helper.dart';
import '../models/fee_model.dart';
import '../models/student_model.dart';
import '../utils/pagination.dart';

class FeeBalanceStatus {
  final int feeId;
  final int studentId;
  final double charged;
  final double paid;
  final double balance;
  final String status;
  final String? dueDate;

  const FeeBalanceStatus({
    required this.feeId,
    required this.studentId,
    required this.charged,
    required this.paid,
    required this.balance,
    required this.status,
    required this.dueDate,
  });
}

/// The single source for fee balances and statuses.
class FeeService {
  final DatabaseHelper _dbHelper;

  FeeService({DatabaseHelper? dbHelper}) : _dbHelper = dbHelper ?? DatabaseHelper();

  static double _money(num value) => (value * 100).roundToDouble() / 100;

  static FeeBalanceStatus calculate({
    required int feeId,
    required int studentId,
    required num amount,
    num discount = 0,
    num paid = 0,
    String? dueDate,
    DateTime? today,
  }) {
    final charged = _money((amount - discount).clamp(0, double.infinity));
    final validPaid = _money(paid);
    final balance = _money(charged - validPaid);
    final currentDate = today ?? DateTime.now();
    final due = DateTime.tryParse(dueDate ?? '');
    final overdue = balance > 0 && due != null &&
        DateTime(due.year, due.month, due.day).isBefore(
          DateTime(currentDate.year, currentDate.month, currentDate.day),
        );
    final status = balance <= 0
        ? 'Paid'
        : overdue
            ? 'Overdue'
            : validPaid > 0
                ? 'Partial'
                : 'Pending';
    return FeeBalanceStatus(
      feeId: feeId,
      studentId: studentId,
      charged: charged,
      paid: validPaid,
      balance: balance,
      status: status,
      dueDate: dueDate,
    );
  }

  Future<Map<int, FeeBalanceStatus>> statusesForFees(
    Iterable<int> feeIds, {
    DatabaseExecutor? executor,
    DateTime? today,
  }) async {
    final ids = feeIds.toSet().toList();
    if (ids.isEmpty) return {};
    final db = executor ?? await _dbHelper.database;
    if (db == null) return {};
    final result = <int, FeeBalanceStatus>{};
    for (var start = 0; start < ids.length; start += 800) {
      final chunk = ids.skip(start).take(800).toList();
      final placeholders = List.filled(chunk.length, '?').join(',');
      final rows = await db.rawQuery('''
        SELECT f.id AS fee_id, f.student_id, f.amount,
               COALESCE(f.discount_amount, 0) AS discount_amount,
               f.due_date,
               COALESCE(SUM(CASE WHEN COALESCE(p.is_voided, 0) = 0
                                 THEN p.amount ELSE 0 END), 0) AS paid
        FROM fees f
        LEFT JOIN payments p ON p.fee_id = f.id
        WHERE f.id IN ($placeholders)
        GROUP BY f.id
      ''', chunk);
      for (final row in rows) {
        final status = calculate(
          feeId: row['fee_id'] as int,
          studentId: row['student_id'] as int,
          amount: (row['amount'] as num?) ?? 0,
          discount: (row['discount_amount'] as num?) ?? 0,
          paid: (row['paid'] as num?) ?? 0,
          dueDate: row['due_date'] as String?,
          today: today,
        );
        result[status.feeId] = status;
      }
    }
    return result;
  }

  Future<List<FeeModel>> applyStatuses(
    List<FeeModel> fees, {
    DatabaseExecutor? executor,
    DateTime? today,
  }) async {
    final statuses = await statusesForFees(
      fees.where((fee) => fee.id != null).map((fee) => fee.id!),
      executor: executor,
      today: today,
    );
    return fees
        .map((fee) => fee.id == null || statuses[fee.id] == null
            ? fee
            : fee.copyWith(paymentStatus: statuses[fee.id]!.status))
        .toList();
  }

  Future<List<FeeModel>> getFeesByStatus(
    String? status, {
    int limit = kPageSize,
    int offset = 0,
  }) async {
    final db = await _dbHelper.database;
    if (db == null) return [];
    final rows = await db.query(
      DatabaseConstants.tableFees,
      orderBy: '${DatabaseConstants.colId} DESC',
    );
    final fees = rows.map(FeeModel.fromMap).toList();
    final decorated = await applyStatuses(fees);
    final matched = decorated
        .where((fee) => status == null
            ? true
            : status == 'Unpaid'
                ? fee.paymentStatus != 'Paid'
                : fee.paymentStatus == status)
        .toList();
    return matched.skip(offset).take(limit).toList();
  }

  /// One grouped query for the supplied student ids; never one query per student.
  Future<Map<int, String>> studentStatuses(
    Iterable<int> studentIds, {
    DatabaseExecutor? executor,
    DateTime? today,
  }) async {
    final ids = studentIds.toSet().toList();
    if (ids.isEmpty) return {};
    final db = executor ?? await _dbHelper.database;
    if (db == null) return {};
    final result = <int, String>{};
    for (var start = 0; start < ids.length; start += 800) {
      final chunk = ids.skip(start).take(800).toList();
      final placeholders = List.filled(chunk.length, '?').join(',');
      final rows = await db.rawQuery('''
        SELECT s.id AS student_id, f.id AS fee_id, f.amount,
               COALESCE(f.discount_amount, 0) AS discount_amount,
               f.due_date,
               COALESCE(SUM(CASE WHEN COALESCE(p.is_voided, 0) = 0
                                 THEN p.amount ELSE 0 END), 0) AS paid
        FROM students s
        LEFT JOIN fees f ON f.student_id = s.id
        LEFT JOIN payments p ON p.fee_id = f.id
        WHERE s.id IN ($placeholders)
        GROUP BY s.id, f.id
        ORDER BY s.id
      ''', chunk);
      final grouped = <int, List<FeeBalanceStatus>>{};
      for (final row in rows) {
        final studentId = row['student_id'] as int;
        if (row['fee_id'] == null) {
          grouped.putIfAbsent(studentId, () => []);
          continue;
        }
        grouped.putIfAbsent(studentId, () => []).add(calculate(
          feeId: row['fee_id'] as int,
          studentId: studentId,
          amount: (row['amount'] as num?) ?? 0,
          discount: (row['discount_amount'] as num?) ?? 0,
          paid: (row['paid'] as num?) ?? 0,
          dueDate: row['due_date'] as String?,
          today: today,
        ));
      }
      for (final entry in grouped.entries) {
        result[entry.key] = aggregateStudentStatus(entry.value);
      }
    }
    return result;
  }

  Future<List<Map<String, Object?>>> studentDueAggregates({
    String? query,
    String? overdueBefore,
  }) async {
    final db = await _dbHelper.database;
    if (db == null) return [];
    final args = <Object?>[];
    final filters = <String>[];
    if (overdueBefore != null) {
      filters.add('f.due_date < ?');
      args.add(overdueBefore);
    }
    final trimmed = query?.trim();
    if (trimmed != null && trimmed.isNotEmpty) {
      filters.add('''(s.first_name LIKE ? OR s.last_name LIKE ? OR
        s.admission_no LIKE ? OR s.student_id LIKE ? OR
        s.father_name LIKE ? OR s.father_mobile LIKE ?)''');
      final q = '%$trimmed%';
      args.addAll([q, q, q, q, q, q]);
    }
    final rows = await db.rawQuery('''
      SELECT f.id AS fee_id, f.student_id, f.amount,
             COALESCE(f.discount_amount, 0) AS discount_amount,
             f.due_date
      FROM fees f JOIN students s ON s.id = f.student_id
      ${filters.isEmpty ? '' : 'WHERE ${filters.join(' AND ')}'}
      ORDER BY f.due_date ASC
    ''', args);
    final statuses = await statusesForFees(
      rows.map((row) => row['fee_id'] as int),
    );
    final grouped = <int, List<FeeBalanceStatus>>{};
    for (final row in rows) {
      final fee = statuses[row['fee_id'] as int];
      if (fee == null || fee.balance <= 0) continue;
      grouped.putIfAbsent(fee.studentId, () => []).add(fee);
    }
    return grouped.entries.map((entry) {
      final fees = entry.value;
      final dueDates = fees.map((fee) => fee.dueDate).whereType<String>().toList()..sort();
      return <String, Object?>{
        'student_id': entry.key,
        'total_due': _money(fees.fold<double>(0, (sum, fee) => sum + fee.balance)),
        'overdue_count': fees.where((fee) => fee.status == 'Overdue').length,
        'oldest_due_date': dueDates.isEmpty ? null : dueDates.first,
      };
    }).toList();
  }

  static String aggregateStudentStatus(List<FeeBalanceStatus> fees) {
    if (fees.isEmpty) return 'Pending';
    if (fees.any((fee) => fee.status == 'Overdue')) return 'Overdue';
    final balance = _money(fees.fold<double>(0, (sum, fee) => sum + fee.balance));
    if (balance <= 0) return 'Paid';
    if (fees.any((fee) => fee.paid > 0)) return 'Partial';
    return 'Pending';
  }

  /// Refreshes both legacy status columns within the caller's transaction.
  Future<void> syncStudentStatuses(DatabaseExecutor txn, int studentId) async {
    final rows = await txn.rawQuery('''
      SELECT f.id AS fee_id, f.student_id, f.amount,
             COALESCE(f.discount_amount, 0) AS discount_amount,
             f.due_date,
             COALESCE(SUM(CASE WHEN COALESCE(p.is_voided, 0) = 0
                               THEN p.amount ELSE 0 END), 0) AS paid
      FROM fees f LEFT JOIN payments p ON p.fee_id = f.id
      WHERE f.student_id = ? GROUP BY f.id
    ''', [studentId]);
    final statuses = rows.map((row) => calculate(
      feeId: row['fee_id'] as int,
      studentId: row['student_id'] as int,
      amount: (row['amount'] as num?) ?? 0,
      discount: (row['discount_amount'] as num?) ?? 0,
      paid: (row['paid'] as num?) ?? 0,
      dueDate: row['due_date'] as String?,
    )).toList();
    for (final status in statuses) {
      await txn.update(
        DatabaseConstants.tableFees,
        {DatabaseConstants.colFeePaymentStatus: status.status},
        where: '${DatabaseConstants.colId} = ?',
        whereArgs: [status.feeId],
      );
    }
    await txn.update(
      DatabaseConstants.tableStudents,
      {DatabaseConstants.colStudentFeeStatus: aggregateStudentStatus(statuses)},
      where: '${DatabaseConstants.colId} = ?',
      whereArgs: [studentId],
    );
  }

  Future<void> voidPayment({
    required int paymentId,
    required String reason,
  }) async {
    if (reason.trim().isEmpty) throw ArgumentError('A void reason is required');
    final db = await _dbHelper.database;
    if (db == null) throw StateError('Database unavailable');
    await db.transaction((txn) async {
      final rows = await txn.query(
        DatabaseConstants.tablePayments,
        where: 'id = ? AND COALESCE(is_voided, 0) = 0',
        whereArgs: [paymentId],
        limit: 1,
      );
      if (rows.isEmpty) throw StateError('Payment is missing or already voided');
      final payment = rows.single;
      final feeId = payment['fee_id'] as int?;
      await txn.update(
        DatabaseConstants.tablePayments,
        {
          'is_voided': 1,
          'voided_at': DateTime.now().toIso8601String(),
          'void_reason': reason.trim(),
        },
        where: 'id = ?',
        whereArgs: [paymentId],
      );
      await txn.update(
        DatabaseConstants.tableCashbookEntries,
        {
          'void_reason': reason.trim(),
          'voided_at': DateTime.now().toIso8601String(),
        },
        where: "source_module = 'fee_payment' AND source_id = ? AND void_reason IS NULL",
        whereArgs: [paymentId.toString()],
      );
      final studentId = payment['student_id'] as int;
      await syncStudentStatuses(txn, studentId);
      if (feeId != null) {
        // The method above updates all fee statuses for the same student.
      }
    });
  }

  Future<Map<int, String>> statusesForStudents(List<StudentModel> students) =>
      studentStatuses(students.where((s) => s.id != null).map((s) => s.id!));
}
