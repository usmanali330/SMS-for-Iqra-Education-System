import 'package:sqflite/sqflite.dart';

import '../database/database_constants.dart';
import '../database/database_helper.dart';
import '../models/fee_model.dart';
import '../models/payment_model.dart';
import '../models/salary_payout_model.dart';
import '../models/student_due_summary.dart';
import '../models/student_model.dart';
import '../models/teacher_model.dart';
import '../repositories/fee_register_repository.dart';
import '../repositories/fee_repository.dart';
import 'fee_register_math.dart';
import '../repositories/payment_repository.dart';
import '../repositories/salary_payout_repository.dart';
import '../repositories/student_repository.dart';
import '../repositories/teacher_repository.dart';
import 'cashbook_posting_service.dart';
import 'fee_service.dart';

class PaymentRecordResult {
  final bool success;
  final String? message;
  final List<int> paymentIds;
  final List<int> updatedFeeIds;

  PaymentRecordResult({
    required this.success,
    this.message,
    this.paymentIds = const [],
    this.updatedFeeIds = const [],
  });
}

class SalaryDashboardStats {
  final double totalPaid;
  final double pendingTotal;
  final int staffCount;
  final double averageSalary;

  SalaryDashboardStats({
    required this.totalPaid,
    required this.pendingTotal,
    required this.staffCount,
    required this.averageSalary,
  });
}

/// Central service for cross-module accounting transactions.
class AccountingService {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  final FeeRepository _feeRepository = FeeRepository();
  final PaymentRepository _paymentRepository = PaymentRepository();
  final StudentRepository _studentRepository = StudentRepository();
  final TeacherRepository _teacherRepository = TeacherRepository();
  final SalaryPayoutRepository _salaryPayoutRepository =
      SalaryPayoutRepository();
  final CashbookPostingService _cashbookPostingService = CashbookPostingService();
  final FeeService _feeService = FeeService();
  final FeeRegisterRepository _register = FeeRegisterRepository();

  static const _criticalOverdueDays = 30;

  Future<PaymentRecordResult> recordFeePayment({
    required FeeModel fee,
    required double amount,
    String? paymentMethod,
    String? reference,
    String? remarks,
    String? receivedBy,
    String? paymentDate,
  }) async {
    if (fee.id == null) {
      return PaymentRecordResult(success: false, message: 'Invalid fee record');
    }
    if (amount <= 0) {
      return PaymentRecordResult(
        success: false,
        message: 'Amount must be greater than zero',
      );
    }

    final date =
        paymentDate ?? DateTime.now().toIso8601String().split('T').first;
    final paymentIds = <int>[];
    final updatedFeeIds = <int>[];

    try {
      final db = await _dbHelper.database;
      if (db == null) {
        return PaymentRecordResult(
          success: false,
          message: 'Database not available on Web',
        );
      }

      await db.transaction((txn) async {
        final computed = (await _feeService.statusesForFees(
          [fee.id!],
          executor: txn,
        ))[fee.id!];
        if (computed == null) throw StateError('Fee record was not found');
        final balance = computed.balance;
        if (balance <= 0) {
          throw Exception('This fee is already fully paid');
        }
        final outstandingFees = await _getPendingFeesForStudent(
          txn,
          fee.studentId,
        );
        final outstandingStatuses = await _feeService.statusesForFees(
          outstandingFees.where((item) => item.id != null).map((item) => item.id!),
          executor: txn,
        );
        final totalOutstanding = outstandingStatuses.values.fold<double>(
          0,
          (sum, item) => sum + item.balance,
        );
        final roundedTotalOutstanding = (totalOutstanding * 100).round() / 100;
        final roundedPayment = (amount * 100).round() / 100;
        if (roundedPayment > roundedTotalOutstanding) {
          throw ArgumentError(
            'Payment exceeds the student’s current outstanding balance. '
            'Record it after assigning the future fee, or enter the exact amount received.',
          );
        }

        final applied = amount > balance ? balance : amount;
        final paymentId = await _paymentRepository.insertPayment(
          PaymentModel(
            feeId: fee.id,
            studentId: fee.studentId,
            amount: applied,
            paymentMethod: paymentMethod,
            reference: reference,
            remarks: remarks,
            receivedBy: receivedBy,
            paymentDate: date,
            createdAt: DateTime.now().toIso8601String(),
          ),
          executor: txn,
        );
        paymentIds.add(paymentId);

        final cashAccounts = await txn.query('cashbook_accounts', columns: ['id'], where: 'type = ?', whereArgs: ['Cash'], orderBy: 'id', limit: 1);
        final feeHeads = await txn.query('account_heads', columns: ['id'], where: 'type = ? AND name = ?', whereArgs: ['Income', 'School Fees'], limit: 1);
        if (cashAccounts.isNotEmpty && feeHeads.isNotEmpty) {
          await _cashbookPostingService.postWithExecutor(
            executor: txn,
            date: date,
            type: 'Income',
            headId: feeHeads.first['id'] as int,
            accountId: cashAccounts.first['id'] as int,
            amount: (applied * 100).round(),
            method: paymentMethod ?? 'Cash',
            reference: reference,
            description: remarks ?? 'Student fee payment',
            sourceModule: 'fee_payment',
            sourceId: paymentId.toString(),
          );
        }

        updatedFeeIds.add(fee.id!);
        await _feeService.syncStudentStatuses(txn, fee.studentId);

        // Allocate overflow to next pending fees
        var remaining = amount - applied;
        if (remaining > 0) {
          final pending = await _getPendingFeesForStudent(txn, fee.studentId);
          for (final nextFee in pending) {
            if (nextFee.id == fee.id || remaining <= 0) continue;
            final nextStatus = (await _feeService.statusesForFees(
              [nextFee.id!],
              executor: txn,
            ))[nextFee.id!];
            final nextBalance = nextStatus?.balance ?? 0;
            if (nextBalance <= 0) continue;

            final nextApplied = remaining > nextBalance
                ? nextBalance
                : remaining;
            final nextPaymentId = await _paymentRepository.insertPayment(
              PaymentModel(
                feeId: nextFee.id,
                studentId: nextFee.studentId,
                amount: nextApplied,
                paymentMethod: paymentMethod,
                reference: reference,
                remarks: remarks,
                receivedBy: receivedBy,
                paymentDate: date,
                createdAt: DateTime.now().toIso8601String(),
              ),
              executor: txn,
            );
            paymentIds.add(nextPaymentId);
            if (cashAccounts.isNotEmpty && feeHeads.isNotEmpty) {
              await _cashbookPostingService.postWithExecutor(
                executor: txn,
                date: date,
                type: 'Income',
                headId: feeHeads.first['id'] as int,
                accountId: cashAccounts.first['id'] as int,
                amount: (nextApplied * 100).round(),
                method: paymentMethod ?? 'Cash',
                reference: reference,
                description: remarks ?? 'Student fee payment',
                sourceModule: 'fee_payment',
                sourceId: nextPaymentId.toString(),
              );
            }
            await _feeService.syncStudentStatuses(txn, nextFee.studentId);
            updatedFeeIds.add(nextFee.id!);
            remaining -= nextApplied;
          }
        }
      });

      return PaymentRecordResult(
        success: true,
        message: 'Payment recorded successfully',
        paymentIds: paymentIds,
        updatedFeeIds: updatedFeeIds,
      );
    } catch (e) {
      return PaymentRecordResult(success: false, message: e.toString());
    }
  }

  Future<PaymentRecordResult> recordPaymentByStudentIdentifier({
    required String identifier,
    required double amount,
    String? paymentMethod,
    String? reference,
    String? remarks,
    String? receivedBy,
    String? paymentDate,
  }) async {
    final student = await _studentRepository.findByIdentifier(identifier);
    if (student == null || student.id == null) {
      return PaymentRecordResult(success: false, message: 'Student not found');
    }

    final pending = await _feeRepository.getPendingFeesByStudent(student.id!);
    if (pending.isEmpty) {
      return PaymentRecordResult(
        success: false,
        message: 'No pending fees for this student',
      );
    }

    return recordFeePayment(
      fee: pending.first,
      amount: amount,
      paymentMethod: paymentMethod,
      reference: reference,
      remarks: remarks,
      receivedBy: receivedBy,
      paymentDate: paymentDate,
    );
  }

  Future<StudentFinancialSummary?> getStudentFinancialSummary(
    int studentId,
  ) async {
    final student = await _studentRepository.getStudentById(studentId);
    if (student == null) return null;

    final account = (await _register.accounts([studentId]))[studentId]!;
    final current = monthKey(DateTime.now());
    final lines = <PendingFeeLine>[];
    var monthFee = 0.0;
    var monthFeeGross = 0.0;
    var previousDues = 0.0;
    var previousDuesGross = 0.0;
    for (final item in account.unpaid()) {
      final month = item.month;
      lines.add(
        PendingFeeLine(
          feeId: lines.length + 1,
          feeType: month == null
              ? 'Opening Balance'
              : 'Fee ${monthLabel(month)}',
          amount: item.charged.toDouble(),
          paidAmount: (item.charged - item.due).toDouble(),
          balance: item.due.toDouble(),
          dueDate: month == null ? null : '$month-10',
        ),
      );
      if (month == current) {
        monthFee += item.due;
        monthFeeGross += item.charged;
      } else {
        previousDues += item.due;
        previousDuesGross += item.charged;
      }
    }

    return StudentFinancialSummary(
      studentId: studentId,
      studentName: _studentFullName(student),
      fatherName: student.fatherName,
      totalDue: monthFee + previousDues,
      monthFee: monthFee,
      previousDues: previousDues,
      monthFeeGross: monthFeeGross,
      previousDuesGross: previousDuesGross,
      totalPaid: account.totalPaid.toDouble(),
      pendingFees: lines,
    );
  }

  Future<List<StudentDueSummary>> getStudentDues({String? query}) =>
      _dueSummaries(query: query);

  Future<List<StudentDueSummary>> getCriticallyOverdueStudents({
    int? overdueDays,
  }) {
    final days = overdueDays ?? _criticalOverdueDays;
    final cutoff = DateTime.now().subtract(Duration(days: days));
    return _dueSummaries(
      overdueBefore: cutoff.toIso8601String().split('T').first,
    );
  }

  /// Students with a balance. A month's fee falls due on its 10th.
  Future<List<StudentDueSummary>> _dueSummaries({
    String? query,
    String? overdueBefore,
  }) async {
    final students = (await _register.students())
        .where((s) => s.balance > 0 && s.matches(query ?? ''))
        .toList();
    final accounts = await _register.accounts(students.map((s) => s.id));
    final today = DateTime.now().toIso8601String().split('T').first;
    final summaries = <StudentDueSummary>[];
    for (final student in students) {
      final dates = [
        for (final item in accounts[student.id]!.unpaid())
          item.month == null ? '' : '${item.month}-10',
      ];
      if (overdueBefore != null &&
          !dates.any((d) => d.compareTo(overdueBefore) < 0)) {
        continue;
      }
      final dated = dates.where((d) => d.isNotEmpty).toList()..sort();
      summaries.add(
        StudentDueSummary(
          studentId: student.id,
          studentName: student.name,
          fatherName: student.fatherName,
          totalDue: student.balance.toDouble(),
          overdueFeeCount: dates.where((d) => d.compareTo(today) < 0).length,
          oldestDueDate: dated.isEmpty ? null : dated.first,
        ),
      );
    }
    return summaries;
  }

  Future<int> saveWarningLetter({
    required int studentId,
    required String subject,
    required String content,
    required double overdueAmount,
    DateTime? generatedDate,
  }) async {
    final db = await _dbHelper.database;
    if (db == null) return 0;
    return db.insert(DatabaseConstants.tableWarningLetters, {
      DatabaseConstants.colWarningStudentId: studentId,
      DatabaseConstants.colWarningSubject: subject,
      DatabaseConstants.colWarningContent: content,
      DatabaseConstants.colWarningOverdueAmount: overdueAmount,
      DatabaseConstants.colWarningGeneratedDate:
          (generatedDate ?? DateTime.now()).toIso8601String().split('T').first,
    });
  }

  Future<SalaryDashboardStats> getSalaryDashboardStats() async {
    final teachers = await _teacherRepository.getTeachersPage(
      status: 1,
      limit: 1000,
    );
    final salaries = teachers.where((t) => (t.salary ?? 0) > 0).toList();
    final totalPaid = await _salaryPayoutRepository.getTotalPaidAmount();
    final pending = await _salaryPayoutRepository.getPendingSalaryTotal();
    final avg = salaries.isEmpty
        ? 0.0
        : salaries.map((t) => t.salary ?? 0).reduce((a, b) => a + b) /
              salaries.length;

    return SalaryDashboardStats(
      totalPaid: totalPaid,
      pendingTotal: pending,
      staffCount: salaries.length,
      averageSalary: avg,
    );
  }

  Future<List<SalaryPayoutModel>> getRecentSalaryPayouts({int limit = 10}) =>
      _salaryPayoutRepository.getRecentPayouts(limit: limit);

  Future<PaymentRecordResult> recordSalaryPayout({
    required TeacherModel teacher,
    required double amount,
    required String month,
    String? paymentMethod,
    String? reference,
    String? remarks,
    String? paymentDate,
  }) async {
    if (teacher.id == null) {
      return PaymentRecordResult(
        success: false,
        message: 'Invalid teacher record',
      );
    }
    if (amount <= 0) {
      return PaymentRecordResult(
        success: false,
        message: 'Amount must be greater than zero.',
      );
    }

    try {
      final db = await _dbHelper.database;
      if (db == null) {
        return PaymentRecordResult(
          success: false,
          message: 'Database is not available.',
        );
      }
      final inserted = await db.transaction((txn) async {
        final existing = await txn.query(
          DatabaseConstants.tableSalaryPayouts,
          columns: [DatabaseConstants.colId],
          where: '${DatabaseConstants.colSalaryPayoutTeacherId} = ? AND ${DatabaseConstants.colSalaryPayoutMonth} = ?',
          whereArgs: [teacher.id, month],
          limit: 1,
        );
        if (existing.isNotEmpty) return false;
        final rowId = await _salaryPayoutRepository.insertPayout(
          SalaryPayoutModel(
            teacherId: teacher.id!,
            amount: amount,
            month: month,
            paymentDate:
                paymentDate ?? DateTime.now().toIso8601String().split('T').first,
            status: 'Paid',
            paymentMethod: paymentMethod,
            reference: reference,
            remarks: remarks,
            createdAt: DateTime.now().toIso8601String(),
          ),
          executor: txn,
        );
        return rowId > 0;
      });
      if (!inserted) {
        return PaymentRecordResult(
          success: false,
          message: 'Salary already recorded for $month',
        );
      }
      return PaymentRecordResult(
        success: true,
        message: 'Salary payout recorded',
      );
    } catch (_) {
      return PaymentRecordResult(
        success: false,
        message: 'Could not record salary payout. Please try again.',
      );
    }
  }

  Future<void> syncStudentFeeStatusForId(int studentId) async {
    final db = await _dbHelper.database;
    if (db == null) return;
    await db.transaction((txn) => _feeService.syncStudentStatuses(txn, studentId));
  }

  Future<List<FeeModel>> _getPendingFeesForStudent(
    Transaction txn,
    int studentId,
  ) async {
    final maps = await txn.query(
      DatabaseConstants.tableFees,
      where: '${DatabaseConstants.colFeeStudentId} = ?',
      whereArgs: [studentId],
      orderBy: '${DatabaseConstants.colFeeDueDate} ASC',
    );
    final fees = await _feeService.applyStatuses(
      maps.map(FeeModel.fromMap).toList(),
      executor: txn,
    );
    return fees.where((fee) => fee.paymentStatus != 'Paid').toList();
  }

  String _studentFullName(StudentModel student) {
    final last = student.lastName?.trim();
    return last == null || last.isEmpty
        ? student.firstName
        : '${student.firstName} $last';
  }
}
