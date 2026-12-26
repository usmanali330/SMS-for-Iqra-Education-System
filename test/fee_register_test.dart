import 'package:flutter_test/flutter_test.dart';
import 'package:school_management_system/database/fee_register_schema.dart';
import 'package:school_management_system/database/migrations.dart';
import 'package:school_management_system/repositories/fee_register_repository.dart';
import 'package:school_management_system/services/fee_register_math.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// The workbook's two example students, Bills and Payments rows.
const months = [
  '2026-04',
  '2026-05',
  '2026-06',
  '2026-07',
  '2026-08',
  '2026-09',
  '2026-10',
];

final ajwa = FeeAccount(
  bills: [
    for (final m in months)
      BillEntry(
        month: m,
        heads: FeeHeads(
          monthly: 1400,
          admission: m == '2026-04' ? 2000 : 0,
          copies: m == '2026-04' ? 450 : 0,
          exam: m == '2026-09' ? 300 : 0,
        ),
      ),
    const BillEntry(month: '2026-11', heads: FeeHeads(monthly: 1400)),
  ],
  payments: const [
    PaymentEntry(month: '2026-04', amount: 3850),
    PaymentEntry(month: '2026-05', amount: 1400),
    PaymentEntry(month: '2026-06', amount: 1400),
    PaymentEntry(month: '2026-08', amount: 1400),
    PaymentEntry(month: '2026-09', amount: 1000),
    PaymentEntry(month: '2026-10', amount: 1400),
  ],
);

void main() {
  test('fee card matches the sample card for Ajwa Gulalai', () {
    final card = ajwa.card('2026-11');

    expect(card.currentTotal, 1400);
    expect(card.previousArrears, 2100);
    expect(card.totalDues, 3500);
    expect(card.totalPaid, 0);
    expect(card.remaining, 3500);
    expect(card.status, 'UNPAID');
    expect(card.rows.map((r) => r?.dues).take(8), [
      3850,
      1400,
      1400,
      1400,
      1400,
      1700,
      1400,
      1400,
    ]);
    expect(card.rows.map((r) => r?.balance).take(8), [
      0,
      0,
      0,
      1400,
      1400,
      2100,
      2100,
      3500,
    ]);
    expect(card.rows.map((r) => r?.status).take(8), [
      'Paid',
      'Paid',
      'Paid',
      'Unpaid',
      'Paid',
      'Partial',
      'Paid',
      'Unpaid',
    ]);
    expect(card.rows.skip(8), everyElement(isNull));
    expect(
      [card.sessionDues, card.sessionPaid, card.sessionBalance],
      [13950, 10450, 3500],
    );
  });

  test('earlier sessions become arrears on the next session card', () {
    final card = ajwa.card('2027-04');
    expect(card.sessionYear, 2027);
    expect(card.previousArrears, 3500);
    expect(card.rows.first!.balance, 3500);
    expect(sessionYearOf('2027-03', 4), 2026);
    expect(
      ajwa
          .lifetime(firstYear: 2026, today: DateTime(2026, 12))
          .single
          .closingBalance,
      3500,
    );
  });

  test('unpaid months are settled oldest first', () {
    expect(ajwa.unpaid().map((u) => (u.month, u.due)), [
      ('2026-09', 700),
      ('2026-10', 1400),
      ('2026-11', 1400),
    ]);
  });

  group('repository', () {
    late Database db;
    late FeeRegisterRepository repository;

    setUpAll(sqfliteFfiInit);

    setUp(() async {
      db = await databaseFactoryFfi.openDatabase(inMemoryDatabasePath);
      for (final sql in [
        'CREATE TABLE students (id INTEGER PRIMARY KEY, admission_no TEXT, '
            'first_name TEXT, last_name TEXT, father_name TEXT, class_id INTEGER, '
            'admission_date TEXT, status INTEGER DEFAULT 1, father_mobile TEXT, '
            'mobile_no TEXT, student_phone TEXT)',
        'CREATE TABLE classes (id INTEGER PRIMARY KEY, class_name TEXT, section TEXT)',
        'CREATE TABLE fees (id INTEGER PRIMARY KEY, student_id INTEGER, '
            'amount REAL, discount_amount REAL)',
        'CREATE TABLE payments (id INTEGER PRIMARY KEY, fee_id INTEGER, '
            'amount REAL, is_voided INTEGER)',
        'CREATE TABLE cashbook_accounts (id INTEGER PRIMARY KEY, type TEXT)',
        'CREATE TABLE account_heads (id INTEGER PRIMARY KEY, type TEXT, name TEXT)',
        'CREATE TABLE cashbook_entries (id INTEGER PRIMARY KEY, entry_date TEXT, '
            'voucher_no TEXT, entry_type TEXT, head_id INTEGER, account_id INTEGER, '
            'amount INTEGER, method TEXT, reference TEXT, description TEXT, '
            'source_module TEXT, source_id TEXT, created_at TEXT, '
            'void_reason TEXT, voided_at TEXT)',
        "INSERT INTO cashbook_accounts VALUES (1, 'Cash')",
        "INSERT INTO account_heads VALUES (1, 'Income', 'School Fees')",
        "INSERT INTO classes VALUES (1, 'Class 1', 'A')",
        'INSERT INTO students (id, admission_no, first_name, class_id) '
            "VALUES (1, '1001', 'Ajwa', 1), (2, '1002', 'Hamza', 1)",
        'INSERT INTO fees VALUES (1, 2, 3500, 0)',
        'INSERT INTO payments VALUES (1, 1, 500, 0), (2, 1, 900, 1)',
      ]) {
        await db.execute(sql);
      }
      await Migrations.runMigrations(db, 28, 29);
      repository = FeeRegisterRepository(database: () async => db);
    });

    tearDown(() => db.close());

    test('old unpaid fees become the opening balance', () async {
      final students = await repository.students();
      expect(students.map((s) => s.openingBalance), [0, 3000]);
    });

    test('class fee reaches active students and keeps other details', () async {
      await db.execute(
        'INSERT INTO students (id, admission_no, first_name, class_id, status) '
        "VALUES (3, '1003', 'Left', 1, 0)",
      );
      Future<int> set(int fee, {bool onlyMissing = false}) =>
          repository.setClassMonthlyFee(
            className: 'Class 1',
            monthlyFee: fee,
            onlyMissing: onlyMissing,
          );
      Future<List<int>> fees() async => [
        for (final s in await repository.students()) s.monthlyFee,
      ];

      expect(await set(1400), 2);
      expect(await fees(), [1400, 1400, 0]);
      expect((await repository.students())[1].openingBalance, 3000);
      expect(await set(1500, onlyMissing: true), 0);
      expect(await set(1500), 2);
      expect(await fees(), [1500, 1500, 0]);
    });

    test('a month is billed once and keeps extra charges', () async {
      await repository.saveStudentFee(
        studentId: 2,
        monthlyFee: 1400,
        transportFee: 500,
        discount: 200,
        openingBalance: 3000,
      );
      await repository.saveStudentFee(
        studentId: 1,
        monthlyFee: 1400,
        transportFee: 0,
        discount: 0,
        openingBalance: 0,
      );
      await repository.saveBill(
        studentId: 2,
        month: '2026-04',
        billDate: '2026-04-01',
        heads: const FeeHeads(exam: 300),
      );

      Future<int> add() =>
          repository.addMonthlyBills(month: '2026-04', billDate: '2026-04-01');
      expect(await add(), 2);
      expect(await add(), 0);

      final hamza = (await repository.accounts([2]))[2]!;
      expect(hamza.headsFor('2026-04').total, 2000);
      expect(hamza.balance, 5000);
    });

    test('payments post to the cashbook and are voided, not deleted', () async {
      Future<int> pay(String receipt) => repository.addPayment(
        studentId: 2,
        paymentDate: '2026-04-07',
        receiptNo: receipt,
        forMonth: '2026-04',
        amount: 1000,
      );
      final id = await pay('14901');
      await expectLater(pay('14901'), throwsArgumentError);
      expect(await repository.nextReceiptNo(), '14902');
      expect((await db.query('cashbook_entries')).single['amount'], 100000);
      expect((await repository.studentStatuses([2]))[2], 'Partial');

      await repository.voidPayment(id, 'wrong student');
      expect(await repository.totalCollected(), 0);
      expect((await repository.payments()).single.voided, isTrue);
      expect(
        (await db.query('cashbook_entries')).single['void_reason'],
        'wrong student',
      );
    });

    test('withdrawal arrears use the register balance', () async {
      final rows = await db.rawQuery(
        'SELECT ${FeeRegisterSchema.balanceSql('s.id')} AS due '
        'FROM students s WHERE s.id = 2',
      );
      expect(rows.single['due'], 3000);
    });
  });
}
