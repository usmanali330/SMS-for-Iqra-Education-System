import 'package:sqflite/sqflite.dart';

import '../database/database_constants.dart';
import '../database/database_helper.dart';
import '../database/fee_register_schema.dart';
import '../services/cashbook_posting_service.dart';
import '../services/fee_register_math.dart';

const _settings = FeeRegisterSchema.settingsTable;
const _students = FeeRegisterSchema.studentsTable;
const _bills = FeeRegisterSchema.billsTable;
const _payments = FeeRegisterSchema.paymentsTable;

class FeeRegisterSettings {
  final String schoolName;
  final String address;
  final String mobile;
  final String dueNote;
  final int sessionStartMonth;
  final int firstSessionYear;

  const FeeRegisterSettings({
    required this.schoolName,
    required this.address,
    required this.mobile,
    required this.dueNote,
    required this.sessionStartMonth,
    required this.firstSessionYear,
  });
}

/// One row of the Students sheet.
class FeeStudent {
  final int id;
  final String admissionNo;
  final String name;
  final String fatherName;
  final int? classId;
  final String className;
  final String section;
  final String phone;
  final String admissionDate;
  final bool active;
  final int monthlyFee;
  final int transportFee;
  final int discount;
  final int openingBalance;
  final String remarks;
  final int totalBilled;
  final int totalPaid;

  const FeeStudent({
    required this.id,
    required this.admissionNo,
    required this.name,
    required this.fatherName,
    required this.classId,
    required this.className,
    required this.section,
    required this.phone,
    required this.admissionDate,
    required this.active,
    required this.monthlyFee,
    required this.transportFee,
    required this.discount,
    required this.openingBalance,
    required this.remarks,
    required this.totalBilled,
    required this.totalPaid,
  });

  int get balance => openingBalance + totalBilled - totalPaid;

  String get classLabel =>
      section.isEmpty ? className : '$className - $section';

  bool matches(String query) {
    final term = query.trim().toLowerCase();
    return term.isEmpty ||
        admissionNo.toLowerCase().contains(term) ||
        name.toLowerCase().contains(term) ||
        fatherName.toLowerCase().contains(term);
  }
}

/// One row of the Bills sheet.
class FeeBill {
  final int id;
  final int studentId;
  final String admissionNo;
  final String studentName;
  final String month;
  final String billDate;
  final String className;
  final FeeHeads heads;
  final String remarks;

  const FeeBill({
    required this.id,
    required this.studentId,
    required this.admissionNo,
    required this.studentName,
    required this.month,
    required this.billDate,
    required this.className,
    required this.heads,
    required this.remarks,
  });
}

/// One row of the Payments sheet.
class FeePayment {
  final int id;
  final int studentId;
  final String admissionNo;
  final String studentName;
  final String paymentDate;
  final String receiptNo;
  final String forMonth;
  final int amount;
  final String remarks;
  final bool voided;
  final String voidReason;

  const FeePayment({
    required this.id,
    required this.studentId,
    required this.admissionNo,
    required this.studentName,
    required this.paymentDate,
    required this.receiptNo,
    required this.forMonth,
    required this.amount,
    required this.remarks,
    required this.voided,
    required this.voidReason,
  });
}

/// One line of the Monthly Bills generator.
class MonthlyBillDraft {
  final FeeStudent student;
  final bool alreadyAdded;

  const MonthlyBillDraft({required this.student, required this.alreadyAdded});
}

class FeeRegisterRepository {
  final Future<Database> Function() _open;
  final CashbookPostingService _cashbook;

  FeeRegisterRepository({
    Future<Database> Function()? database,
    CashbookPostingService? cashbook,
  }) : _open = database ?? _appDatabase,
       _cashbook = cashbook ?? CashbookPostingService();

  static Future<Database> _appDatabase() async {
    final db = await DatabaseHelper().database;
    if (db == null) throw StateError('Database unavailable');
    return db;
  }

  // Settings

  Future<FeeRegisterSettings> settings() async {
    final db = await _open();
    final rows = await db.query(_settings, where: 'id = 1');
    final row = rows.isEmpty ? const <String, Object?>{} : rows.single;
    final app = await db.query(DatabaseConstants.tableSettings, limit: 1);
    final school = app.isEmpty ? const <String, Object?>{} : app.first;
    String pick(String column, String appColumn) {
      final own = (row[column] as String?)?.trim() ?? '';
      if (own.isNotEmpty) return own;
      return (school[appColumn] as String?)?.trim() ?? '';
    }

    final startMonth = (row['session_start_month'] as int?) ?? 4;
    var firstYear = row['first_session_year'] as int?;
    if (firstYear == null) {
      final first = await db.rawQuery('SELECT MIN(month) AS m FROM $_bills');
      firstYear = sessionYearOf(
        first.first['m'] as String? ?? monthKey(DateTime.now()),
        startMonth,
      );
    }
    return FeeRegisterSettings(
      schoolName: pick('school_name', 'school_name'),
      address: pick('address', 'school_address'),
      mobile: pick('mobile', 'school_phone'),
      dueNote: (row['due_note'] as String?) ?? '',
      sessionStartMonth: startMonth,
      firstSessionYear: firstYear,
    );
  }

  Future<void> saveSettings(FeeRegisterSettings value) async {
    if (value.sessionStartMonth < 1 || value.sessionStartMonth > 12) {
      throw ArgumentError('Session start month must be 1 to 12');
    }
    final db = await _open();
    await db.update(_settings, {
      'school_name': value.schoolName.trim(),
      'address': value.address.trim(),
      'mobile': value.mobile.trim(),
      'due_note': value.dueNote.trim(),
      'session_start_month': value.sessionStartMonth,
      'first_session_year': value.firstSessionYear,
    }, where: 'id = 1');
  }

  // Students

  Future<List<FeeStudent>> students({int? studentId}) async {
    final db = await _open();
    final rows = await db.rawQuery('''
      SELECT s.id, s.admission_no, s.first_name, s.last_name, s.father_name,
             s.class_id, c.class_name, c.section, s.admission_date, s.status,
             COALESCE(NULLIF(s.father_mobile, ''), NULLIF(s.mobile_no, ''),
                      NULLIF(s.student_phone, '')) AS phone,
             p.monthly_fee, p.transport_fee, p.discount, p.opening_balance,
             p.remarks,
             COALESCE((SELECT SUM(${FeeRegisterSchema.billTotalSql})
               FROM $_bills WHERE student_id = s.id), 0) AS billed,
             COALESCE((SELECT SUM(amount) FROM $_payments
               WHERE student_id = s.id AND voided_at IS NULL), 0) AS paid
      FROM students s
      LEFT JOIN classes c ON c.id = s.class_id
      LEFT JOIN $_students p ON p.student_id = s.id
      ${studentId == null ? '' : 'WHERE s.id = ?'}
      ORDER BY c.class_name, c.section, s.admission_no
    ''', studentId == null ? null : [studentId]);
    int number(Object? value) => (value as num?)?.toInt() ?? 0;
    String text(Object? value) => value?.toString().trim() ?? '';
    return [
      for (final row in rows)
        FeeStudent(
          id: row['id'] as int,
          admissionNo: text(row['admission_no']),
          name: '${text(row['first_name'])} ${text(row['last_name'])}'.trim(),
          fatherName: text(row['father_name']),
          classId: row['class_id'] as int?,
          className: text(row['class_name']),
          section: text(row['section']),
          phone: text(row['phone']),
          admissionDate: text(row['admission_date']),
          active: number(row['status'] ?? 1) != 0,
          monthlyFee: number(row['monthly_fee']),
          transportFee: number(row['transport_fee']),
          discount: number(row['discount']),
          openingBalance: number(row['opening_balance']),
          remarks: text(row['remarks']),
          totalBilled: number(row['billed']),
          totalPaid: number(row['paid']),
        ),
    ];
  }

  Future<void> saveStudentFee({
    required int studentId,
    required int monthlyFee,
    required int transportFee,
    required int discount,
    required int openingBalance,
    String? remarks,
  }) async {
    final db = await _open();
    final values = {
      'monthly_fee': monthlyFee,
      'transport_fee': transportFee,
      'discount': discount,
      'opening_balance': openingBalance,
      'remarks': remarks?.trim(),
    };
    await db.transaction((txn) async {
      final updated = await txn.update(
        _students,
        values,
        where: 'student_id = ?',
        whereArgs: [studentId],
      );
      if (updated == 0) {
        await txn.insert(_students, {'student_id': studentId, ...values});
      }
    });
  }

  /// Sets Monthly Fee for every active student of a class, leaving their other
  /// fee details as they are. With [onlyMissing], students who already have a
  /// monthly fee keep it. Returns the number of students changed.
  Future<int> setClassMonthlyFee({
    required String className,
    required int monthlyFee,
    bool onlyMissing = false,
  }) async {
    if (monthlyFee <= 0) throw ArgumentError('Enter a monthly fee');
    final targets = [
      for (final student in await students())
        if (student.active &&
            student.className == className &&
            student.monthlyFee != monthlyFee &&
            !(onlyMissing && student.monthlyFee > 0))
          student.id,
    ];
    final db = await _open();
    await db.transaction((txn) async {
      for (final id in targets) {
        final updated = await txn.update(
          _students,
          {'monthly_fee': monthlyFee},
          where: 'student_id = ?',
          whereArgs: [id],
        );
        if (updated == 0) {
          await txn.insert(_students, {
            'student_id': id,
            'monthly_fee': monthlyFee,
          });
        }
      }
    });
    return targets.length;
  }

  /// Bills and Payments of each requested student, in one pass per table.
  Future<Map<int, FeeAccount>> accounts(Iterable<int> studentIds) async {
    final ids = studentIds.toSet().toList();
    final db = await _open();
    final opening = <int, int>{};
    final bills = <int, List<BillEntry>>{};
    final payments = <int, List<PaymentEntry>>{};
    for (var start = 0; start < ids.length; start += 800) {
      final chunk = ids.skip(start).take(800).toList();
      final inList =
          'student_id IN (${List.filled(chunk.length, '?').join(',')})';
      for (final row in await db.query(
        _students,
        where: inList,
        whereArgs: chunk,
      )) {
        opening[row['student_id'] as int] = row['opening_balance'] as int;
      }
      for (final row in await db.query(
        _bills,
        where: inList,
        whereArgs: chunk,
      )) {
        (bills[row['student_id'] as int] ??= []).add(
          BillEntry(
            month: row['month'] as String,
            heads: _heads(row),
            className: row['class_name'] as String?,
            billDate: row['bill_date'] as String?,
          ),
        );
      }
      for (final row in await db.query(
        _payments,
        where: '$inList AND voided_at IS NULL',
        whereArgs: chunk,
      )) {
        (payments[row['student_id'] as int] ??= []).add(
          PaymentEntry(
            month: row['for_month'] as String,
            amount: row['amount'] as int,
          ),
        );
      }
    }
    return {
      for (final id in ids)
        id: FeeAccount(
          openingBalance: opening[id] ?? 0,
          bills: bills[id] ?? const [],
          payments: payments[id] ?? const [],
        ),
    };
  }

  // Bills

  Future<List<FeeBill>> bills({String? month, int? studentId}) async {
    final db = await _open();
    final clauses = <String>[];
    final args = <Object?>[];
    if (month != null) {
      clauses.add('b.month = ?');
      args.add(month);
    }
    if (studentId != null) {
      clauses.add('b.student_id = ?');
      args.add(studentId);
    }
    final rows = await db.rawQuery('''
      SELECT b.*, s.admission_no, s.first_name, s.last_name
      FROM $_bills b JOIN students s ON s.id = b.student_id
      ${clauses.isEmpty ? '' : 'WHERE ${clauses.join(' AND ')}'}
      ORDER BY b.month DESC, s.admission_no
    ''', args);
    return [
      for (final row in rows)
        FeeBill(
          id: row['id'] as int,
          studentId: row['student_id'] as int,
          admissionNo: row['admission_no']?.toString() ?? '',
          studentName: '${row['first_name'] ?? ''} ${row['last_name'] ?? ''}'
              .trim(),
          month: row['month'] as String,
          billDate: row['bill_date'] as String,
          className: row['class_name'] as String? ?? '',
          heads: _heads(row),
          remarks: row['remarks'] as String? ?? '',
        ),
    ];
  }

  /// Adds the Bills row for a student and month, or replaces it.
  Future<void> saveBill({
    required int studentId,
    required String month,
    required String billDate,
    required FeeHeads heads,
    String? remarks,
  }) async {
    _requireMonth(month);
    final values = [
      heads.monthly,
      heads.admission,
      heads.exam,
      heads.transport,
      heads.copies,
      heads.others,
      heads.discount,
    ];
    if (values.any((v) => v < 0)) {
      throw ArgumentError('Fee amounts cannot be negative');
    }
    final db = await _open();
    await db.transaction((txn) async {
      final row = {
        'bill_date': billDate,
        'monthly_fee': heads.monthly,
        'admission_fee': heads.admission,
        'exam_fee': heads.exam,
        'transport': heads.transport,
        'copies': heads.copies,
        'others': heads.others,
        'discount': heads.discount,
        'remarks': remarks?.trim(),
      };
      final updated = await txn.update(
        _bills,
        row,
        where: 'student_id = ? AND month = ?',
        whereArgs: [studentId, month],
      );
      if (updated == 0) {
        await txn.insert(_bills, {
          ...row,
          'student_id': studentId,
          'month': month,
          'class_name': await _className(txn, studentId),
        });
      }
    });
  }

  Future<void> deleteBill(int id) async {
    final db = await _open();
    await db.delete(_bills, where: 'id = ?', whereArgs: [id]);
  }

  /// The Monthly Bills sheet: every active student and whether this month's
  /// monthly fee is already in Bills.
  Future<List<MonthlyBillDraft>> monthlyDrafts(String month) async {
    _requireMonth(month);
    final db = await _open();
    final added = {
      for (final row in await db.query(
        _bills,
        columns: ['student_id'],
        where: 'month = ? AND monthly_fee > 0',
        whereArgs: [month],
      ))
        row['student_id'] as int,
    };
    return [
      for (final student in await students())
        if (student.active)
          MonthlyBillDraft(
            student: student,
            alreadyAdded: added.contains(student.id),
          ),
    ];
  }

  /// Adds monthly fee, transport and discount for every active student who
  /// does not have this month yet. A row holding only extra charges is filled
  /// in. Returns the number of students billed.
  Future<int> addMonthlyBills({
    required String month,
    required String billDate,
  }) async {
    final drafts = await monthlyDrafts(month);
    final db = await _open();
    return db.transaction((txn) async {
      var count = 0;
      for (final draft in drafts.where((d) => !d.alreadyAdded)) {
        final student = draft.student;
        if (student.monthlyFee == 0 &&
            student.transportFee == 0 &&
            student.discount == 0) {
          continue;
        }
        final existing = await txn.query(
          _bills,
          where: 'student_id = ? AND month = ?',
          whereArgs: [student.id, month],
        );
        final charges = {
          'monthly_fee': student.monthlyFee,
          'transport': student.transportFee,
          'discount': student.discount,
        };
        if (existing.isEmpty) {
          await txn.insert(_bills, {
            ...charges,
            'student_id': student.id,
            'month': month,
            'bill_date': billDate,
            'class_name': student.className,
          });
        } else {
          final row = existing.single;
          final changed = charges.entries.any(
            (e) => row[e.key] == 0 && e.value != 0,
          );
          if (!changed) continue;
          await txn.update(
            _bills,
            {
              for (final e in charges.entries)
                e.key: row[e.key] == 0 ? e.value : row[e.key],
            },
            where: 'id = ?',
            whereArgs: [row['id']],
          );
        }
        count++;
      }
      return count;
    });
  }

  /// Adds [amount] to the Others column, e.g. for a discipline fine.
  Future<int> addOtherCharge(
    DatabaseExecutor txn, {
    required int studentId,
    required String date,
    required int amount,
    required String remarks,
  }) async {
    final parsed = DateTime.tryParse(date) ?? DateTime.now();
    final month = monthKey(parsed);
    final existing = await txn.query(
      _bills,
      where: 'student_id = ? AND month = ?',
      whereArgs: [studentId, month],
    );
    if (existing.isEmpty) {
      return txn.insert(_bills, {
        'student_id': studentId,
        'month': month,
        'bill_date': date,
        'class_name': await _className(txn, studentId),
        'others': amount,
        'remarks': remarks,
      });
    }
    final row = existing.single;
    final note = (row['remarks'] as String?)?.trim() ?? '';
    await txn.update(
      _bills,
      {
        'others': (row['others'] as int) + amount,
        'remarks': note.isEmpty ? remarks : '$note; $remarks',
      },
      where: 'id = ?',
      whereArgs: [row['id']],
    );
    return row['id'] as int;
  }

  // Payments

  Future<List<FeePayment>> payments({int? studentId, String? forMonth}) async {
    final db = await _open();
    final clauses = <String>[];
    final args = <Object?>[];
    if (studentId != null) {
      clauses.add('p.student_id = ?');
      args.add(studentId);
    }
    if (forMonth != null) {
      clauses.add('p.for_month = ?');
      args.add(forMonth);
    }
    final rows = await db.rawQuery('''
      SELECT p.*, s.admission_no, s.first_name, s.last_name
      FROM $_payments p JOIN students s ON s.id = p.student_id
      ${clauses.isEmpty ? '' : 'WHERE ${clauses.join(' AND ')}'}
      ORDER BY p.payment_date DESC, p.id DESC
    ''', args);
    return [
      for (final row in rows)
        FeePayment(
          id: row['id'] as int,
          studentId: row['student_id'] as int,
          admissionNo: row['admission_no']?.toString() ?? '',
          studentName: '${row['first_name'] ?? ''} ${row['last_name'] ?? ''}'
              .trim(),
          paymentDate: row['payment_date'] as String,
          receiptNo: row['receipt_no'] as String,
          forMonth: row['for_month'] as String,
          amount: row['amount'] as int,
          remarks: row['remarks'] as String? ?? '',
          voided: row['voided_at'] != null,
          voidReason: row['void_reason'] as String? ?? '',
        ),
    ];
  }

  Future<String> nextReceiptNo() async {
    final db = await _open();
    final rows = await db.rawQuery(
      'SELECT MAX(CAST(receipt_no AS INTEGER)) AS n FROM $_payments',
    );
    return (((rows.first['n'] as num?)?.toInt() ?? 0) + 1).toString();
  }

  Future<int> addPayment({
    required int studentId,
    required String paymentDate,
    required String receiptNo,
    required String forMonth,
    required int amount,
    String? remarks,
  }) async {
    _requireMonth(forMonth);
    final receipt = receiptNo.trim();
    if (receipt.isEmpty) throw ArgumentError('Receipt number is required');
    if (amount <= 0) throw ArgumentError('Amount must be more than zero');
    final db = await _open();
    return db.transaction((txn) async {
      final duplicate = await txn.query(
        _payments,
        where: 'receipt_no = ? AND voided_at IS NULL',
        whereArgs: [receipt],
        limit: 1,
      );
      if (duplicate.isNotEmpty) {
        throw ArgumentError('Receipt number $receipt is already used');
      }
      final id = await txn.insert(_payments, {
        'student_id': studentId,
        'payment_date': paymentDate,
        'receipt_no': receipt,
        'for_month': forMonth,
        'amount': amount,
        'remarks': remarks?.trim(),
        'created_at': DateTime.now().toIso8601String(),
      });
      final cash = await txn.query(
        DatabaseConstants.tableCashbookAccounts,
        columns: ['id'],
        where: 'type = ?',
        whereArgs: ['Cash'],
        orderBy: 'id',
        limit: 1,
      );
      final head = await txn.query(
        DatabaseConstants.tableAccountHeads,
        columns: ['id'],
        where: 'type = ? AND name = ?',
        whereArgs: ['Income', 'School Fees'],
        limit: 1,
      );
      if (cash.isNotEmpty && head.isNotEmpty) {
        await _cashbook.postWithExecutor(
          executor: txn,
          date: paymentDate,
          type: 'Income',
          headId: head.first['id'] as int,
          accountId: cash.first['id'] as int,
          amount: amount * 100,
          method: 'Cash',
          reference: receipt,
          description: 'Student fee receipt $receipt',
          sourceModule: 'fee_register',
          sourceId: id.toString(),
        );
      }
      return id;
    });
  }

  /// Payments rows are never deleted: a wrong one is voided with a reason.
  Future<void> voidPayment(int id, String reason) async {
    if (reason.trim().isEmpty) throw ArgumentError('A void reason is required');
    final db = await _open();
    await db.transaction((txn) async {
      final now = DateTime.now().toIso8601String();
      final updated = await txn.update(
        _payments,
        {'voided_at': now, 'void_reason': reason.trim()},
        where: 'id = ? AND voided_at IS NULL',
        whereArgs: [id],
      );
      if (updated == 0) throw StateError('Payment is already voided');
      await txn.update(
        DatabaseConstants.tableCashbookEntries,
        {'void_reason': reason.trim(), 'voided_at': now},
        where:
            "source_module = 'fee_register' AND source_id = ? AND void_reason IS NULL",
        whereArgs: [id.toString()],
      );
    });
  }

  // Figures used elsewhere in the app

  Future<int> totalCollected() async {
    final db = await _open();
    final rows = await db.rawQuery(
      'SELECT COALESCE(SUM(amount), 0) AS n FROM $_payments WHERE voided_at IS NULL',
    );
    return (rows.first['n'] as num).toInt();
  }

  /// `Paid`, `Partial` or `Pending` for each student.
  Future<Map<int, String>> studentStatuses(Iterable<int> studentIds) async {
    final accountsById = await accounts(studentIds);
    return {
      for (final entry in accountsById.entries) entry.key: _status(entry.value),
    };
  }

  static String _status(FeeAccount account) {
    final hasRecord = account.bills.isNotEmpty || account.openingBalance != 0;
    if (hasRecord && account.balance <= 0) return 'Paid';
    return account.payments.isEmpty ? 'Pending' : 'Partial';
  }

  static FeeHeads _heads(Map<String, Object?> row) => FeeHeads(
    monthly: row['monthly_fee'] as int,
    admission: row['admission_fee'] as int,
    exam: row['exam_fee'] as int,
    transport: row['transport'] as int,
    copies: row['copies'] as int,
    others: row['others'] as int,
    discount: row['discount'] as int,
  );

  static Future<String?> _className(DatabaseExecutor db, int studentId) async {
    final rows = await db.rawQuery(
      'SELECT c.class_name FROM students s '
      'LEFT JOIN classes c ON c.id = s.class_id WHERE s.id = ?',
      [studentId],
    );
    return rows.isEmpty ? null : rows.first['class_name'] as String?;
  }

  static void _requireMonth(String month) {
    if (!RegExp(r'^\d{4}-(0[1-9]|1[0-2])$').hasMatch(month)) {
      throw ArgumentError.value(month, 'month', 'Expected YYYY-MM');
    }
  }
}
