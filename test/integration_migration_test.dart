import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:sqflite/sqflite.dart';
import 'package:school_management_system/database/migrations.dart';
import 'package:school_management_system/services/student_document_service.dart';

Future<Database> _openTestDatabase() async {
  sqfliteFfiInit();
  return databaseFactoryFfi.openDatabase(
    inMemoryDatabasePath,
    options: OpenDatabaseOptions(
      version: 1,
      onCreate: (db, version) async {
        await db.execute(
          'CREATE TABLE students (id INTEGER PRIMARY KEY, admission_no TEXT, class_id INTEGER, roll_no TEXT)',
        );
        await db.execute(
          'CREATE TABLE attendance (id INTEGER PRIMARY KEY, student_id INTEGER, date TEXT)',
        );
        await db.execute(
          'CREATE TABLE subjects (id INTEGER PRIMARY KEY, class_id INTEGER, subject_code TEXT)',
        );
        await db.execute(
          'CREATE TABLE promotions (id INTEGER PRIMARY KEY, student_id INTEGER, old_class TEXT, new_class TEXT, promoted_date TEXT, promoted_by TEXT)',
        );
        await db.execute(
          'CREATE TABLE settings (id INTEGER PRIMARY KEY, school_name TEXT)',
        );
      },
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'version 14 and 15 migrations preserve rows and add promotion class IDs',
    () async {
      final db = await _openTestDatabase();
      addTearDown(db.close);
      await db.insert('students', {
        'admission_no': 'A-1',
        'class_id': 1,
        'roll_no': '1',
      });
      final promotionId = await db.insert('promotions', {
        'student_id': 1,
        'old_class': 'Class A',
        'new_class': '2',
        'promoted_date': '2026-01-01',
        'promoted_by': 'Admin',
      });

      await Migrations.runMigrations(db, 13, 15);

      final promotion = (await db.query(
        'promotions',
        where: 'id = ?',
        whereArgs: [promotionId],
      )).single;
      expect(promotion['old_class'], 'Class A');
      expect(promotion['old_class_id'], isNull);
      expect(promotion['new_class_id'], 2);
      expect(await db.query('students'), hasLength(1));
    },
  );

  test(
    'version 14 adds clean unique indexes and skips indexes with duplicates',
    () async {
      final db = await _openTestDatabase();
      addTearDown(db.close);
      await db.insert('students', {
        'admission_no': 'DUP',
        'class_id': 1,
        'roll_no': '1',
      });
      await db.insert('students', {
        'admission_no': 'DUP',
        'class_id': 2,
        'roll_no': '1',
      });
      await db.insert('attendance', {'student_id': 1, 'date': '2026-01-01'});
      await db.insert('subjects', {'class_id': 1, 'subject_code': 'MATH'});

      await Migrations.runMigrations(db, 13, 14);

      final indexes = await db.rawQuery(
        "SELECT name FROM sqlite_master WHERE type = 'index'",
      );
      final names = indexes.map((row) => row['name']).toSet();
      expect(names, contains('uq_student_roll_class'));
      expect(names, contains('uq_attendance_student_date'));
      expect(names, contains('uq_subject_class_code'));
      expect(names, isNot(contains('uq_student_admission_no')));
      await expectLater(
        db.insert('students', {
          'admission_no': 'NEW',
          'class_id': 1,
          'roll_no': '1',
        }),
        throwsA(isA<DatabaseException>()),
      );
    },
  );

  test(
    'version 16 adds school configuration without changing saved identity',
    () async {
      final db = await _openTestDatabase();
      addTearDown(db.close);
      final settingsId = await db.insert('settings', {
        'school_name': 'Existing School',
      });

      await Migrations.runMigrations(db, 15, 16);

      final settings = (await db.query(
        'settings',
        where: 'id = ?',
        whereArgs: [settingsId],
      )).single;
      expect(settings['school_name'], 'Existing School');
      expect(settings['configuration_json'], '{}');
    },
  );

  test('version 26 adds student SNIC and withdrawal history', () async {
    final db = await _openTestDatabase();
    addTearDown(db.close);
    await db.insert('students', {'id': 1, 'admission_no': 'A-1'});

    await Migrations.runMigrations(db, 25, 26);

    final columns = await db.rawQuery('PRAGMA table_info(students)');
    expect(columns.any((row) => row['name'] == 'mother_nic'), isTrue);
    await db.insert('student_withdrawals', {
      'student_id': 1,
      'withdrawal_date': '2026-12-16',
      'reason': 'Family relocation',
      'created_at': '2026-12-16T00:00:00',
    });
    expect(await db.query('student_withdrawals'), hasLength(1));
  });

  test('version 27 adds withdrawal workflow and unique SLC records', () async {
    final db = await _openTestDatabase();
    addTearDown(db.close);
    await db.insert('students', {'id': 1, 'admission_no': 'A-1'});
    await Migrations.runMigrations(db, 26, 27);

    final withdrawalColumns = await db.rawQuery(
      'PRAGMA table_info(student_withdrawals)',
    );
    expect(withdrawalColumns.any((row) => row['name'] == 'status'), isTrue);
    expect(
      withdrawalColumns.any((row) => row['name'] == 'arrears_due'),
      isTrue,
    );
    expect(await db.query('student_slc_history'), isEmpty);

    final record = {
      'slc_number': 'SLC-2026-000001',
      'student_id': 1,
      'student_name': 'Test Student',
      'date_of_leaving': '2026-12-21',
      'issue_date': '2026-12-21',
      'reason_for_leaving': 'Change of Residence',
      'conduct': 'Good',
      'principal_name': 'Principal',
      'issued_by': 'Admin',
      'created_at': '2026-12-21T00:00:00',
    };
    await db.insert('student_slcs', record);
    await expectLater(
      db.insert('student_slcs', record),
      throwsA(isA<DatabaseException>()),
    );
  });

  test('pending document report groups missing documents by student', () async {
    final db = await _openTestDatabase();
    addTearDown(db.close);
    for (final column in const [
      'student_id TEXT',
      'first_name TEXT',
      'last_name TEXT',
      'parent_id INTEGER',
      'student_form_b TEXT',
      'father_nic TEXT',
      'school_leaving_certificate TEXT',
      'status INTEGER',
    ]) {
      await db.execute('ALTER TABLE students ADD COLUMN $column');
    }
    await db.execute(
      'CREATE TABLE classes(id INTEGER PRIMARY KEY, class_name TEXT)',
    );
    await db.execute(
      'CREATE TABLE parents(id INTEGER PRIMARY KEY, father_cnic TEXT)',
    );
    await db.execute('''CREATE TABLE student_documents(
      id INTEGER PRIMARY KEY,
      student_id INTEGER,
      document_type TEXT,
      status TEXT
    )''');
    await db.insert('classes', {'id': 1, 'class_name': 'Grade 1'});
    await db.insert('parents', {'id': 1, 'father_cnic': '12345-1234567-1'});
    await db.insert('students', {
      'id': 1,
      'student_id': '001-IESZM-2026',
      'admission_no': 'ADM-2026-00001',
      'first_name': 'Amina',
      'class_id': 1,
      'status': 1,
    });
    await db.insert('students', {
      'id': 2,
      'student_id': '002-IESZM-2026',
      'admission_no': 'ADM-2026-00002',
      'first_name': 'Bilal',
      'class_id': 1,
      'student_form_b': '12345-1234567-1',
      'parent_id': 1,
      'school_leaving_certificate': 'SLC-22',
      'status': 1,
    });
    for (final type in const [
      'B-Form/DOB copy',
      'Father CNIC',
      'School Leaving Certificate',
    ]) {
      await db.insert('student_documents', {
        'student_id': 1,
        'document_type': type,
        'status': 'Pending',
      });
    }

    final rows = await StudentDocumentService.pendingReportFrom(db);
    expect(rows, hasLength(1));
    expect(rows.single['student_name'], 'Amina');
    expect(rows.single['form_b_status'], 'Pending');
    expect(rows.single['cnic_status'], 'Pending');
    expect(rows.single['slc_status'], 'Pending');
    final csv = String.fromCharCodes(
      StudentDocumentService.documentReportCsvBytes(rows),
    );
    expect(csv, contains('Form-B'));
    expect(csv, contains('Father CNIC'));
    expect(csv, contains('SLC'));
    expect(csv, contains('Amina'));
  });

  test(
    'version 22 to 23 preserves sample students and records duplicate B-Forms',
    () async {
      sqfliteFfiInit();
      final db = await databaseFactoryFfi.openDatabase(
        inMemoryDatabasePath,
        options: OpenDatabaseOptions(
          version: 22,
          onCreate: (db, _) async {
            await db.execute(
              'CREATE TABLE classes(id INTEGER PRIMARY KEY, class_name TEXT, section TEXT)',
            );
            await db.execute(
              'CREATE TABLE parents(id INTEGER PRIMARY KEY, parent_id TEXT, father_name TEXT, mother_name TEXT, phone TEXT, occupation TEXT, address TEXT, emergency_contact TEXT, status INTEGER)',
            );
            await db.execute(
              'CREATE TABLE students(id INTEGER PRIMARY KEY, student_id TEXT, admission_no TEXT, first_name TEXT, father_name TEXT, mother_name TEXT, father_nic TEXT, date_of_birth TEXT, student_form_b TEXT, class_id INTEGER, section_id INTEGER, parent_id INTEGER, admission_date TEXT, status INTEGER, created_at TEXT, FOREIGN KEY(class_id) REFERENCES classes(id), FOREIGN KEY(parent_id) REFERENCES parents(id))',
            );
          },
        ),
      );
      addTearDown(db.close);
      await db.execute('PRAGMA foreign_keys=ON');
      await db.insert('classes', {
        'id': 1,
        'class_name': 'Grade 1',
        'section': 'A',
      });
      await db.insert('parents', {
        'id': 3,
        'parent_id': 'P-3',
        'father_name': 'Ali',
        'phone': '03001234567',
        'status': 1,
      });
      for (final id in [7, 9]) {
        await db.insert('students', {
          'id': id,
          'student_id': 'S-$id',
          'admission_no': 'A-$id',
          'first_name': 'Student $id',
          'father_name': 'Ali',
          'date_of_birth': '2018-01-01',
          'student_form_b': '12345-1234567-1',
          'class_id': 1,
          'parent_id': 3,
          'admission_date': '2022-04-01',
          'status': 1,
          'created_at': '2022-04-01',
        });
      }
      final before = Sqflite.firstIntValue(
        await db.rawQuery('SELECT COUNT(*) FROM students'),
      );
      final parentsBefore = Sqflite.firstIntValue(
        await db.rawQuery('SELECT COUNT(*) FROM parents'),
      );
      expect(await db.rawQuery('PRAGMA integrity_check'), [
        {'integrity_check': 'ok'},
      ]);
      expect(await db.rawQuery('PRAGMA foreign_key_check'), isEmpty);
      await Migrations.runMigrations(db, 22, 23);
      final after = Sqflite.firstIntValue(
        await db.rawQuery('SELECT COUNT(*) FROM students'),
      );
      expect(after, before);
      expect(
        Sqflite.firstIntValue(
          await db.rawQuery('SELECT COUNT(*) FROM parents'),
        ),
        parentsBefore,
      );
      expect(
        (await db.query(
          'students',
          columns: ['id'],
          orderBy: 'id',
        )).map((r) => r['id']).toList(),
        [7, 9],
      );
      expect(
        await db.query(
          'students',
          columns: ['student_id', 'admission_no'],
          orderBy: 'id',
        ),
        [
          {'student_id': 'S-7', 'admission_no': 'A-7'},
          {'student_id': 'S-9', 'admission_no': 'A-9'},
        ],
      );
      expect(await db.query('admission_history'), hasLength(2));
      expect(
        await db.query(
          'migration_issues',
          where: 'issue_type=?',
          whereArgs: ['duplicate_b_form'],
        ),
        isNotEmpty,
      );
      expect(
        (await db.rawQuery(
          "SELECT name FROM sqlite_master WHERE type='index' AND name='uq_students_form_b_v23'",
        )).isEmpty,
        isTrue,
      );
      expect(await db.rawQuery('PRAGMA integrity_check'), [
        {'integrity_check': 'ok'},
      ]);
      expect(await db.rawQuery('PRAGMA foreign_key_check'), isEmpty);
    },
  );
}
