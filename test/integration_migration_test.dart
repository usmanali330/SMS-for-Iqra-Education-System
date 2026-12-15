import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:school_management_system/database/migrations.dart';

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
}
