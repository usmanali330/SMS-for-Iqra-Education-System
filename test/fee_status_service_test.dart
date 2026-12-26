import 'package:flutter_test/flutter_test.dart';
import 'package:school_management_system/database/accounting_schema.dart';
import 'package:school_management_system/database/migrations.dart';
import 'package:school_management_system/models/student_model.dart';
import 'package:school_management_system/services/fee_service.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

Future<Database> _openStatusDatabase() async {
  sqfliteFfiInit();
  return databaseFactoryFfi.openDatabase(
    inMemoryDatabasePath,
    options: OpenDatabaseOptions(
      version: 1,
      onCreate: (db, version) async {
        await db.execute(
          'CREATE TABLE students (id INTEGER PRIMARY KEY, fee_status TEXT)',
        );
        await db.execute('''
          CREATE TABLE fees (
            id INTEGER PRIMARY KEY,
            student_id INTEGER,
            amount REAL,
            discount_amount REAL NOT NULL DEFAULT 0,
            due_date TEXT,
            payment_status TEXT
          )
        ''');
        await db.execute('''
          CREATE TABLE payments (
            id INTEGER PRIMARY KEY,
            fee_id INTEGER,
            student_id INTEGER,
            amount REAL,
            is_voided INTEGER NOT NULL DEFAULT 0
          )
        ''');
      },
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('fresh accounting schema creates payment void columns', () async {
    sqfliteFfiInit();
    final db = await databaseFactoryFfi.openDatabase(inMemoryDatabasePath);
    addTearDown(db.close);

    await db.execute('CREATE TABLE students (id INTEGER PRIMARY KEY)');
    await db.execute('CREATE TABLE fees (id INTEGER PRIMARY KEY)');
    await AccountingSchema.createTables(db);

    final columns = await db.rawQuery('PRAGMA table_info(payments)');
    final names = columns.map((row) => row['name']).toSet();
    expect(names, containsAll(['is_voided', 'voided_at', 'void_reason']));
  });

  test('version 25 adds fee-status columns to existing databases', () async {
    final db = await _openStatusDatabase();
    addTearDown(db.close);

    await Migrations.runMigrations(db, 23, 25);

    final paymentColumns = await db.rawQuery('PRAGMA table_info(payments)');
    final feeColumns = await db.rawQuery('PRAGMA table_info(fees)');
    expect(
      paymentColumns.map((row) => row['name']),
      containsAll(['is_voided', 'voided_at', 'void_reason']),
    );
    expect(feeColumns.map((row) => row['name']), contains('discount_amount'));
  });

  test('fee screen and student query statuses match all payment cases', () async {
    final db = await _openStatusDatabase();
    addTearDown(db.close);
    final cases = [
      (name: 'full', amount: 100.0, discount: 0.0, due: '2099-01-01', payments: [100.0], voided: <int>[], expected: 'Paid'),
      (name: 'partial', amount: 100.0, discount: 0.0, due: '2099-01-01', payments: [35.0], voided: <int>[], expected: 'Partial'),
      (name: 'twice', amount: 100.0, discount: 0.0, due: '2099-01-01', payments: [25.0, 75.0], voided: <int>[], expected: 'Paid'),
      (name: 'overpay', amount: 100.0, discount: 0.0, due: '2099-01-01', payments: [120.0], voided: <int>[], expected: 'Paid'),
      (name: 'voided', amount: 100.0, discount: 0.0, due: '2099-01-01', payments: [100.0, 25.0], voided: [0], expected: 'Partial'),
      (name: 'discount', amount: 100.0, discount: 20.0, due: '2099-01-01', payments: [80.0], voided: <int>[], expected: 'Paid'),
      (name: 'no payments', amount: 100.0, discount: 0.0, due: '2099-01-01', payments: <double>[], voided: <int>[], expected: 'Pending'),
      (name: 'overdue', amount: 100.0, discount: 0.0, due: '2000-01-01', payments: <double>[], voided: <int>[], expected: 'Overdue'),
    ];
    final students = <StudentModel>[];
    final feeIds = <int>[];
    final service = FeeService();

    for (var index = 0; index < cases.length; index++) {
      final item = cases[index];
      final studentId = index + 1;
      final feeId = index + 1;
      await db.insert('students', {'id': studentId});
      await db.insert('fees', {
        'id': feeId,
        'student_id': studentId,
        'amount': item.amount,
        'discount_amount': item.discount,
        'due_date': item.due,
      });
      for (var paymentIndex = 0; paymentIndex < item.payments.length; paymentIndex++) {
        await db.insert('payments', {
          'fee_id': feeId,
          'student_id': studentId,
          'amount': item.payments[paymentIndex],
          'is_voided': item.voided.contains(paymentIndex) ? 1 : 0,
        });
      }
      students.add(StudentModel(id: studentId, firstName: item.name));
      feeIds.add(feeId);
    }

    final feeStatuses = await service.statusesForFees(feeIds, executor: db);
    final studentStatuses = await service.studentStatuses(
      students.map((student) => student.id!),
      executor: db,
    );
    for (var index = 0; index < cases.length; index++) {
      final item = cases[index];
      expect(feeStatuses[feeIds[index]]?.status, item.expected, reason: item.name);
      expect(studentStatuses[index + 1], item.expected, reason: item.name);
      expect(
        studentStatuses[index + 1],
        feeStatuses[feeIds[index]]?.status,
        reason: '${item.name}: Fee and Student status differ',
      );
    }
  });
}