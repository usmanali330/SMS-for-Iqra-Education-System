import 'package:sqflite/sqflite.dart';

import '../database/database_constants.dart';
import '../database/database_helper.dart';
import 'cashbook_posting_service.dart';
import 'fee_ledger_math.dart';

class FeeLedgerRate {
  final int? amountMinor;
  final int discountMinor;

  const FeeLedgerRate({
    this.amountMinor,
    this.discountMinor = 0,
  });
}

class FeeLedgerLine {
  final int feeHeadId;
  final int amountMinor;
  final int discountMinor;
  final String lineType;
  final String? description;

  const FeeLedgerLine({
    required this.feeHeadId,
    required this.amountMinor,
    this.discountMinor = 0,
    this.lineType = 'charge',
    this.description,
  });
}

class FeeVoucherBalance {
  final int id;
  final int studentId;
  final int? classId;
  final int? sessionId;
  final String voucherNo;
  final String voucherType;
  final String? voucherMonth;
  final String? dueDate;
  final String status;
  final String studentName;
  final String? admissionNo;
  final String? className;
  final int dueMinor;
  final int paidMinor;
  final int balanceMinor;

  const FeeVoucherBalance({
    required this.id,
    required this.studentId,
    required this.classId,
    required this.sessionId,
    required this.voucherNo,
    required this.voucherType,
    required this.voucherMonth,
    required this.dueDate,
    required this.status,
    required this.studentName,
    required this.admissionNo,
    required this.className,
    required this.dueMinor,
    required this.paidMinor,
    required this.balanceMinor,
  });

  factory FeeVoucherBalance.fromMap(Map<String, Object?> row) {
    final due = (row['due_minor'] as num?)?.toInt() ?? 0;
    final paid = (row['paid_minor'] as num?)?.toInt() ?? 0;
    final balance = FeeLedgerMath.remainingBalance(
      dueMinor: due,
      paidMinor: paid,
    );
    final persistedStatus = row['status'] as String? ?? 'issued';
    final status = persistedStatus == 'reversed'
        ? 'Reversed'
        : balance == 0
            ? 'Paid'
            : paid > 0
                ? 'Partial'
                : _isPastDue(row['due_date'] as String?)
                    ? 'Overdue'
                    : 'Unpaid';
    return FeeVoucherBalance(
      id: row['id'] as int,
      studentId: row['student_id'] as int,
      classId: row['class_id'] as int?,
      sessionId: row['session_id'] as int?,
      voucherNo: row['voucher_no'] as String,
      voucherType: row['voucher_type'] as String,
      voucherMonth: row['voucher_month'] as String?,
      dueDate: row['due_date'] as String?,
      status: status,
      studentName: (row['student_name'] as String?)?.trim() ?? '',
      admissionNo: row['admission_no'] as String?,
      className: row['class_name_snapshot'] as String?,
      dueMinor: due,
      paidMinor: paid,
      balanceMinor: balance,
    );
  }

  static bool _isPastDue(String? dueDate) {
    final parsed = DateTime.tryParse(dueDate ?? '');
    if (parsed == null) return false;
    final due = DateTime(parsed.year, parsed.month, parsed.day);
    final today = DateTime.now();
    return due.isBefore(DateTime(today.year, today.month, today.day));
  }
}

class FeeLedgerService {
  final DatabaseHelper _dbHelper;
  final CashbookPostingService _cashbookPostingService;

  FeeLedgerService({
    DatabaseHelper? dbHelper,
    CashbookPostingService? cashbookPostingService,
  }) : _dbHelper = dbHelper ?? DatabaseHelper(),
       _cashbookPostingService =
           cashbookPostingService ?? CashbookPostingService();

  Future<List<Map<String, Object?>>> getSessions() async {
    final db = await _database();
    return db.query(
      DatabaseConstants.tableFeeSessions,
      orderBy: 'starts_on DESC, id DESC',
    );
  }

  Future<List<Map<String, Object?>>> getFeeHeads({
    bool activeOnly = true,
  }) async {
    final db = await _database();
    return db.query(
      DatabaseConstants.tableFeeHeads,
      where: activeOnly ? 'is_active = 1' : null,
      orderBy: 'name COLLATE NOCASE',
    );
  }

  Future<List<Map<String, Object?>>> getClasses() async {
    final db = await _database();
    return db.query(
      DatabaseConstants.tableClasses,
      orderBy: 'class_name COLLATE NOCASE, section COLLATE NOCASE',
    );
  }

  Future<List<Map<String, Object?>>> searchStudents({
    String? query,
    int? classId,
    bool activeOnly = false,
    int limit = 100,
  }) async {
    final db = await _database();
    final clauses = <String>[];
    final args = <Object?>[];
    if (classId != null) {
      clauses.add('s.class_id = ?');
      args.add(classId);
    }
    if (activeOnly) clauses.add('s.status = 1');
    final term = query?.trim();
    if (term != null && term.isNotEmpty) {
      clauses.add('''(
        s.first_name LIKE ? OR s.last_name LIKE ? OR
        s.admission_no LIKE ? OR s.student_id LIKE ? OR
        s.father_name LIKE ?
      )''');
      final pattern = '%$term%';
      args.addAll(List.filled(5, pattern));
    }
    args.add(limit);
    return db.rawQuery('''
      SELECT s.id, s.admission_no, s.student_id, s.roll_no,
             s.first_name, s.last_name, s.father_name, s.status,
             s.class_id, c.class_name, c.section
      FROM students s
      LEFT JOIN classes c ON c.id = s.class_id
      ${clauses.isEmpty ? '' : 'WHERE ${clauses.join(' AND ')}'}
      ORDER BY s.first_name COLLATE NOCASE, s.last_name COLLATE NOCASE
      LIMIT ?
      ''', args);
  }

  Future<List<Map<String, Object?>>> getReceipts({
    int? sessionId,
    int? classId,
    String? month,
    int? studentId,
    int limit = 500,
  }) async {
    final db = await _database();
    final clauses = <String>[];
    final args = <Object?>[];
    if (sessionId != null) {
      clauses.add('r.session_id = ?');
      args.add(sessionId);
    }
    if (classId != null) {
      clauses.add('s.class_id = ?');
      args.add(classId);
    }
    if (month != null) {
      _requireMonth(month);
      clauses.add('r.for_month = ?');
      args.add(month);
    }
    if (studentId != null) {
      clauses.add('r.student_id = ?');
      args.add(studentId);
    }
    args.add(limit);
    return db.rawQuery('''
      SELECT r.id, r.student_id, r.session_id, r.receipt_no,
             r.source_receipt_no, r.payment_date, r.for_month,
             r.amount_minor, r.payment_method, r.reference, r.remarks,
             r.received_by, r.legacy_voided,
             TRIM(COALESCE(s.first_name, '') || ' ' ||
                  COALESCE(s.last_name, '')) AS student_name,
             s.admission_no, s.class_id, c.class_name,
             r.amount_minor - COALESCE((
               SELECT SUM(rv.amount_minor)
               FROM fee_receipt_reversals rv WHERE rv.receipt_id = r.id
             ), 0) AS net_amount_minor
      FROM fee_receipts r
      JOIN students s ON s.id = r.student_id
      LEFT JOIN classes c ON c.id = s.class_id
      ${clauses.isEmpty ? '' : 'WHERE ${clauses.join(' AND ')}'}
      ORDER BY r.payment_date DESC, r.id DESC
      LIMIT ?
      ''', args);
  }

  Future<List<Map<String, Object?>>> getDailyCollection({
    required String date,
    int? sessionId,
  }) async {
    _requiredDate(date, 'Collection date');
    final db = await _database();
    return db.rawQuery('''
      SELECT r.payment_date,
             COALESCE(SUM(r.amount_minor - COALESCE((
               SELECT SUM(rv.amount_minor)
               FROM fee_receipt_reversals rv WHERE rv.receipt_id = r.id
             ), 0)), 0) AS collected_minor,
             COUNT(*) AS receipt_count
      FROM fee_receipts r
      WHERE r.legacy_voided = 0 AND r.payment_date = ?
        AND (? IS NULL OR r.session_id = ?)
      GROUP BY r.payment_date
      ''', [date, sessionId, sessionId]);
  }

  Future<List<Map<String, Object?>>> getMonthlyCollection({
    required int sessionId,
    String? month,
  }) async {
    if (month != null) _requireMonth(month);
    final db = await _database();
    return db.rawQuery('''
      SELECT r.for_month,
             COALESCE(SUM(r.amount_minor - COALESCE((
               SELECT SUM(rv.amount_minor)
               FROM fee_receipt_reversals rv WHERE rv.receipt_id = r.id
             ), 0)), 0) AS collected_minor,
             COUNT(*) AS receipt_count
      FROM fee_receipts r
      WHERE r.legacy_voided = 0 AND r.session_id = ?
        AND (? IS NULL OR r.for_month = ?)
      GROUP BY r.for_month
      ORDER BY r.for_month
      ''', [sessionId, month, month]);
  }

  Future<List<Map<String, Object?>>> getDefaulters({
    required int sessionId,
    required String asOfDate,
    int? classId,
    String? month,
  }) async {
    _requiredDate(asOfDate, 'Report date');
    final vouchers = await getVouchers(
      sessionId: sessionId,
      classId: classId,
      month: month,
      limit: 100000,
    );
    return vouchers
        .where(
          (voucher) =>
              voucher.balanceMinor > 0 &&
              voucher.dueDate != null &&
              voucher.dueDate!.compareTo(asOfDate) < 0,
        )
        .map(
          (voucher) => <String, Object?>{
            'student_id': voucher.studentId,
            'student_name': voucher.studentName,
            'admission_no': voucher.admissionNo,
            'class_name': voucher.className,
            'voucher_no': voucher.voucherNo,
            'voucher_month': voucher.voucherMonth,
            'due_date': voucher.dueDate,
            'due_minor': voucher.dueMinor,
            'paid_minor': voucher.paidMinor,
            'balance_minor': voucher.balanceMinor,
          },
        )
        .toList();
  }

  Future<List<Map<String, Object?>>> getClassWiseSummary({
    required int sessionId,
    String? month,
  }) async {
    final vouchers = await getVouchers(
      sessionId: sessionId,
      month: month,
      limit: 100000,
    );
    final grouped = <String, Map<String, Object?>>{};
    for (final voucher in vouchers) {
      final key = voucher.classId?.toString() ?? 'unknown';
      final row = grouped.putIfAbsent(key, () {
        return {
          'class_id': voucher.classId,
          'class_name': voucher.className ?? 'Class unavailable',
          'voucher_count': 0,
          'due_minor': 0,
          'paid_minor': 0,
          'balance_minor': 0,
        };
      });
      row['voucher_count'] = (row['voucher_count'] as int) + 1;
      row['due_minor'] = (row['due_minor'] as int) + voucher.dueMinor;
      row['paid_minor'] = (row['paid_minor'] as int) + voucher.paidMinor;
      row['balance_minor'] =
          (row['balance_minor'] as int) + voucher.balanceMinor;
    }
    return grouped.values.toList()
      ..sort(
        (a, b) => (a['class_name'] as String).compareTo(
          b['class_name'] as String,
        ),
      );
  }

  Future<List<Map<String, Object?>>> getStudentLedger({
    required int studentId,
    required int sessionId,
  }) async {
    final vouchers = await getVouchers(
      sessionId: sessionId,
      studentId: studentId,
      limit: 100000,
    );
    final receipts = await getReceipts(
      sessionId: sessionId,
      studentId: studentId,
      limit: 100000,
    );
    final entries = <Map<String, Object?>>[
      for (final voucher in vouchers)
        {
          'date': voucher.dueDate ?? voucher.voucherMonth ?? '',
          'type': 'Voucher',
          'reference': voucher.voucherNo,
          'description': voucher.voucherType,
          'charge_minor': voucher.dueMinor,
          'paid_minor': 0,
          'balance_minor': voucher.balanceMinor,
        },
      for (final receipt in receipts)
        if ((receipt['legacy_voided'] as num?)?.toInt() != 1)
          {
            'date': receipt['payment_date'] ?? '',
            'type': 'Receipt',
            'reference': receipt['receipt_no'],
            'description': receipt['payment_method'],
            'charge_minor': 0,
            'paid_minor': receipt['net_amount_minor'],
            'balance_minor': 0,
          },
    ];
    entries.sort(
      (a, b) => (a['date'] as String).compareTo(b['date'] as String),
    );
    return entries;
  }

  Future<int> createSession({
    required String name,
    required String startsOn,
    required String endsOn,
    bool isCurrent = false,
  }) async {
    final cleanedName = name.trim();
    final start = _requiredDate(startsOn, 'Session start date');
    final end = _requiredDate(endsOn, 'Session end date');
    if (cleanedName.isEmpty) throw ArgumentError('Session name is required');
    if (end.isBefore(start)) {
      throw ArgumentError('Session end date must be on or after its start date');
    }

    final db = await _database();
    return db.transaction((txn) async {
      if (isCurrent) {
        await txn.update(
          DatabaseConstants.tableFeeSessions,
          {'is_current': 0},
          where: 'is_current = 1',
        );
      }
      return txn.insert(DatabaseConstants.tableFeeSessions, {
        'name': cleanedName,
        'starts_on': start.toIso8601String().split('T').first,
        'ends_on': end.toIso8601String().split('T').first,
        'is_current': isCurrent ? 1 : 0,
        'created_at': DateTime.now().toIso8601String(),
      });
    });
  }

  Future<int> saveFeeHead({
    int? id,
    required String code,
    required String name,
    required bool isActive,
  }) async {
    final cleanedCode = code.trim().toUpperCase();
    final cleanedName = name.trim();
    if (cleanedCode.isEmpty || cleanedName.isEmpty) {
      throw ArgumentError('Fee head code and name are required');
    }
    final db = await _database();
    if (id == null) {
      return db.insert(DatabaseConstants.tableFeeHeads, {
        'code': cleanedCode,
        'name': cleanedName,
        'is_active': isActive ? 1 : 0,
        'created_at': DateTime.now().toIso8601String(),
      });
    }
    final updated = await db.update(
      DatabaseConstants.tableFeeHeads,
      {'code': cleanedCode, 'name': cleanedName, 'is_active': isActive ? 1 : 0},
      where: 'id = ?',
      whereArgs: [id],
    );
    if (updated == 0) throw StateError('Fee head $id was not found');
    return id;
  }

  Future<void> saveClassFeeStructure({
    required int classId,
    required int sessionId,
    required String name,
    required Map<int, FeeLedgerRate> rates,
  }) async {
    if (rates.isEmpty) throw ArgumentError('At least one fee head is required');
    for (final rate in rates.values) {
      if (rate.amountMinor == null) {
        throw ArgumentError('Class rates must include an amount');
      }
      FeeLedgerMath.netLineAmount(
        amountMinor: rate.amountMinor!,
        discountMinor: rate.discountMinor,
      );
    }
    final db = await _database();
    await db.transaction((txn) async {
      final matches = await txn.query(
        DatabaseConstants.tableFeeStructures,
        columns: ['id'],
        where: 'class_id = ? AND session_id = ?',
        whereArgs: [classId, sessionId],
        limit: 1,
      );
      final structureId = matches.isEmpty
          ? await txn.insert(DatabaseConstants.tableFeeStructures, {
              'class_id': classId,
              'session_id': sessionId,
              'name': name.trim().isEmpty ? 'Standard Fees' : name.trim(),
              'created_at': DateTime.now().toIso8601String(),
            })
          : matches.single['id'] as int;
      if (matches.isNotEmpty) {
        await txn.update(
          DatabaseConstants.tableFeeStructures,
          {'name': name.trim().isEmpty ? 'Standard Fees' : name.trim()},
          where: 'id = ?',
          whereArgs: [structureId],
        );
        await txn.delete(
          DatabaseConstants.tableFeeStructureItems,
          where: 'structure_id = ?',
          whereArgs: [structureId],
        );
      }
      for (final entry in rates.entries) {
        await txn.insert(DatabaseConstants.tableFeeStructureItems, {
          'structure_id': structureId,
          'fee_head_id': entry.key,
          'amount_minor': entry.value.amountMinor,
          'discount_minor': entry.value.discountMinor,
        });
      }
    });
  }

  Future<int> saveStudentFeeOverride({
    int? id,
    required int studentId,
    required int sessionId,
    required int feeHeadId,
    required FeeLedgerRate rate,
    required String validFromMonth,
    String? validToMonth,
  }) async {
    _requireMonth(validFromMonth);
    if (validToMonth != null) {
      _requireMonth(validToMonth);
      if (validToMonth.compareTo(validFromMonth) < 0) {
        throw ArgumentError('Override end month precedes its start month');
      }
    }
    if (rate.amountMinor != null &&
        (rate.amountMinor! < 0 || rate.discountMinor > rate.amountMinor!)) {
      throw ArgumentError('Override discount cannot exceed its fee amount');
    }
    if (rate.discountMinor < 0) {
      throw ArgumentError('Override discount cannot be negative');
    }
    final db = await _database();
    final values = {
      'student_id': studentId,
      'session_id': sessionId,
      'fee_head_id': feeHeadId,
      'amount_minor': rate.amountMinor,
      'discount_minor': rate.discountMinor,
      'valid_from_month': validFromMonth,
      'valid_to_month': validToMonth,
    };
    if (id == null) {
      return db.insert(DatabaseConstants.tableStudentFeeOverrides, values);
    }
    final updated = await db.update(
      DatabaseConstants.tableStudentFeeOverrides,
      values,
      where: 'id = ?',
      whereArgs: [id],
    );
    if (updated == 0) throw StateError('Student fee override $id was not found');
    return id;
  }

  Future<int> generateMonthlyVouchers({
    required int sessionId,
    required String month,
    required String dueDate,
    int? classId,
  }) async {
    _requireMonth(month);
    _requiredDate(dueDate, 'Voucher due date');
    final db = await _database();
    return db.transaction((txn) async {
      final students = await txn.rawQuery('''
        SELECT s.id, s.class_id, c.class_name
        FROM students s
        LEFT JOIN classes c ON c.id = s.class_id
        WHERE s.status = 1
          AND s.class_id IS NOT NULL
          AND (? IS NULL OR s.class_id = ?)
        ORDER BY s.class_id, s.id
        ''', [classId, classId]);
      var created = 0;
      for (final student in students) {
        final studentId = student['id'] as int;
        final studentClassId = student['class_id'] as int;
        final structureRows = await txn.rawQuery('''
          SELECT i.fee_head_id, i.amount_minor, i.discount_minor
          FROM fee_structures fs
          JOIN fee_structure_items i ON i.structure_id = fs.id
          JOIN fee_heads h ON h.id = i.fee_head_id AND h.is_active = 1
          WHERE fs.class_id = ? AND fs.session_id = ? AND fs.is_active = 1
          ''', [studentClassId, sessionId]);
        final rates = <int, FeeLedgerRate>{
          for (final row in structureRows)
            row['fee_head_id'] as int: FeeLedgerRate(
              amountMinor: (row['amount_minor'] as num).toInt(),
              discountMinor: (row['discount_minor'] as num).toInt(),
            ),
        };
        final overrides = await txn.query(
          DatabaseConstants.tableStudentFeeOverrides,
          where: 'student_id = ? AND session_id = ? '
              'AND valid_from_month <= ? '
              'AND (valid_to_month IS NULL OR valid_to_month >= ?)',
          whereArgs: [studentId, sessionId, month, month],
          orderBy: 'valid_from_month DESC',
        );
        for (final row in overrides) {
          final headId = row['fee_head_id'] as int;
          if (rates.containsKey(headId) &&
              overrides.where((item) => item['fee_head_id'] == headId).length >
                  1) {
            throw StateError(
              'Overlapping fee overrides for student $studentId and head $headId',
            );
          }
          final base = rates[headId];
          final amount = (row['amount_minor'] as num?)?.toInt() ??
              base?.amountMinor;
          if (amount == null) continue;
          rates[headId] = FeeLedgerRate(
            amountMinor: amount,
            discountMinor: (row['discount_minor'] as num).toInt(),
          );
        }
        if (rates.isEmpty) continue;

        final lines = rates.entries
            .map(
              (entry) => FeeLedgerLine(
                feeHeadId: entry.key,
                amountMinor: entry.value.amountMinor!,
                discountMinor: entry.value.discountMinor,
              ),
            )
            .toList();
        final voucherId = await _insertVoucher(
          txn,
          studentId: studentId,
          classId: studentClassId,
          className: student['class_name'] as String?,
          sessionId: sessionId,
          month: month,
          dueDate: dueDate,
          voucherType: 'monthly',
          lines: lines,
          ignoreDuplicateMonthly: true,
        );
        if (voucherId != null) created++;
      }
      return created;
    });
  }

  Future<int> createVoucher({
    required int studentId,
    required int sessionId,
    required String month,
    required String dueDate,
    required String voucherType,
    required List<FeeLedgerLine> lines,
    int? classId,
    String? className,
    String? notes,
  }) async {
    _requireMonth(month);
    _requiredDate(dueDate, 'Voucher due date');
    if (!{'one_off', 'opening_balance'}.contains(voucherType)) {
      throw ArgumentError('Unsupported manually created voucher type');
    }
    if (lines.isEmpty) throw ArgumentError('A voucher requires at least one line');
    final db = await _database();
    return db.transaction((txn) async {
      final id = await _insertVoucher(
        txn,
        studentId: studentId,
        classId: classId,
        className: className,
        sessionId: sessionId,
        month: month,
        dueDate: dueDate,
        voucherType: voucherType,
        lines: lines,
        notes: notes,
      );
      if (id == null) throw StateError('Could not create fee voucher');
      return id;
    });
  }

  Future<List<FeeVoucherBalance>> getVouchers({
    int? sessionId,
    int? classId,
    String? month,
    int? studentId,
    String? status,
    String? query,
    int limit = 100,
    int offset = 0,
  }) async {
    final db = await _database();
    final clauses = <String>[];
    final args = <Object?>[];
    if (sessionId != null) {
      clauses.add('v.session_id = ?');
      args.add(sessionId);
    }
    if (classId != null) {
      clauses.add('v.class_id = ?');
      args.add(classId);
    }
    if (studentId != null) {
      clauses.add('v.student_id = ?');
      args.add(studentId);
    }
    if (month != null) {
      _requireMonth(month);
      clauses.add('v.voucher_month = ?');
      args.add(month);
    }
    final term = query?.trim();
    if (term != null && term.isNotEmpty) {
      clauses.add('''(
        s.first_name LIKE ? OR s.last_name LIKE ? OR
        s.admission_no LIKE ? OR s.student_id LIKE ? OR
        s.father_name LIKE ? OR v.voucher_no LIKE ?
      )''');
      final pattern = '%$term%';
      args.addAll(List.filled(6, pattern));
    }
    clauses.add("v.status <> 'reversed'");
    final rows = await db.rawQuery('''
      SELECT v.id, v.student_id, v.class_id, v.session_id, v.voucher_no,
             v.voucher_type, v.voucher_month, v.due_date, v.status,
             v.class_name_snapshot,
             TRIM(COALESCE(s.first_name, '') || ' ' ||
                  COALESCE(s.last_name, '')) AS student_name,
             s.admission_no,
             COALESCE((
               SELECT SUM(l.amount_minor - l.discount_minor)
               FROM fee_voucher_lines l WHERE l.voucher_id = v.id
             ), 0) AS due_minor,
             COALESCE((
               SELECT SUM(a.amount_minor - COALESCE((
                 SELECT SUM(ra.amount_minor)
                 FROM fee_receipt_reversal_allocations ra
                 WHERE ra.allocation_id = a.id
               ), 0))
               FROM fee_receipt_allocations a
               JOIN fee_receipts r ON r.id = a.receipt_id
               WHERE a.voucher_id = v.id AND r.legacy_voided = 0
             ), 0) AS paid_minor
      FROM fee_vouchers v
      JOIN students s ON s.id = v.student_id
      ${clauses.isEmpty ? '' : 'WHERE ${clauses.join(' AND ')}'}
      ORDER BY v.voucher_month DESC, v.due_date ASC, v.id DESC
      ''', args);
    final vouchers = rows.map(FeeVoucherBalance.fromMap).toList();
    final filtered = status == null
        ? vouchers
        : vouchers.where((voucher) => voucher.status == status).toList();
    return filtered.skip(offset).take(limit).toList();
  }

  Future<int> recordReceipt({
    required int studentId,
    required int sessionId,
    required String forMonth,
    required String paymentDate,
    required int amountMinor,
    required String paymentMethod,
    String? sourceReceiptNo,
    String? reference,
    String? remarks,
    String? receivedBy,
  }) async {
    _requireMonth(forMonth);
    _requiredDate(paymentDate, 'Payment date');
    if (amountMinor <= 0) throw ArgumentError('Payment amount must be positive');
    if (paymentMethod.trim().isEmpty) {
      throw ArgumentError('Payment method is required');
    }
    final db = await _database();
    return db.transaction((txn) async {
      final targets = await _outstandingForStudent(
        txn,
        studentId: studentId,
        sessionId: sessionId,
        forMonth: forMonth,
      );
      final plan = FeeLedgerMath.allocatePayment(
        paymentMinor: amountMinor,
        forMonth: forMonth,
        outstanding: targets,
      );
      final receiptId = await _nextId(txn, 'fee_receipts');
      final now = DateTime.now().toIso8601String();
      await txn.insert(DatabaseConstants.tableFeeReceipts, {
        'id': receiptId,
        'student_id': studentId,
        'session_id': sessionId,
        'receipt_no': 'RCP-${receiptId.toString().padLeft(8, '0')}',
        'source_receipt_no': sourceReceiptNo,
        'payment_date': paymentDate,
        'for_month': forMonth,
        'amount_minor': amountMinor,
        'payment_method': paymentMethod.trim(),
        'reference': reference,
        'remarks': remarks,
        'received_by': receivedBy,
        'created_at': now,
      });
      for (final allocation in plan.allocations) {
        await txn.insert(DatabaseConstants.tableFeeReceiptAllocations, {
          'receipt_id': receiptId,
          'voucher_id': allocation.voucherId,
          'allocation_type': 'voucher',
          'amount_minor': allocation.amountMinor,
          'created_at': now,
        });
        await _refreshVoucherStatus(txn, allocation.voucherId);
      }
      if (plan.advanceMinor > 0) {
        await txn.insert(DatabaseConstants.tableFeeReceiptAllocations, {
          'receipt_id': receiptId,
          'voucher_id': null,
          'allocation_type': 'advance',
          'amount_minor': plan.advanceMinor,
          'created_at': now,
        });
      }
      await _postCashbookReceipt(
        txn,
        receiptId: receiptId,
        date: paymentDate,
        amountMinor: amountMinor,
        method: paymentMethod,
        reference: reference,
        description: remarks,
      );
      return receiptId;
    });
  }

  Future<void> reverseReceipt({
    required int receiptId,
    required String reason,
  }) async {
    final cleanedReason = reason.trim();
    if (cleanedReason.isEmpty) throw ArgumentError('A reversal reason is required');
    final db = await _database();
    await db.transaction((txn) async {
      final receipts = await txn.query(
        DatabaseConstants.tableFeeReceipts,
        where: 'id = ? AND legacy_voided = 0',
        whereArgs: [receiptId],
        limit: 1,
      );
      if (receipts.isEmpty) {
        throw StateError('Receipt was not found or is already voided');
      }
      final allocations = await txn.rawQuery('''
        SELECT a.id,
               a.amount_minor - COALESCE((
                 SELECT SUM(ra.amount_minor)
                 FROM fee_receipt_reversal_allocations ra
                 WHERE ra.allocation_id = a.id
               ), 0) AS remaining_minor
        FROM fee_receipt_allocations a
        WHERE a.receipt_id = ?
        ''', [receiptId]);
      final remaining = allocations
          .map((row) => (row['remaining_minor'] as num).toInt())
          .where((amount) => amount > 0)
          .toList();
      final totalMinor = remaining.fold<int>(0, (sum, value) => sum + value);
      if (totalMinor <= 0) throw StateError('Receipt has no reversible balance');

      final reversalId = await _nextId(txn, 'fee_receipt_reversals');
      final now = DateTime.now().toIso8601String();
      await txn.insert(DatabaseConstants.tableFeeReceiptReversals, {
        'id': reversalId,
        'receipt_id': receiptId,
        'reversal_no': 'REV-RCP-${reversalId.toString().padLeft(8, '0')}',
        'amount_minor': totalMinor,
        'reason': cleanedReason,
        'reversed_at': now,
        'created_at': now,
      });
      final affectedVouchers = <int>{};
      for (var index = 0; index < allocations.length; index++) {
        final row = allocations[index];
        final amount = (row['remaining_minor'] as num).toInt();
        if (amount <= 0) continue;
        await txn.insert(DatabaseConstants.tableFeeReceiptReversalAllocations, {
          'reversal_id': reversalId,
          'allocation_id': row['id'],
          'amount_minor': amount,
        });
        final voucherId = await _voucherForAllocation(txn, row['id'] as int);
        if (voucherId != null) affectedVouchers.add(voucherId);
      }
      for (final voucherId in affectedVouchers) {
        await _refreshVoucherStatus(txn, voucherId);
      }
      await txn.update(
        DatabaseConstants.tableCashbookEntries,
        {'void_reason': cleanedReason, 'voided_at': now},
        where: "source_module = 'fee_receipt' AND source_id = ? AND void_reason IS NULL",
        whereArgs: [receiptId.toString()],
      );
    });
  }

  Future<void> reverseVoucher({
    required int voucherId,
    required String reason,
    int? replacementVoucherId,
  }) async {
    final cleanedReason = reason.trim();
    if (cleanedReason.isEmpty) throw ArgumentError('A reversal reason is required');
    final db = await _database();
    await db.transaction((txn) async {
      final rows = await txn.query(
        DatabaseConstants.tableFeeVouchers,
        columns: ['id', 'status'],
        where: 'id = ?',
        whereArgs: [voucherId],
        limit: 1,
      );
      if (rows.isEmpty) throw StateError('Voucher $voucherId was not found');
      if (rows.single['status'] == 'reversed') {
        throw StateError('Voucher $voucherId is already reversed');
      }
      final reversalId = await _nextId(txn, 'fee_voucher_reversals');
      final now = DateTime.now().toIso8601String();
      await txn.insert(DatabaseConstants.tableFeeVoucherReversals, {
        'id': reversalId,
        'voucher_id': voucherId,
        'replacement_voucher_id': replacementVoucherId,
        'reversal_no': 'REV-VCH-${reversalId.toString().padLeft(8, '0')}',
        'reason': cleanedReason,
        'reversed_at': now,
        'created_at': now,
      });
      await txn.update(
        DatabaseConstants.tableFeeVouchers,
        {'status': 'reversed'},
        where: 'id = ?',
        whereArgs: [voucherId],
      );
    });
  }

  Future<int?> _insertVoucher(
    DatabaseExecutor txn, {
    required int studentId,
    required int? classId,
    required String? className,
    required int sessionId,
    required String month,
    required String dueDate,
    required String voucherType,
    required List<FeeLedgerLine> lines,
    String? notes,
    bool ignoreDuplicateMonthly = false,
  }) async {
    if (lines.isEmpty) throw ArgumentError('A voucher requires at least one line');
    for (final line in lines) {
      FeeLedgerMath.netLineAmount(
        amountMinor: line.amountMinor,
        discountMinor: line.discountMinor,
      );
      if (!{'charge', 'fine', 'arrears', 'adjustment'}.contains(line.lineType)) {
        throw ArgumentError('Unsupported voucher line type: ${line.lineType}');
      }
    }
    final id = await _nextId(txn, 'fee_vouchers');
    final now = DateTime.now().toIso8601String();
    final result = await txn.insert(
      DatabaseConstants.tableFeeVouchers,
      {
        'id': id,
        'student_id': studentId,
        'class_id': classId,
        'class_name_snapshot': className,
        'session_id': sessionId,
        'voucher_no': 'VCH-${id.toString().padLeft(8, '0')}',
        'voucher_type': voucherType,
        'voucher_month': month,
        'issued_at': now,
        'due_date': dueDate,
        'status': 'issued',
        'notes': notes,
        'created_at': now,
      },
      conflictAlgorithm: ignoreDuplicateMonthly
          ? ConflictAlgorithm.ignore
          : ConflictAlgorithm.abort,
    );
    if (result <= 0) return null;
    for (final line in lines) {
      await txn.insert(DatabaseConstants.tableFeeVoucherLines, {
        'voucher_id': id,
        'fee_head_id': line.feeHeadId,
        'line_type': line.lineType,
        'description': line.description,
        'amount_minor': line.amountMinor,
        'discount_minor': line.discountMinor,
        'created_at': now,
      });
    }
    return id;
  }

  Future<List<FeeAllocationTarget>> _outstandingForStudent(
    DatabaseExecutor txn, {
    required int studentId,
    required int sessionId,
    required String forMonth,
  }) async {
    final rows = await txn.rawQuery('''
      SELECT v.id, v.voucher_month, v.voucher_type,
        COALESCE((
          SELECT SUM(l.amount_minor - l.discount_minor)
          FROM fee_voucher_lines l WHERE l.voucher_id = v.id
        ), 0) AS due_minor,
        COALESCE((
          SELECT SUM(a.amount_minor - COALESCE((
            SELECT SUM(ra.amount_minor)
            FROM fee_receipt_reversal_allocations ra
            WHERE ra.allocation_id = a.id
          ), 0))
          FROM fee_receipt_allocations a
          JOIN fee_receipts r ON r.id = a.receipt_id
          WHERE a.voucher_id = v.id AND r.legacy_voided = 0
        ), 0) AS paid_minor
      FROM fee_vouchers v
      WHERE v.student_id = ? AND v.session_id = ?
        AND v.status <> 'reversed'
        AND (v.voucher_month <= ? OR v.voucher_type = 'opening_balance')
      ''', [studentId, sessionId, forMonth]);
    final targets = <FeeAllocationTarget>[];
    for (final row in rows) {
      final month = row['voucher_month'] as String?;
      if (month == null || !_isMonth(month)) continue;
      final balance = FeeLedgerMath.remainingBalance(
        dueMinor: (row['due_minor'] as num).toInt(),
        paidMinor: (row['paid_minor'] as num).toInt(),
      );
      if (balance > 0) {
        targets.add(
          FeeAllocationTarget(
            voucherId: row['id'] as int,
            month: month,
            balanceMinor: balance,
          ),
        );
      }
    }
    return targets;
  }

  Future<void> _refreshVoucherStatus(
    DatabaseExecutor txn,
    int voucherId,
  ) async {
    final rows = await txn.rawQuery('''
      SELECT
        COALESCE((
          SELECT SUM(l.amount_minor - l.discount_minor)
          FROM fee_voucher_lines l WHERE l.voucher_id = v.id
        ), 0) AS due_minor,
        COALESCE((
          SELECT SUM(a.amount_minor - COALESCE((
            SELECT SUM(ra.amount_minor)
            FROM fee_receipt_reversal_allocations ra
            WHERE ra.allocation_id = a.id
          ), 0))
          FROM fee_receipt_allocations a
          JOIN fee_receipts r ON r.id = a.receipt_id
          WHERE a.voucher_id = v.id AND r.legacy_voided = 0
        ), 0) AS paid_minor
      FROM fee_vouchers v WHERE v.id = ?
      ''', [voucherId]);
    if (rows.isEmpty) throw StateError('Voucher $voucherId was not found');
    final due = (rows.single['due_minor'] as num).toInt();
    final paid = (rows.single['paid_minor'] as num).toInt();
    final status = FeeLedgerMath.remainingBalance(
              dueMinor: due,
              paidMinor: paid,
            ) ==
            0
        ? 'paid'
        : paid > 0
            ? 'partially_paid'
            : 'issued';
    await txn.update(
      DatabaseConstants.tableFeeVouchers,
      {'status': status},
      where: 'id = ? AND status <> ?',
      whereArgs: [voucherId, 'reversed'],
    );
  }

  Future<int?> _voucherForAllocation(
    DatabaseExecutor txn,
    int allocationId,
  ) async {
    final rows = await txn.query(
      DatabaseConstants.tableFeeReceiptAllocations,
      columns: ['voucher_id'],
      where: 'id = ?',
      whereArgs: [allocationId],
      limit: 1,
    );
    return rows.isEmpty ? null : rows.single['voucher_id'] as int?;
  }

  Future<void> _postCashbookReceipt(
    DatabaseExecutor txn, {
    required int receiptId,
    required String date,
    required int amountMinor,
    required String method,
    String? reference,
    String? description,
  }) async {
    final accounts = await txn.query(
      DatabaseConstants.tableCashbookAccounts,
      columns: ['id'],
      where: 'type = ?',
      whereArgs: ['Cash'],
      orderBy: 'id',
      limit: 1,
    );
    final heads = await txn.query(
      DatabaseConstants.tableAccountHeads,
      columns: ['id'],
      where: 'type = ? AND name = ?',
      whereArgs: ['Income', 'School Fees'],
      limit: 1,
    );
    if (accounts.isEmpty || heads.isEmpty) return;
    await _cashbookPostingService.postWithExecutor(
      executor: txn,
      date: date,
      type: 'Income',
      headId: heads.single['id'] as int,
      accountId: accounts.single['id'] as int,
      amount: amountMinor,
      method: method,
      reference: reference,
      description: description ?? 'Student fee receipt',
      sourceModule: 'fee_receipt',
      sourceId: receiptId.toString(),
    );
  }

  Future<int> _nextId(DatabaseExecutor executor, String table) async {
    const allowed = {
      'fee_vouchers',
      'fee_receipts',
      'fee_voucher_reversals',
      'fee_receipt_reversals',
    };
    if (!allowed.contains(table)) throw ArgumentError.value(table, 'table');
    final rows = await executor.rawQuery(
      'SELECT COALESCE(MAX(id), 0) + 1 AS next_id FROM $table',
    );
    return (rows.single['next_id'] as num).toInt();
  }

  Future<Database> _database() async {
    final db = await _dbHelper.database;
    if (db == null) throw StateError('Database unavailable');
    return db;
  }

  static DateTime _requiredDate(String value, String label) {
    final parsed = DateTime.tryParse(value);
    if (parsed == null) throw ArgumentError('$label must be an ISO date');
    return parsed;
  }

  static void _requireMonth(String month) {
    if (!_isMonth(month)) {
      throw ArgumentError.value(month, 'month', 'Expected YYYY-MM');
    }
  }

  static bool _isMonth(String value) {
    if (!RegExp(r'^\d{4}-\d{2}$').hasMatch(value)) return false;
    final month = int.tryParse(value.substring(5));
    return month != null && month >= 1 && month <= 12;
  }
}
