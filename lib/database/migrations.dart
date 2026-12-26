import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';

import 'accounting_schema.dart';
import 'fee_ledger_schema.dart';
import 'fee_register_schema.dart';
import 'cashbook_schema.dart';
import 'payroll_schema.dart';
import 'homework_schema.dart';
import 'student_development_schema.dart';
import 'task_inquiry_schema.dart';
import 'admission_schema.dart';
import 'database_constants.dart';

class Migrations {
  static Future<void> runMigrations(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    for (int i = oldVersion + 1; i <= newVersion; i++) {
      await _executeMigration(db, i);
    }
  }

  static Future<void> _executeMigration(Database db, int version) async {
    switch (version) {
      case 2:
        await AccountingSchema.createTables(db);
        break;
      case 3:
        await _migrateToVersion3(db);
        break;
      case 4:
        await _migrateToVersion4(db);
        break;
      case 5:
        await _migrateToVersion5(db);
        break;
      case 6:
        await _migrateToVersion6(db);
        break;
      case 7:
        await _migrateToVersion7(db);
        break;
      case 8:
        await _migrateToVersion8(db);
        break;
      case 9:
        await _migrateToVersion9(db);
        break;
      case 10:
        await _migrateToVersion10(db);
        break;
      case 11:
        await _migrateToVersion11(db);
        break;
      case 12:
        await _addColumnIfMissing(
          db,
          DatabaseConstants.tableTimetable,
          DatabaseConstants.colTimetableSeason,
          "TEXT DEFAULT 'Summer'",
        );
        break;
      case 13:
        await _createSeasonTimetableTables(db);
        break;
      case 14:
        await _migrateToVersion14(db);
        break;
      case 15:
        await _addColumnIfMissing(
          db,
          DatabaseConstants.tablePromotions,
          DatabaseConstants.colPromotionOldClassId,
          'INTEGER',
        );
        await _addColumnIfMissing(
          db,
          DatabaseConstants.tablePromotions,
          DatabaseConstants.colPromotionNewClassId,
          'INTEGER',
        );
        await db.execute(
          'UPDATE ${DatabaseConstants.tablePromotions} SET '
          '${DatabaseConstants.colPromotionOldClassId} = CAST(${DatabaseConstants.colPromotionOldClass} AS INTEGER) '
          'WHERE ${DatabaseConstants.colPromotionOldClassId} IS NULL '
          "AND TRIM(${DatabaseConstants.colPromotionOldClass}) <> '' "
          "AND TRIM(${DatabaseConstants.colPromotionOldClass}) NOT GLOB '*[^0-9]*'",
        );
        await db.execute(
          'UPDATE ${DatabaseConstants.tablePromotions} SET '
          '${DatabaseConstants.colPromotionNewClassId} = CAST(${DatabaseConstants.colPromotionNewClass} AS INTEGER) '
          'WHERE ${DatabaseConstants.colPromotionNewClassId} IS NULL '
          "AND TRIM(${DatabaseConstants.colPromotionNewClass}) <> '' "
          "AND TRIM(${DatabaseConstants.colPromotionNewClass}) NOT GLOB '*[^0-9]*'",
        );
        await db.execute(
          'CREATE INDEX IF NOT EXISTS idx_promotions_student ON ${DatabaseConstants.tablePromotions}(${DatabaseConstants.colPromotionStudentId})',
        );
        await db.execute(
          'CREATE INDEX IF NOT EXISTS idx_promotions_classes ON ${DatabaseConstants.tablePromotions}(${DatabaseConstants.colPromotionOldClassId}, ${DatabaseConstants.colPromotionNewClassId})',
        );
        break;
      case 16:
        await _addColumnIfMissing(
          db,
          DatabaseConstants.tableSettings,
          DatabaseConstants.colSettingsConfigurationJson,
          "TEXT NOT NULL DEFAULT '{}'",
        );
        break;
      case 17:
        await CashbookSchema.createTables(db);
        break;
      case 18:
        await CashbookSchema.createTables(db);
        break;
      case 19:
        await PayrollSchema.createTables(db);
        break;
      case 20:
        await HomeworkSchema.createTables(db);
        break;
      case 21:
        await StudentDevelopmentSchema.createTables(db);
        break;
      case 22:
        await TaskInquirySchema.createTables(db);
        break;
      case 23:
        await AdmissionSchema.migrate(db);
        break;
      case 24:
        await _addColumnIfMissing(
          db,
          DatabaseConstants.tablePayments,
          DatabaseConstants.colPaymentIsVoided,
          'INTEGER NOT NULL DEFAULT 0',
        );
        await _addColumnIfMissing(
          db,
          DatabaseConstants.tablePayments,
          DatabaseConstants.colPaymentVoidedAt,
          'TEXT',
        );
        await _addColumnIfMissing(
          db,
          DatabaseConstants.tablePayments,
          DatabaseConstants.colPaymentVoidReason,
          'TEXT',
        );
        await _addColumnIfMissing(
          db,
          DatabaseConstants.tableFees,
          DatabaseConstants.colFeeDiscountAmount,
          'REAL NOT NULL DEFAULT 0',
        );
        await db.execute(
          'CREATE INDEX IF NOT EXISTS idx_payments_fee_valid ON '
          '${DatabaseConstants.tablePayments} '
          '(${DatabaseConstants.colPaymentFeeId}, ${DatabaseConstants.colPaymentIsVoided})',
        );
        break;
      case 25:
        await _addColumnIfMissing(
          db,
          DatabaseConstants.tablePayments,
          DatabaseConstants.colPaymentIsVoided,
          'INTEGER NOT NULL DEFAULT 0',
        );
        await _addColumnIfMissing(
          db,
          DatabaseConstants.tablePayments,
          DatabaseConstants.colPaymentVoidedAt,
          'TEXT',
        );
        await _addColumnIfMissing(
          db,
          DatabaseConstants.tablePayments,
          DatabaseConstants.colPaymentVoidReason,
          'TEXT',
        );
        await _addColumnIfMissing(
          db,
          DatabaseConstants.tableFees,
          DatabaseConstants.colFeeDiscountAmount,
          'REAL NOT NULL DEFAULT 0',
        );
        await db.execute(
          'CREATE INDEX IF NOT EXISTS idx_payments_fee_valid ON '
          '${DatabaseConstants.tablePayments} '
          '(${DatabaseConstants.colPaymentFeeId}, ${DatabaseConstants.colPaymentIsVoided})',
        );
        break;
      case 26:
        await AdmissionSchema.migrateStudentRecords(db);
        break;
      case 27:
        await AdmissionSchema.migrateLifecycle(db);
        break;
      case 28:
        await FeeLedgerSchema.migrate(db);
        break;
      case 29:
        await FeeRegisterSchema.migrate(db);
        break;
    }
  }

  static Future<void> _migrateToVersion14(Database db) async {
    await _createUniqueIndexWhenClean(
      db,
      'uq_student_admission_no',
      DatabaseConstants.tableStudents,
      [DatabaseConstants.colStudentAdmissionNo],
      "${DatabaseConstants.colStudentAdmissionNo} IS NOT NULL AND TRIM(${DatabaseConstants.colStudentAdmissionNo}) <> ''",
    );
    await _createUniqueIndexWhenClean(
      db,
      'uq_student_roll_class',
      DatabaseConstants.tableStudents,
      [DatabaseConstants.colStudentClassId, DatabaseConstants.colStudentRollNo],
      "${DatabaseConstants.colStudentClassId} IS NOT NULL AND ${DatabaseConstants.colStudentRollNo} IS NOT NULL AND TRIM(${DatabaseConstants.colStudentRollNo}) <> ''",
    );
    await _createUniqueIndexWhenClean(
      db,
      'uq_attendance_student_date',
      DatabaseConstants.tableAttendance,
      [
        DatabaseConstants.colAttendanceStudentId,
        DatabaseConstants.colAttendanceDate,
      ],
      "${DatabaseConstants.colAttendanceStudentId} IS NOT NULL AND ${DatabaseConstants.colAttendanceDate} IS NOT NULL",
    );
    await _createUniqueIndexWhenClean(
      db,
      'uq_subject_class_code',
      DatabaseConstants.tableSubjects,
      [DatabaseConstants.colSubjectClassId, DatabaseConstants.colSubjectCode],
      "${DatabaseConstants.colSubjectClassId} IS NOT NULL AND ${DatabaseConstants.colSubjectCode} IS NOT NULL AND TRIM(${DatabaseConstants.colSubjectCode}) <> ''",
    );
    await _reportOrphanRows(db);
  }

  static Future<void> _createUniqueIndexWhenClean(
    Database db,
    String indexName,
    String table,
    List<String> columns,
    String where,
  ) async {
    final groupBy = columns.join(', ');
    final duplicates = await db.rawQuery(
      'SELECT $groupBy, COUNT(*) AS duplicate_count FROM $table '
      'WHERE $where GROUP BY $groupBy HAVING COUNT(*) > 1 LIMIT 20',
    );
    if (duplicates.isNotEmpty) {
      debugPrint(
        'Migration v14: skipped $indexName; duplicate rows: $duplicates',
      );
      return;
    }
    await db.execute(
      'CREATE UNIQUE INDEX IF NOT EXISTS $indexName ON $table($groupBy) WHERE $where',
    );
  }

  static Future<void> _reportOrphanRows(Database db) async {
    try {
      final orphans = await db.rawQuery('PRAGMA foreign_key_check');
      if (orphans.isEmpty) {
        debugPrint('Migration v14: foreign key orphan check passed');
      } else {
        for (final row in orphans) {
          debugPrint(
            'Migration v14: orphan row: table=${row['table']} '
            'rowid=${row['rowid']} parent=${row['parent']} fk=${row['fkid']}',
          );
        }
      }
    } catch (error) {
      debugPrint('Migration v14: orphan check could not complete: $error');
    }
  }

  static Future<void> _createSeasonTimetableTables(DatabaseExecutor db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS ${DatabaseConstants.tableSeasonTimetablePeriods} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        season TEXT NOT NULL,
        sort_order INTEGER NOT NULL,
        start_time TEXT NOT NULL,
        end_time TEXT NOT NULL,
        is_break INTEGER NOT NULL DEFAULT 0,
        label TEXT NOT NULL DEFAULT ''
      )
    ''');
    await db.execute('''
      CREATE TABLE IF NOT EXISTS ${DatabaseConstants.tableSeasonTimetableCells} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        period_id INTEGER NOT NULL,
        day INTEGER NOT NULL,
        text TEXT NOT NULL DEFAULT '',
        UNIQUE(period_id, day),
        FOREIGN KEY (period_id) REFERENCES ${DatabaseConstants.tableSeasonTimetablePeriods}(id) ON DELETE CASCADE
      )
    ''');
  }

  static Future<void> _migrateToVersion10(Database db) async {
    final columns = <String, String>{
      DatabaseConstants.colStudentMobileNo: 'TEXT',
      DatabaseConstants.colStudentDobWords: 'TEXT',
      DatabaseConstants.colStudentFormB: 'TEXT',
      DatabaseConstants.colStudentCast: 'TEXT',
      DatabaseConstants.colStudentReligion: 'TEXT',
      DatabaseConstants.colStudentNationality: 'TEXT',
      DatabaseConstants.colStudentWhatsappNo: 'TEXT',
      DatabaseConstants.colStudentGuardianName: 'TEXT',
      DatabaseConstants.colStudentFatherAliveStatus: 'TEXT',
      DatabaseConstants.colStudentFatherOccupation: 'TEXT',
      DatabaseConstants.colStudentFatherNic: 'TEXT',
      DatabaseConstants.colStudentDependentsCount: 'INTEGER',
      DatabaseConstants.colStudentMohalla: 'TEXT',
      DatabaseConstants.colStudentVillage: 'TEXT',
      DatabaseConstants.colStudentPostOffice: 'TEXT',
      DatabaseConstants.colStudentTehsil: 'TEXT',
      DatabaseConstants.colStudentDistrict: 'TEXT',
      DatabaseConstants.colStudentZipCode: 'TEXT',
    };

    for (final entry in columns.entries) {
      await _addColumnIfMissing(
        db,
        DatabaseConstants.tableStudents,
        entry.key,
        entry.value,
      );
    }

    final studentColumns = await db.rawQuery(
      'PRAGMA table_info(${DatabaseConstants.tableStudents})',
    );
    if (studentColumns.any(
      (column) => column['name'] == DatabaseConstants.colStudentPhone,
    )) {
      await db.execute(
        'UPDATE ${DatabaseConstants.tableStudents} '
        'SET ${DatabaseConstants.colStudentMobileNo} = ${DatabaseConstants.colStudentPhone} '
        'WHERE (${DatabaseConstants.colStudentMobileNo} IS NULL '
        'OR TRIM(${DatabaseConstants.colStudentMobileNo}) = ?) '
        'AND ${DatabaseConstants.colStudentPhone} IS NOT NULL '
        'AND TRIM(${DatabaseConstants.colStudentPhone}) <> ?',
        ['', ''],
      );
    }
  }

  static Future<void> _migrateToVersion11(Database db) async {
    await _addColumnIfMissing(
      db,
      DatabaseConstants.tableFees,
      DatabaseConstants.colFeeVoucherMonth,
      'TEXT',
    );
    await _createUniqueIndexWhenClean(
      db,
      'uq_fee_student_voucher_month',
      DatabaseConstants.tableFees,
      [DatabaseConstants.colFeeStudentId, DatabaseConstants.colFeeVoucherMonth],
      '${DatabaseConstants.colFeeVoucherMonth} IS NOT NULL',
    );
  }

  static Future<void> _migrateToVersion9(Database db) async {
    debugPrint(
      'Migration v9: Verifying ERP relationship indexes and duplicate guards...',
    );
    final statements = [
      'CREATE INDEX IF NOT EXISTS idx_student_student_id ON ${DatabaseConstants.tableStudents} (${DatabaseConstants.colStudentStudentId})',
      'CREATE INDEX IF NOT EXISTS idx_student_class ON ${DatabaseConstants.tableStudents} (${DatabaseConstants.colStudentClassId})',
      'CREATE INDEX IF NOT EXISTS idx_student_parent ON ${DatabaseConstants.tableStudents} (${DatabaseConstants.colStudentParentId})',
      'CREATE INDEX IF NOT EXISTS idx_student_section ON ${DatabaseConstants.tableStudents} (${DatabaseConstants.colStudentSectionId})',
      'CREATE INDEX IF NOT EXISTS idx_subject_class ON ${DatabaseConstants.tableSubjects} (${DatabaseConstants.colSubjectClassId})',
      'CREATE INDEX IF NOT EXISTS idx_exam_class ON ${DatabaseConstants.tableExams} (${DatabaseConstants.colExamClassId})',
      'CREATE INDEX IF NOT EXISTS idx_exam_subject ON ${DatabaseConstants.tableExams} (${DatabaseConstants.colExamSubjectId})',
      'CREATE INDEX IF NOT EXISTS idx_marks_student ON ${DatabaseConstants.tableMarks} (${DatabaseConstants.colMarksStudentId})',
      'CREATE INDEX IF NOT EXISTS idx_marks_exam ON ${DatabaseConstants.tableMarks} (${DatabaseConstants.colMarksExamId})',
      'CREATE INDEX IF NOT EXISTS idx_marks_subject ON ${DatabaseConstants.tableMarks} (${DatabaseConstants.colMarksSubjectId})',
      'CREATE INDEX IF NOT EXISTS idx_marks_student_exam_subject ON ${DatabaseConstants.tableMarks} (${DatabaseConstants.colMarksStudentId}, ${DatabaseConstants.colMarksExamId}, ${DatabaseConstants.colMarksSubjectId})',
      'CREATE INDEX IF NOT EXISTS idx_results_student ON ${DatabaseConstants.tableResults} (${DatabaseConstants.colResultStudentId})',
      'CREATE INDEX IF NOT EXISTS idx_results_exam ON ${DatabaseConstants.tableResults} (${DatabaseConstants.colResultExamId})',
      'CREATE INDEX IF NOT EXISTS idx_results_student_exam ON ${DatabaseConstants.tableResults} (${DatabaseConstants.colResultStudentId}, ${DatabaseConstants.colResultExamId})',
      'CREATE INDEX IF NOT EXISTS idx_results_exam_class_section ON ${DatabaseConstants.tableResults} (${DatabaseConstants.colResultExamId}, ${DatabaseConstants.colResultClassId}, ${DatabaseConstants.colResultSectionId})',
      'CREATE INDEX IF NOT EXISTS idx_fees_student ON ${DatabaseConstants.tableFees} (${DatabaseConstants.colFeeStudentId})',
      'CREATE INDEX IF NOT EXISTS idx_payments_student ON ${DatabaseConstants.tablePayments} (${DatabaseConstants.colPaymentStudentId})',
      'CREATE INDEX IF NOT EXISTS idx_payments_fee ON ${DatabaseConstants.tablePayments} (${DatabaseConstants.colPaymentFeeId})',
      'CREATE INDEX IF NOT EXISTS idx_student_transport_student ON ${DatabaseConstants.tableStudentTransport} (${DatabaseConstants.colStudentTransportStudentId})',
      'CREATE INDEX IF NOT EXISTS idx_student_transport_vehicle ON ${DatabaseConstants.tableStudentTransport} (${DatabaseConstants.colStudentTransportVehicleId})',
    ];
    for (final statement in statements) {
      await db.execute(statement);
    }

    try {
      await db.execute(
        'CREATE UNIQUE INDEX IF NOT EXISTS uq_marks_student_exam_subject '
        'ON ${DatabaseConstants.tableMarks} ('
        '${DatabaseConstants.colMarksStudentId}, '
        '${DatabaseConstants.colMarksExamId}, '
        '${DatabaseConstants.colMarksSubjectId})',
      );
    } catch (e) {
      debugPrint(
        'Migration v9: Unique marks index skipped because duplicate historical rows exist: $e',
      );
    }

    try {
      await db.execute(
        'CREATE UNIQUE INDEX IF NOT EXISTS uq_results_student_exam '
        'ON ${DatabaseConstants.tableResults} ('
        '${DatabaseConstants.colResultStudentId}, '
        '${DatabaseConstants.colResultExamId})',
      );
    } catch (e) {
      debugPrint(
        'Migration v9: Unique results index skipped because duplicate historical rows exist: $e',
      );
    }

    await _createDuplicateGuardTriggers(db);
    debugPrint(
      'Migration v9: relationship indexes and duplicate guards verified',
    );
  }

  static Future<void> _createDuplicateGuardTriggers(Database db) async {
    final triggerStatements = [
      '''
      CREATE TRIGGER IF NOT EXISTS trg_marks_no_duplicate_insert
      BEFORE INSERT ON ${DatabaseConstants.tableMarks}
      WHEN NEW.${DatabaseConstants.colMarksStudentId} IS NOT NULL
        AND NEW.${DatabaseConstants.colMarksExamId} IS NOT NULL
        AND NEW.${DatabaseConstants.colMarksSubjectId} IS NOT NULL
        AND EXISTS (
          SELECT 1 FROM ${DatabaseConstants.tableMarks}
          WHERE ${DatabaseConstants.colMarksStudentId} = NEW.${DatabaseConstants.colMarksStudentId}
            AND ${DatabaseConstants.colMarksExamId} = NEW.${DatabaseConstants.colMarksExamId}
            AND ${DatabaseConstants.colMarksSubjectId} = NEW.${DatabaseConstants.colMarksSubjectId}
        )
      BEGIN
        SELECT RAISE(ABORT, 'Duplicate marks for student/exam/subject are not allowed');
      END
      ''',
      '''
      CREATE TRIGGER IF NOT EXISTS trg_marks_no_duplicate_update
      BEFORE UPDATE ON ${DatabaseConstants.tableMarks}
      WHEN NEW.${DatabaseConstants.colMarksStudentId} IS NOT NULL
        AND NEW.${DatabaseConstants.colMarksExamId} IS NOT NULL
        AND NEW.${DatabaseConstants.colMarksSubjectId} IS NOT NULL
        AND EXISTS (
          SELECT 1 FROM ${DatabaseConstants.tableMarks}
          WHERE ${DatabaseConstants.colId} <> OLD.${DatabaseConstants.colId}
            AND ${DatabaseConstants.colMarksStudentId} = NEW.${DatabaseConstants.colMarksStudentId}
            AND ${DatabaseConstants.colMarksExamId} = NEW.${DatabaseConstants.colMarksExamId}
            AND ${DatabaseConstants.colMarksSubjectId} = NEW.${DatabaseConstants.colMarksSubjectId}
        )
      BEGIN
        SELECT RAISE(ABORT, 'Duplicate marks for student/exam/subject are not allowed');
      END
      ''',
      '''
      CREATE TRIGGER IF NOT EXISTS trg_results_no_duplicate_insert
      BEFORE INSERT ON ${DatabaseConstants.tableResults}
      WHEN NEW.${DatabaseConstants.colResultStudentId} IS NOT NULL
        AND NEW.${DatabaseConstants.colResultExamId} IS NOT NULL
        AND EXISTS (
          SELECT 1 FROM ${DatabaseConstants.tableResults}
          WHERE ${DatabaseConstants.colResultStudentId} = NEW.${DatabaseConstants.colResultStudentId}
            AND ${DatabaseConstants.colResultExamId} = NEW.${DatabaseConstants.colResultExamId}
        )
      BEGIN
        SELECT RAISE(ABORT, 'Duplicate result for student/exam is not allowed');
      END
      ''',
      '''
      CREATE TRIGGER IF NOT EXISTS trg_results_no_duplicate_update
      BEFORE UPDATE ON ${DatabaseConstants.tableResults}
      WHEN NEW.${DatabaseConstants.colResultStudentId} IS NOT NULL
        AND NEW.${DatabaseConstants.colResultExamId} IS NOT NULL
        AND EXISTS (
          SELECT 1 FROM ${DatabaseConstants.tableResults}
          WHERE ${DatabaseConstants.colId} <> OLD.${DatabaseConstants.colId}
            AND ${DatabaseConstants.colResultStudentId} = NEW.${DatabaseConstants.colResultStudentId}
            AND ${DatabaseConstants.colResultExamId} = NEW.${DatabaseConstants.colResultExamId}
        )
      BEGIN
        SELECT RAISE(ABORT, 'Duplicate result for student/exam is not allowed');
      END
      ''',
    ];
    for (final statement in triggerStatements) {
      await db.execute(statement);
    }
  }

  static Future<void> _migrateToVersion8(Database db) async {
    debugPrint('Migration v8: Adding extended examination result fields...');
    await _addColumnIfMissing(
      db,
      DatabaseConstants.tableResults,
      DatabaseConstants.colResultClassId,
      'INTEGER',
    );
    await _addColumnIfMissing(
      db,
      DatabaseConstants.tableResults,
      DatabaseConstants.colResultSectionId,
      'INTEGER',
    );
    await _addColumnIfMissing(
      db,
      DatabaseConstants.tableResults,
      DatabaseConstants.colResultPosition,
      'INTEGER',
    );
    await _addColumnIfMissing(
      db,
      DatabaseConstants.tableResults,
      DatabaseConstants.colResultRemarks,
      'TEXT',
    );
    await _addColumnIfMissing(
      db,
      DatabaseConstants.tableResults,
      DatabaseConstants.colResultUpdatedDate,
      'TEXT',
    );

    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_results_exam_class_section '
      'ON ${DatabaseConstants.tableResults} ('
      '${DatabaseConstants.colResultExamId}, '
      '${DatabaseConstants.colResultClassId}, '
      '${DatabaseConstants.colResultSectionId})',
    );

    try {
      await db.execute(
        'CREATE UNIQUE INDEX IF NOT EXISTS uq_results_student_exam '
        'ON ${DatabaseConstants.tableResults} ('
        '${DatabaseConstants.colResultStudentId}, '
        '${DatabaseConstants.colResultExamId})',
      );
    } catch (e) {
      debugPrint(
        'Migration v8: Unique result index skipped because duplicate historical rows exist: $e',
      );
    }
    debugPrint('Migration v8: examination result fields verified successfully');
  }

  static Future<void> _addColumnIfMissing(
    Database db,
    String table,
    String column,
    String definition,
  ) async {
    final columns = await db.rawQuery('PRAGMA table_info($table)');
    final exists = columns.any((row) => row['name'] == column);
    if (!exists) {
      await db.execute('ALTER TABLE $table ADD COLUMN $column $definition');
    }
  }

  static Future<void> _migrateToVersion7(Database db) async {
    debugPrint('Migration v7: Creating vehicle_maintenance table...');
    await db.execute('''
      CREATE TABLE IF NOT EXISTS vehicle_maintenance (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        vehicle_id INTEGER,
        maintenance_date TEXT,
        maintenance_type TEXT,
        cost REAL,
        description TEXT,
        performed_by TEXT,
        FOREIGN KEY (vehicle_id) REFERENCES transport_vehicles (id) ON DELETE CASCADE
      )
    ''');
    debugPrint('Migration v7: vehicle_maintenance table created successfully');
  }

  static Future<void> _migrateToVersion3(Database db) async {
    // 1. Update Settings table
    await db.execute('ALTER TABLE settings ADD COLUMN school_website TEXT');
    await db.execute('ALTER TABLE settings ADD COLUMN school_motto TEXT');
    await db.execute('ALTER TABLE settings ADD COLUMN registration_no TEXT');
    await db.execute('ALTER TABLE settings ADD COLUMN academic_session TEXT');
    await db.execute('ALTER TABLE settings ADD COLUMN stamp_path TEXT');
    await db.execute(
      'ALTER TABLE settings ADD COLUMN exam_pass_percentage INTEGER DEFAULT 40',
    );

    // 2. Add notification_reads table
    await db.execute('''
      CREATE TABLE notification_reads (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        notification_id INTEGER,
        user_id TEXT,
        read_date TEXT
      )
    ''');

    // 3. Add reminders table
    await db.execute('''
      CREATE TABLE reminders (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT,
        description TEXT,
        reminder_date TEXT,
        reminder_time TEXT,
        reminder_type TEXT,
        priority TEXT,
        assigned_user TEXT,
        is_completed INTEGER DEFAULT 0,
        created_at TEXT
      )
    ''');

    // 4. Update notifications table (schema change - might need caution if data exists)
    // For now, let's just add missing columns if any or adjust it to match DatabaseConstants
    // Looking at current onCreate, it has some columns that match, but some are different in the model/constants.
    // The model uses: title, description, category, target_users, priority, expiry_date, created_by, created_date
    // The current onCreate uses: userId, title, message, type, isRead, createdAt

    // Better to align it with DatabaseConstants and the new model
    await db.execute('ALTER TABLE notifications RENAME TO notifications_old');
    await db.execute('''
      CREATE TABLE notifications (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT,
        description TEXT,
        category TEXT,
        target_users TEXT,
        priority TEXT,
        expiry_date TEXT,
        created_by TEXT,
        created_date TEXT
      )
    ''');

    // Migrate existing data if possible, else just drop old
    try {
      await db.execute('''
        INSERT INTO notifications (id, title, description, category, target_users, priority, created_date)
        SELECT id, title, message, type, 'All', 'Low', createdAt FROM notifications_old
      ''');
    } catch (e) {
      debugPrint('Migration data copy failed for notifications: $e');
    }
    await db.execute('DROP TABLE notifications_old');
  }

  static Future<void> _migrateToVersion4(Database db) async {
    // Create Library Books table
    await db.execute('''
      CREATE TABLE IF NOT EXISTS library_books (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        author TEXT,
        isbn TEXT UNIQUE,
        quantity INTEGER DEFAULT 0,
        available_quantity INTEGER DEFAULT 0,
        category TEXT,
        created_at TEXT
      )
    ''');

    // Create Book Issues table
    await db.execute('''
      CREATE TABLE IF NOT EXISTS book_issues (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        book_id INTEGER,
        student_id INTEGER,
        student_name TEXT,
        issue_date TEXT,
        due_date TEXT,
        return_date TEXT,
        status TEXT DEFAULT 'issued',
        fine REAL DEFAULT 0,
        FOREIGN KEY (book_id) REFERENCES library_books (id) ON DELETE CASCADE,
        FOREIGN KEY (student_id) REFERENCES students (id) ON DELETE SET NULL
      )
    ''');

    // Create Transport Vehicles table
    await db.execute('''
      CREATE TABLE IF NOT EXISTS transport_vehicles (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        vehicle_number TEXT UNIQUE NOT NULL,
        vehicle_name TEXT,
        vehicle_type TEXT,
        driver_name TEXT,
        driver_phone TEXT,
        capacity INTEGER,
        route TEXT,
        status TEXT DEFAULT 'active',
        created_at TEXT
      )
    ''');

    // Create Student Transport table
    await db.execute('''
      CREATE TABLE IF NOT EXISTS student_transport (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        student_id INTEGER,
        vehicle_id INTEGER,
        start_date TEXT,
        end_date TEXT,
        status TEXT DEFAULT 'active',
        FOREIGN KEY (student_id) REFERENCES students (id) ON DELETE CASCADE,
        FOREIGN KEY (vehicle_id) REFERENCES transport_vehicles (id) ON DELETE CASCADE,
        UNIQUE(student_id, vehicle_id)
      )
    ''');

    debugPrint(
      'Migration v4: Library and Transport tables created successfully',
    );
  }

  static Future<void> _migrateToVersion5(Database db) async {
    // Check if created_at column exists in transport_vehicles
    try {
      // Try to query the column - if it fails, we need to recreate the table
      await db.rawQuery('SELECT created_at FROM transport_vehicles LIMIT 1');
      debugPrint(
        'Migration v5: created_at column already exists in transport_vehicles',
      );
    } catch (e) {
      // Column doesn't exist, need to recreate table
      debugPrint(
        'Migration v5: Adding created_at column to transport_vehicles...',
      );

      // Create new table with correct schema
      await db.execute('''
        CREATE TABLE transport_vehicles_new (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          vehicle_number TEXT UNIQUE NOT NULL,
          vehicle_name TEXT,
          vehicle_type TEXT,
          driver_name TEXT,
          driver_phone TEXT,
          capacity INTEGER,
          route TEXT,
          status TEXT DEFAULT 'active',
          created_at TEXT
        )
      ''');

      // Copy data from old table
      try {
        await db.execute('''
          INSERT INTO transport_vehicles_new (id, vehicle_number, vehicle_name, vehicle_type, driver_name, driver_phone, capacity, route, status)
          SELECT id, vehicle_number, vehicle_name, vehicle_type, driver_name, driver_phone, capacity, route, status FROM transport_vehicles
        ''');
      } catch (e) {
        debugPrint('Migration v5: No data to copy or copy failed: $e');
      }

      // Drop old table and rename new one
      await db.execute('DROP TABLE transport_vehicles');
      await db.execute(
        'ALTER TABLE transport_vehicles_new RENAME TO transport_vehicles',
      );

      debugPrint('Migration v5: transport_vehicles table updated successfully');
    }
  }

  static Future<void> _migrateToVersion6(Database db) async {
    debugPrint('Migration v6: Ensuring all required tables exist...');

    // Ensure library_books table exists
    try {
      await db.rawQuery('SELECT * FROM library_books LIMIT 1');
      debugPrint('Migration v6: library_books table exists');
    } catch (e) {
      debugPrint('Migration v6: Creating library_books table...');
      await db.execute('''
        CREATE TABLE IF NOT EXISTS library_books (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          title TEXT NOT NULL,
          author TEXT,
          isbn TEXT UNIQUE,
          quantity INTEGER DEFAULT 0,
          available_quantity INTEGER DEFAULT 0,
          category TEXT,
          created_at TEXT
        )
      ''');
    }

    // Ensure book_issues table exists
    try {
      await db.rawQuery('SELECT * FROM book_issues LIMIT 1');
      debugPrint('Migration v6: book_issues table exists');
    } catch (e) {
      debugPrint('Migration v6: Creating book_issues table...');
      await db.execute('''
        CREATE TABLE IF NOT EXISTS book_issues (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          book_id INTEGER,
          student_id INTEGER,
          student_name TEXT,
          issue_date TEXT,
          due_date TEXT,
          return_date TEXT,
          status TEXT DEFAULT 'issued',
          fine REAL DEFAULT 0,
          FOREIGN KEY (book_id) REFERENCES library_books (id) ON DELETE CASCADE,
          FOREIGN KEY (student_id) REFERENCES students (id) ON DELETE SET NULL
        )
      ''');
    }

    // Ensure transport_vehicles table has created_at column
    try {
      await db.rawQuery('SELECT created_at FROM transport_vehicles LIMIT 1');
      debugPrint('Migration v6: transport_vehicles.created_at exists');
    } catch (e) {
      debugPrint(
        'Migration v6: Recreating transport_vehicles with created_at...',
      );
      await db.execute('''
        CREATE TABLE transport_vehicles_new (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          vehicle_number TEXT UNIQUE NOT NULL,
          vehicle_name TEXT,
          vehicle_type TEXT,
          driver_name TEXT,
          driver_phone TEXT,
          capacity INTEGER,
          route TEXT,
          status TEXT DEFAULT 'active',
          created_at TEXT
        )
      ''');

      try {
        await db.execute('''
          INSERT INTO transport_vehicles_new (id, vehicle_number, vehicle_name, vehicle_type, driver_name, driver_phone, capacity, route, status)
          SELECT id, vehicle_number, vehicle_name, vehicle_type, driver_name, driver_phone, capacity, route, status FROM transport_vehicles
        ''');
      } catch (e) {
        debugPrint('Migration v6: No data to copy: $e');
      }

      await db.execute('DROP TABLE IF EXISTS transport_vehicles');
      await db.execute(
        'ALTER TABLE transport_vehicles_new RENAME TO transport_vehicles',
      );
    }

    // Ensure student_transport table exists
    try {
      await db.rawQuery('SELECT * FROM student_transport LIMIT 1');
      debugPrint('Migration v6: student_transport table exists');
    } catch (e) {
      debugPrint('Migration v6: Creating student_transport table...');
      await db.execute('''
        CREATE TABLE IF NOT EXISTS student_transport (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          student_id INTEGER,
          vehicle_id INTEGER,
          start_date TEXT,
          end_date TEXT,
          status TEXT DEFAULT 'active',
          FOREIGN KEY (student_id) REFERENCES students (id) ON DELETE CASCADE,
          FOREIGN KEY (vehicle_id) REFERENCES transport_vehicles (id) ON DELETE CASCADE,
          UNIQUE(student_id, vehicle_id)
        )
      ''');
    }

    debugPrint('Migration v6: All tables verified and created successfully');
  }
}
