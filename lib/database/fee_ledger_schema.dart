import 'package:sqflite/sqflite.dart';

class FeeLedgerSchema {
  static const _heads = <Map<String, String>>[
    {'code': 'MONTHLY_FEE', 'name': 'Monthly Fee'},
    {'code': 'ADMISSION_FEE', 'name': 'Admission Fee'},
    {'code': 'EXAM_FEE', 'name': 'Exam Fee'},
    {'code': 'TRANSPORT', 'name': 'Transport'},
    {'code': 'COPIES', 'name': 'Copies'},
    {'code': 'OTHERS', 'name': 'Others'},
    {'code': 'FINE', 'name': 'Fine'},
  ];

  static Future<void> createTables(DatabaseExecutor db) async {
    const statements = [
      '''
      CREATE TABLE IF NOT EXISTS fee_sessions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL UNIQUE,
        starts_on TEXT,
        ends_on TEXT,
        is_current INTEGER NOT NULL DEFAULT 0 CHECK (is_current IN (0, 1)),
        created_at TEXT NOT NULL
      )
      ''',
      '''
      CREATE TABLE IF NOT EXISTS fee_heads (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        code TEXT NOT NULL UNIQUE,
        name TEXT NOT NULL,
        is_active INTEGER NOT NULL DEFAULT 1 CHECK (is_active IN (0, 1)),
        created_at TEXT NOT NULL
      )
      ''',
      '''
      CREATE TABLE IF NOT EXISTS fee_structures (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        class_id INTEGER NOT NULL,
        session_id INTEGER NOT NULL,
        name TEXT NOT NULL,
        is_active INTEGER NOT NULL DEFAULT 1 CHECK (is_active IN (0, 1)),
        created_at TEXT NOT NULL,
        UNIQUE (class_id, session_id),
        FOREIGN KEY (class_id) REFERENCES classes(id) ON DELETE RESTRICT,
        FOREIGN KEY (session_id) REFERENCES fee_sessions(id) ON DELETE RESTRICT
      )
      ''',
      '''
      CREATE TABLE IF NOT EXISTS fee_structure_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        structure_id INTEGER NOT NULL,
        fee_head_id INTEGER NOT NULL,
        amount_minor INTEGER NOT NULL CHECK (amount_minor >= 0),
        discount_minor INTEGER NOT NULL DEFAULT 0
          CHECK (discount_minor >= 0 AND discount_minor <= amount_minor),
        UNIQUE (structure_id, fee_head_id),
        FOREIGN KEY (structure_id) REFERENCES fee_structures(id) ON DELETE CASCADE,
        FOREIGN KEY (fee_head_id) REFERENCES fee_heads(id) ON DELETE RESTRICT
      )
      ''',
      '''
      CREATE TABLE IF NOT EXISTS student_fee_overrides (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        student_id INTEGER NOT NULL,
        session_id INTEGER NOT NULL,
        fee_head_id INTEGER NOT NULL,
        amount_minor INTEGER CHECK (amount_minor IS NULL OR amount_minor >= 0),
        discount_minor INTEGER NOT NULL DEFAULT 0 CHECK (discount_minor >= 0),
        valid_from_month TEXT NOT NULL,
        valid_to_month TEXT,
        UNIQUE (student_id, session_id, fee_head_id, valid_from_month),
        FOREIGN KEY (student_id) REFERENCES students(id) ON DELETE RESTRICT,
        FOREIGN KEY (session_id) REFERENCES fee_sessions(id) ON DELETE RESTRICT,
        FOREIGN KEY (fee_head_id) REFERENCES fee_heads(id) ON DELETE RESTRICT
      )
      ''',
      '''
      CREATE TABLE IF NOT EXISTS fee_vouchers (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        student_id INTEGER NOT NULL,
        class_id INTEGER,
        class_name_snapshot TEXT,
        session_id INTEGER,
        voucher_no TEXT NOT NULL UNIQUE,
        voucher_type TEXT NOT NULL
          CHECK (voucher_type IN ('monthly', 'one_off', 'opening_balance', 'legacy')),
        voucher_month TEXT,
        issued_at TEXT,
        due_date TEXT,
        status TEXT NOT NULL DEFAULT 'draft'
          CHECK (status IN ('draft', 'issued', 'partially_paid', 'paid', 'reversed')),
        notes TEXT,
        source_key TEXT,
        created_at TEXT NOT NULL,
        FOREIGN KEY (student_id) REFERENCES students(id) ON DELETE RESTRICT,
        FOREIGN KEY (class_id) REFERENCES classes(id) ON DELETE SET NULL,
        FOREIGN KEY (session_id) REFERENCES fee_sessions(id) ON DELETE RESTRICT
      )
      ''',
      '''
      CREATE TABLE IF NOT EXISTS fee_voucher_lines (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        voucher_id INTEGER NOT NULL,
        fee_head_id INTEGER NOT NULL,
        line_type TEXT NOT NULL
          CHECK (line_type IN ('charge', 'fine', 'arrears', 'adjustment')),
        description TEXT,
        amount_minor INTEGER NOT NULL CHECK (amount_minor >= 0),
        discount_minor INTEGER NOT NULL DEFAULT 0
          CHECK (discount_minor >= 0 AND discount_minor <= amount_minor),
        created_at TEXT NOT NULL,
        FOREIGN KEY (voucher_id) REFERENCES fee_vouchers(id) ON DELETE RESTRICT,
        FOREIGN KEY (fee_head_id) REFERENCES fee_heads(id) ON DELETE RESTRICT
      )
      ''',
      '''
      CREATE TABLE IF NOT EXISTS fee_receipts (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        student_id INTEGER NOT NULL,
        session_id INTEGER,
        receipt_no TEXT NOT NULL UNIQUE,
        source_receipt_no TEXT,
        payment_date TEXT,
        for_month TEXT,
        amount_minor INTEGER NOT NULL CHECK (amount_minor > 0),
        payment_method TEXT NOT NULL DEFAULT 'Unknown',
        reference TEXT,
        remarks TEXT,
        received_by TEXT,
        legacy_voided INTEGER NOT NULL DEFAULT 0 CHECK (legacy_voided IN (0, 1)),
        source_key TEXT,
        created_at TEXT NOT NULL,
        FOREIGN KEY (student_id) REFERENCES students(id) ON DELETE RESTRICT,
        FOREIGN KEY (session_id) REFERENCES fee_sessions(id) ON DELETE RESTRICT
      )
      ''',
      '''
      CREATE TABLE IF NOT EXISTS fee_receipt_allocations (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        receipt_id INTEGER NOT NULL,
        voucher_id INTEGER,
        allocation_type TEXT NOT NULL
          CHECK (allocation_type IN ('voucher', 'advance', 'unallocated_legacy')),
        amount_minor INTEGER NOT NULL CHECK (amount_minor > 0),
        created_at TEXT NOT NULL,
        CHECK (
          (allocation_type = 'voucher' AND voucher_id IS NOT NULL) OR
          (allocation_type IN ('advance', 'unallocated_legacy') AND voucher_id IS NULL)
        ),
        FOREIGN KEY (receipt_id) REFERENCES fee_receipts(id) ON DELETE RESTRICT,
        FOREIGN KEY (voucher_id) REFERENCES fee_vouchers(id) ON DELETE RESTRICT
      )
      ''',
      '''
      CREATE TABLE IF NOT EXISTS fee_voucher_reversals (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        voucher_id INTEGER NOT NULL UNIQUE,
        replacement_voucher_id INTEGER UNIQUE,
        reversal_no TEXT NOT NULL UNIQUE,
        reason TEXT NOT NULL CHECK (length(trim(reason)) > 0),
        reversed_at TEXT NOT NULL,
        created_at TEXT NOT NULL,
        FOREIGN KEY (voucher_id) REFERENCES fee_vouchers(id) ON DELETE RESTRICT,
        FOREIGN KEY (replacement_voucher_id) REFERENCES fee_vouchers(id) ON DELETE RESTRICT
      )
      ''',
      '''
      CREATE TABLE IF NOT EXISTS fee_receipt_reversals (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        receipt_id INTEGER NOT NULL,
        reversal_no TEXT NOT NULL UNIQUE,
        amount_minor INTEGER NOT NULL CHECK (amount_minor > 0),
        reason TEXT NOT NULL CHECK (length(trim(reason)) > 0),
        reversed_at TEXT NOT NULL,
        created_at TEXT NOT NULL,
        FOREIGN KEY (receipt_id) REFERENCES fee_receipts(id) ON DELETE RESTRICT
      )
      ''',
      '''
      CREATE TABLE IF NOT EXISTS fee_receipt_reversal_allocations (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        reversal_id INTEGER NOT NULL,
        allocation_id INTEGER NOT NULL,
        amount_minor INTEGER NOT NULL CHECK (amount_minor > 0),
        UNIQUE (reversal_id, allocation_id),
        FOREIGN KEY (reversal_id) REFERENCES fee_receipt_reversals(id) ON DELETE RESTRICT,
        FOREIGN KEY (allocation_id) REFERENCES fee_receipt_allocations(id) ON DELETE RESTRICT
      )
      ''',
    ];
    for (final statement in statements) {
      await db.execute(statement);
    }

    const indexes = [
      'CREATE UNIQUE INDEX IF NOT EXISTS uq_fee_session_current '
          'ON fee_sessions(is_current) WHERE is_current = 1',
      'CREATE INDEX IF NOT EXISTS idx_fee_structures_session_class '
          'ON fee_structures(session_id, class_id)',
      'CREATE INDEX IF NOT EXISTS idx_fee_structure_items_structure '
          'ON fee_structure_items(structure_id)',
      'CREATE INDEX IF NOT EXISTS idx_student_fee_overrides_lookup '
          'ON student_fee_overrides(student_id, session_id, valid_from_month)',
      'CREATE INDEX IF NOT EXISTS idx_fee_vouchers_student_session_month '
          'ON fee_vouchers(student_id, session_id, voucher_month)',
      'CREATE INDEX IF NOT EXISTS idx_fee_vouchers_session_month_class_status '
          'ON fee_vouchers(session_id, voucher_month, class_id, status)',
      'CREATE UNIQUE INDEX IF NOT EXISTS uq_fee_monthly_voucher '
          'ON fee_vouchers(student_id, session_id, voucher_month) '
          "WHERE voucher_type = 'monthly' AND session_id IS NOT NULL "
          "AND voucher_month IS NOT NULL AND status <> 'reversed'",
      'CREATE UNIQUE INDEX IF NOT EXISTS uq_fee_voucher_source_key '
          'ON fee_vouchers(source_key) WHERE source_key IS NOT NULL',
      'CREATE INDEX IF NOT EXISTS idx_fee_voucher_lines_voucher '
          'ON fee_voucher_lines(voucher_id)',
      'CREATE INDEX IF NOT EXISTS idx_fee_voucher_lines_head '
          'ON fee_voucher_lines(fee_head_id)',
      'CREATE INDEX IF NOT EXISTS idx_fee_receipts_student_date '
          'ON fee_receipts(student_id, payment_date)',
      'CREATE INDEX IF NOT EXISTS idx_fee_receipts_session_month '
          'ON fee_receipts(session_id, for_month)',
      'CREATE UNIQUE INDEX IF NOT EXISTS uq_fee_receipt_source_key '
          'ON fee_receipts(source_key) WHERE source_key IS NOT NULL',
      'CREATE INDEX IF NOT EXISTS idx_fee_allocations_receipt '
          'ON fee_receipt_allocations(receipt_id)',
      'CREATE INDEX IF NOT EXISTS idx_fee_allocations_voucher '
          'ON fee_receipt_allocations(voucher_id)',
      'CREATE INDEX IF NOT EXISTS idx_fee_receipt_reversals_receipt '
          'ON fee_receipt_reversals(receipt_id)',
      'CREATE INDEX IF NOT EXISTS idx_fee_reversal_allocations_allocation '
          'ON fee_receipt_reversal_allocations(allocation_id)',
    ];
    for (final statement in indexes) {
      await db.execute(statement);
    }

    await db.execute('''
      CREATE TRIGGER IF NOT EXISTS trg_fee_voucher_lines_no_insert_paid
      BEFORE INSERT ON fee_voucher_lines
      WHEN (SELECT status FROM fee_vouchers WHERE id = NEW.voucher_id)
           IN ('paid', 'reversed')
      BEGIN
        SELECT RAISE(ABORT, 'Paid or reversed voucher lines cannot be changed');
      END
      ''');
    await db.execute('''
      CREATE TRIGGER IF NOT EXISTS trg_fee_voucher_lines_no_update_paid
      BEFORE UPDATE ON fee_voucher_lines
      WHEN (SELECT status FROM fee_vouchers WHERE id = OLD.voucher_id)
           IN ('paid', 'reversed')
      BEGIN
        SELECT RAISE(ABORT, 'Paid or reversed voucher lines cannot be changed');
      END
      ''');
    await db.execute('''
      CREATE TRIGGER IF NOT EXISTS trg_fee_voucher_lines_no_delete_paid
      BEFORE DELETE ON fee_voucher_lines
      WHEN (SELECT status FROM fee_vouchers WHERE id = OLD.voucher_id)
           IN ('paid', 'reversed')
      BEGIN
        SELECT RAISE(ABORT, 'Paid or reversed voucher lines cannot be changed');
      END
      ''');

    final now = DateTime.now().toIso8601String();
    for (final head in _heads) {
      await db.insert(
        'fee_heads',
        {
          'code': head['code'],
          'name': head['name'],
          'created_at': now,
        },
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    }
  }

  static Future<void> migrate(DatabaseExecutor db) async {
    await createTables(db);
    await _validateLegacyAmounts(db);

    final now = DateTime.now().toIso8601String();
    final feeRows = await db.rawQuery('''
      SELECT f.*, s.class_id, c.class_name
      FROM fees f
      LEFT JOIN students s ON s.id = f.student_id
      LEFT JOIN classes c ON c.id = s.class_id
      ORDER BY f.id
      ''');
    final vouchersByLegacyFee = <int, int>{};
    final dueByLegacyFee = <int, int>{};
    for (final row in feeRows) {
      final feeId = row['id'] as int;
      final studentId = row['student_id'] as int;
      final amountMinor = _toMinor(row['amount'], 'fees.amount', feeId);
      final discountMinor = _toMinor(
        row['discount_amount'] ?? 0,
        'fees.discount_amount',
        feeId,
      );
      final rawType = (row['fee_type'] as String?)?.trim();
      final headId = await _ensureLegacyHead(
        db,
        rawType == null || rawType.isEmpty ? 'Unclassified legacy fee' : rawType,
        now,
      );
      final voucherId = await db.insert('fee_vouchers', {
        'student_id': studentId,
        'class_id': row['class_id'],
        'class_name_snapshot': row['class_name'],
        'voucher_no': 'LEGACY-FEE-$feeId',
        'voucher_type': 'legacy',
        'voucher_month': row['voucher_month'],
        'issued_at': null,
        'due_date': row['due_date'],
        'status': 'issued',
        'notes': 'Migrated from fees row $feeId',
        'source_key': 'legacy:fee:$feeId',
        'created_at': now,
      });
      await db.insert('fee_voucher_lines', {
        'voucher_id': voucherId,
        'fee_head_id': headId,
        'line_type': 'charge',
        'description': rawType,
        'amount_minor': amountMinor,
        'discount_minor': discountMinor,
        'created_at': now,
      });
      vouchersByLegacyFee[feeId] = voucherId;
      dueByLegacyFee[feeId] = amountMinor - discountMinor;
    }

    final paymentRows = await db.rawQuery(
      'SELECT * FROM payments ORDER BY payment_date, id',
    );
    final paidByLegacyFee = <int, int>{};
    for (final row in paymentRows) {
      final paymentId = row['id'] as int;
      final studentId = row['student_id'] as int;
      final amountMinor = _toMinor(row['amount'], 'payments.amount', paymentId);
      final isVoided = (row['is_voided'] as num?)?.toInt() == 1;
      final feeId = row['fee_id'] as int?;
      final paymentMethod = (row['payment_method'] as String?)?.trim();
      final receiptId = await db.insert('fee_receipts', {
        'student_id': studentId,
        'receipt_no': 'LEGACY-PAYMENT-$paymentId',
        'payment_date': row['payment_date'],
        'amount_minor': amountMinor,
        'payment_method':
            paymentMethod == null || paymentMethod.isEmpty
                ? 'Unknown'
                : paymentMethod,
        'reference': row['reference'],
        'remarks': row['remarks'],
        'received_by': row['received_by'],
        'legacy_voided': isVoided ? 1 : 0,
        'source_key': 'legacy:payment:$paymentId',
        'created_at': now,
      });

      final voucherId = feeId == null ? null : vouchersByLegacyFee[feeId];
      var appliedMinor = 0;
      if (feeId != null && voucherId != null) {
        if (isVoided) {
          appliedMinor = amountMinor;
        } else {
          final outstanding = (dueByLegacyFee[feeId]! -
                  (paidByLegacyFee[feeId] ?? 0))
              .clamp(0, amountMinor)
              .toInt();
          appliedMinor = outstanding;
          paidByLegacyFee[feeId] = (paidByLegacyFee[feeId] ?? 0) + outstanding;
        }
        if (appliedMinor > 0) {
          await db.insert('fee_receipt_allocations', {
            'receipt_id': receiptId,
            'voucher_id': voucherId,
            'allocation_type': 'voucher',
            'amount_minor': appliedMinor,
            'created_at': now,
          });
        }
      }
      final unallocatedMinor = amountMinor - appliedMinor;
      if (unallocatedMinor > 0) {
        await db.insert('fee_receipt_allocations', {
          'receipt_id': receiptId,
          'voucher_id': null,
          'allocation_type': feeId == null || voucherId == null
              ? 'unallocated_legacy'
              : 'advance',
          'amount_minor': unallocatedMinor,
          'created_at': now,
        });
      }
      if (amountMinor == 0) {
        throw StateError('Legacy payment $paymentId has no positive amount');
      }
    }

    await db.execute('''
      UPDATE fee_vouchers
      SET status = CASE
        WHEN COALESCE((
          SELECT SUM(l.amount_minor - l.discount_minor)
          FROM fee_voucher_lines l
          WHERE l.voucher_id = fee_vouchers.id
        ), 0) <= COALESCE((
          SELECT SUM(a.amount_minor)
          FROM fee_receipt_allocations a
          JOIN fee_receipts r ON r.id = a.receipt_id
          WHERE a.voucher_id = fee_vouchers.id AND r.legacy_voided = 0
        ), 0) THEN 'paid'
        WHEN COALESCE((
          SELECT SUM(a.amount_minor)
          FROM fee_receipt_allocations a
          JOIN fee_receipts r ON r.id = a.receipt_id
          WHERE a.voucher_id = fee_vouchers.id AND r.legacy_voided = 0
        ), 0) > 0 THEN 'partially_paid'
        ELSE 'issued'
      END
      WHERE voucher_type = 'legacy'
      ''');
  }

  static Future<void> _validateLegacyAmounts(DatabaseExecutor db) async {
    final invalidFees = await db.rawQuery('''
      SELECT id FROM fees
      WHERE student_id IS NULL OR amount IS NULL
         OR amount < 0 OR COALESCE(discount_amount, 0) < 0
         OR COALESCE(discount_amount, 0) > amount
      ''');
    final invalidPayments = await db.rawQuery('''
      SELECT id FROM payments
      WHERE student_id IS NULL OR amount IS NULL OR amount <= 0
      ''');
    final feeRows = await db.rawQuery(
      'SELECT id, amount, discount_amount FROM fees',
    );
    final paymentRows = await db.rawQuery('SELECT id, amount FROM payments');
    final subPaisaFees = <int>[];
    final subPaisaPayments = <int>[];
    for (final row in feeRows) {
      final id = row['id'] as int;
      if (!_isPaisaAmount(row['amount']) ||
          !_isPaisaAmount(row['discount_amount'] ?? 0)) {
        subPaisaFees.add(id);
      }
    }
    for (final row in paymentRows) {
      if (!_isPaisaAmount(row['amount'])) {
        subPaisaPayments.add(row['id'] as int);
      }
    }
    if (invalidFees.isNotEmpty ||
        invalidPayments.isNotEmpty ||
        subPaisaFees.isNotEmpty ||
        subPaisaPayments.isNotEmpty) {
      throw StateError(
        'Fee migration validation failed. Invalid fee rows: '
        '${invalidFees.map((row) => row['id']).join(', ')}; '
        'invalid payment rows: ${invalidPayments.map((row) => row['id']).join(', ')}; '
        'sub-paisa fee rows: ${subPaisaFees.join(', ')}; '
        'sub-paisa payment rows: ${subPaisaPayments.join(', ')}. '
        'Correct the listed values before upgrading; the legacy tables are unchanged.',
      );
    }
  }

  static bool _isPaisaAmount(Object? value) {
    if (value is! num) return false;
    final scaled = value.toDouble() * 100;
    return (scaled - scaled.round()).abs() <= 0.000001;
  }

  static int _toMinor(Object? value, String field, int rowId) {
    if (!_isPaisaAmount(value)) {
      throw StateError('Cannot convert $field for legacy row $rowId to paisa');
    }
    return ((value as num).toDouble() * 100).round();
  }

  static Future<int> _ensureLegacyHead(
    DatabaseExecutor db,
    String name,
    String now,
  ) async {
    final existing = await db.query(
      'fee_heads',
      columns: ['id'],
      where: 'lower(name) = lower(?)',
      whereArgs: [name],
      limit: 1,
    );
    if (existing.isNotEmpty) return existing.first['id'] as int;

    var code = name
        .toUpperCase()
        .replaceAll(RegExp(r'[^A-Z0-9]+'), '_')
        .replaceAll(RegExp(r'^_+|_+$'), '');
    if (code.isEmpty) code = 'LEGACY_FEE';
    var suffix = 1;
    var candidate = code;
    while (true) {
      final collision = await db.query(
        'fee_heads',
        columns: ['id'],
        where: 'code = ?',
        whereArgs: [candidate],
        limit: 1,
      );
      if (collision.isEmpty) break;
      candidate = '${code}_${suffix++}';
    }
    return db.insert('fee_heads', {
      'code': candidate,
      'name': name,
      'created_at': now,
    });
  }
}
