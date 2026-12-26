import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:school_management_system/database/fee_ledger_schema.dart';
import 'package:school_management_system/database/migrations.dart';

Future<Database> _openLegacyFeeDatabase() async {
  sqfliteFfiInit();
  return databaseFactoryFfi.openDatabase(
    inMemoryDatabasePath,
    options: OpenDatabaseOptions(
      version: 27,
      onCreate: (db, version) async {
        await db.execute(
          'CREATE TABLE classes(id INTEGER PRIMARY KEY, class_name TEXT)',
        );
        await db.execute(
          'CREATE TABLE students('
          'id INTEGER PRIMARY KEY, admission_no TEXT, class_id INTEGER)',
        );
        await db.execute('''
          CREATE TABLE fees(
            id INTEGER PRIMARY KEY,
            student_id INTEGER,
            fee_type TEXT,
            amount REAL,
            due_date TEXT,
            payment_date TEXT,
            payment_status TEXT,
            discount_amount REAL DEFAULT 0,
            voucher_month TEXT
          )
          ''');
        await db.execute('''
          CREATE TABLE payments(
            id INTEGER PRIMARY KEY,
            fee_id INTEGER,
            student_id INTEGER NOT NULL,
            amount REAL NOT NULL,
            payment_method TEXT,
            reference TEXT,
            remarks TEXT,
            received_by TEXT,
            payment_date TEXT,
            created_at TEXT,
            is_voided INTEGER NOT NULL DEFAULT 0,
            voided_at TEXT,
            void_reason TEXT
          )
          ''');
      },
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('version 28 migrates legacy fees and payments without dropping rows', () async {
    final db = await _openLegacyFeeDatabase();
    addTearDown(db.close);
    await db.insert('classes', {'id': 2, 'class_name': 'Grade 2'});
    await db.insert('students', {
      'id': 10,
      'admission_no': '0010',
      'class_id': 2,
    });
    await db.insert('fees', {
      'id': 31,
      'student_id': 10,
      'fee_type': 'Monthly Fee',
      'amount': 1000.25,
      'discount_amount': 50.25,
      'due_date': '2026-04-10',
      'voucher_month': '2026-04',
    });
    await db.insert('payments', {
      'id': 41,
      'fee_id': 31,
      'student_id': 10,
      'amount': 300.00,
      'payment_date': '2026-04-09',
    });

    await Migrations.runMigrations(db, 27, 28);

    expect(await db.query('fees'), hasLength(1));
    expect(await db.query('payments'), hasLength(1));
    final voucher = (await db.query('fee_vouchers')).single;
    expect(voucher['voucher_no'], 'LEGACY-FEE-31');
    expect(voucher['voucher_type'], 'legacy');
    expect(voucher['voucher_month'], '2026-04');
    expect(voucher['class_name_snapshot'], 'Grade 2');
    expect(voucher['status'], 'partially_paid');
    final line = (await db.query('fee_voucher_lines')).single;
    expect(line['amount_minor'], 100025);
    expect(line['discount_minor'], 5025);
    final receipt = (await db.query('fee_receipts')).single;
    expect(receipt['receipt_no'], 'LEGACY-PAYMENT-41');
    expect(receipt['payment_method'], 'Unknown');
    final allocation = (await db.query('fee_receipt_allocations')).single;
    expect(allocation['voucher_id'], voucher['id']);
    expect(allocation['amount_minor'], 30000);
  });

  test('version 28 rejects sub-paisa data without changing legacy rows', () async {
    final db = await _openLegacyFeeDatabase();
    addTearDown(db.close);
    await db.insert('students', {'id': 1, 'admission_no': 'A1'});
    await db.insert('fees', {
      'id': 1,
      'student_id': 1,
      'fee_type': 'Monthly Fee',
      'amount': 100.001,
      'discount_amount': 0,
    });

    await expectLater(
      Migrations.runMigrations(db, 27, 28),
      throwsA(isA<StateError>()),
    );
    expect(await db.query('fees'), hasLength(1));
    expect(await db.query('fee_vouchers'), isEmpty);
  });

  test('fresh schema creates fee tables and blocks paid voucher line edits', () async {
    final db = await _openLegacyFeeDatabase();
    addTearDown(db.close);
    await FeeLedgerSchema.createTables(db);
    await db.insert('students', {'id': 1, 'admission_no': 'A1'});
    final headId = (await db.query(
      'fee_heads',
      columns: ['id'],
      where: 'code = ?',
      whereArgs: ['MONTHLY_FEE'],
    )).single['id'] as int;
    final voucherId = await db.insert('fee_vouchers', {
      'student_id': 1,
      'voucher_no': 'V-1',
      'voucher_type': 'monthly',
      'voucher_month': '2026-04',
      'issued_at': '2026-04-01',
      'status': 'paid',
      'created_at': '2026-04-01',
    });

    await expectLater(
      db.insert('fee_voucher_lines', {
        'voucher_id': voucherId,
        'fee_head_id': headId,
        'line_type': 'charge',
        'amount_minor': 10000,
        'discount_minor': 0,
        'created_at': '2026-04-01',
      }),
      throwsA(isA<DatabaseException>()),
    );
  });
}
