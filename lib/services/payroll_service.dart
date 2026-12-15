import '../database/database_constants.dart';
import '../database/database_helper.dart';
import '../models/payroll_model.dart';
import '../repositories/payroll_repository.dart';
import '../repositories/cashbook_repository.dart';
import 'cashbook_posting_service.dart';

class PayrollService {
  final _helper = DatabaseHelper();
  final _repo = PayrollRepository();
  final _cashbook = CashbookRepository();
  final _posting = CashbookPostingService();
  int toMinor(num amount) => (amount * 100).round();
  Future<void> saveSetup({
    required int staffId,
    required int basicPay,
    required int allowances,
    required int deductions,
  }) async {
    if (basicPay < 0 || allowances < 0 || deductions < 0)
      throw ArgumentError('Amounts cannot be negative');
    await _repo.saveSetup(
      staffId: staffId,
      basicPay: basicPay,
      allowances: allowances,
      deductions: deductions,
    );
  }

  Future<int> generate(String month) async {
    if (!RegExp(r'^\d{4}-(0[1-9]|1[0-2])$').hasMatch(month))
      throw ArgumentError('Month must use YYYY-MM');
    final db = await _helper.database;
    if (db == null) throw StateError('Database unavailable');
    return db.transaction((txn) async {
      final staff = await txn.query(
        DatabaseConstants.tableTeachers,
        where: 'status=1',
        orderBy: 'name COLLATE NOCASE',
      );
      var created = 0;
      for (final s in staff) {
        final staffId = s['id'] as int;
        final exists = await txn.query(
          DatabaseConstants.tablePayroll,
          columns: ['id'],
          where: 'staff_id=? AND month=?',
          whereArgs: [staffId, month],
          limit: 1,
        );
        if (exists.isNotEmpty) continue;
        final setup = await txn.query(
          DatabaseConstants.tablePayrollSetup,
          where: 'staff_id=?',
          whereArgs: [staffId],
          limit: 1,
        );
        final row = setup.isEmpty
            ? {
                'basic_pay': toMinor((s['salary'] as num?) ?? 0),
                'allowances': 0,
                'deductions': 0,
              }
            : setup.first;
        final basic = row['basic_pay'] as int,
            allow = row['allowances'] as int,
            ded = row['deductions'] as int;
        await txn.insert(DatabaseConstants.tablePayroll, {
          'staff_id': staffId,
          'month': month,
          'basic_pay': basic,
          'allowances': allow,
          'deductions': ded,
          'gross_pay': basic + allow,
          'net_pay': basic + allow - ded,
          'paid_amount': 0,
          'status': 'Draft',
          'created_at': DateTime.now().toIso8601String(),
        });
        created++;
      }
      return created;
    });
  }

  Future<List<PayrollRecord>> list({String? month}) => _repo.list(month: month);
  Future<List<PayrollAdjustment>> adjustments(int id) => _repo.adjustments(id);
  Future<void> updateDraft({
    required int payrollId,
    required int basicPay,
    required int allowances,
    required int deductions,
    required String notes,
    required List<PayrollAdjustment> adjustments,
  }) async {
    if (basicPay < 0 || allowances < 0 || deductions < 0)
      throw ArgumentError('Amounts cannot be negative');
    final db = await _helper.database;
    if (db == null) throw StateError('Database unavailable');
    await db.transaction((txn) async {
      final row = await txn.query(
        DatabaseConstants.tablePayroll,
        where: 'id=?',
        whereArgs: [payrollId],
        limit: 1,
      );
      if (row.isEmpty || row.first['status'] != 'Draft')
        throw StateError('Only draft payroll can be edited');
      var bonuses = 0, adjustmentDeductions = 0;
      for (final a in adjustments) {
        if (a.amount < 0) throw ArgumentError('Adjustment cannot be negative');
        if (a.type == 'Bonus')
          bonuses += a.amount;
        else
          adjustmentDeductions += a.amount;
      }
      final gross = basicPay + allowances + bonuses;
      final totalDeductions = deductions + adjustmentDeductions;
      final net = gross - totalDeductions;
      if (net < 0)
        throw ArgumentError('Adjustments cannot make net pay negative');
      await txn.update(
        DatabaseConstants.tablePayroll,
        {
          'basic_pay': basicPay,
          'allowances': allowances,
          'deductions': totalDeductions,
          'gross_pay': gross,
          'net_pay': net,
          'notes': notes.trim(),
        },
        where: 'id=?',
        whereArgs: [payrollId],
      );
      await txn.delete(
        DatabaseConstants.tablePayrollAdjustments,
        where: 'payroll_id=?',
        whereArgs: [payrollId],
      );
      for (final a in adjustments) {
        await txn.insert(DatabaseConstants.tablePayrollAdjustments, {
          'payroll_id': payrollId,
          'type': a.type,
          'description': a.description,
          'amount': a.amount,
        });
      }
    });
  }

  Future<void> approve(int payrollId) async {
    final db = await _helper.database;
    if (db == null) throw StateError('Database unavailable');
    final count = await db.update(
      DatabaseConstants.tablePayroll,
      {'status': 'Approved', 'approved_at': DateTime.now().toIso8601String()},
      where: 'id=? AND status=?',
      whereArgs: [payrollId, 'Draft'],
    );
    if (count != 1) throw StateError('Only draft payroll can be approved');
  }

  Future<void> pay({
    required int payrollId,
    required int amount,
    required String date,
    required String method,
    String? reference,
  }) async {
    if (amount <= 0) throw ArgumentError('Payment amount must be positive');
    final db = await _helper.database;
    if (db == null) throw StateError('Database unavailable');
    await db.transaction((txn) async {
      final rows = await txn.rawQuery(
        'SELECT p.*, t.name AS staff_name FROM ${DatabaseConstants.tablePayroll} p JOIN ${DatabaseConstants.tableTeachers} t ON t.id=p.staff_id WHERE p.id=?',
        [payrollId],
      );
      if (rows.isEmpty) throw StateError('Payroll record missing');
      final p = Map<String, Object?>.from(rows.first);
      if (!['Approved', 'Partially Paid'].contains(p['status']))
        throw StateError('Approve payroll before payment');
      final due = (p['net_pay'] as int) - (p['paid_amount'] as int);
      if (amount > due)
        throw ArgumentError('Payment exceeds the remaining balance');
      final heads = await _cashbook.heads(type: 'Expense', executor: txn);
      var head = heads.where((h) => h.name == 'Salaries').firstOrNull;
      if (head == null) {
        final id = await txn.insert(DatabaseConstants.tableAccountHeads, {
          'name': 'Salaries',
          'type': 'Expense',
        });
        head = (await _cashbook.heads(
          type: 'Expense',
          executor: txn,
        )).firstWhere((h) => h.id == id);
      }
      final accounts = await _cashbook.accounts(executor: txn);
      if (accounts.isEmpty)
        throw StateError('Add a Cash or Bank account first');
      final preferred = method.toLowerCase().contains('cash') ? 'Cash' : 'Bank';
      final account =
          accounts.where((a) => a.type == preferred).firstOrNull ??
          accounts.first;
      final dateValid = DateTime.tryParse(date);
      if (dateValid == null) throw ArgumentError('Invalid payment date');
      final paymentId = await txn
          .insert(DatabaseConstants.tablePayrollPayments, {
            'payroll_id': payrollId,
            'payment_date': date,
            'amount': amount,
            'method': method,
            'reference': reference,
            'created_at': DateTime.now().toIso8601String(),
          });
      final cashbookId = await _posting.postWithExecutor(
        executor: txn,
        date: date,
        type: 'Expense',
        headId: head.id,
        accountId: account.id,
        amount: amount,
        method: method,
        reference: reference,
        description: 'Salary: ${p['staff_name']} · ${p['month']}',
        sourceModule: 'payroll_payment',
        sourceId: paymentId.toString(),
      );
      await txn.update(
        DatabaseConstants.tablePayrollPayments,
        {'cashbook_entry_id': cashbookId},
        where: 'id=?',
        whereArgs: [paymentId],
      );
      final paid = (p['paid_amount'] as int) + amount;
      await txn.update(
        DatabaseConstants.tablePayroll,
        {
          'paid_amount': paid,
          'status': paid == (p['net_pay'] as int) ? 'Paid' : 'Partially Paid',
        },
        where: 'id=?',
        whereArgs: [payrollId],
      );
    });
  }
}
