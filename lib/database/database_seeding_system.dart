import 'package:sqflite/sqflite.dart';

import 'database_constants.dart';

/// Database cleanup helpers for School ERP.
///
/// This module does not change the schema or business logic.
class DatabaseSeedingSystem {
  /// Deletes all rows while keeping schema intact (FK-safe order).
  static Future<void> clearDatabase(Database db) async {
    await db.transaction((txn) async {
      await txn.execute('PRAGMA foreign_keys = OFF');

      const tables = [
        DatabaseConstants.tableResults,
        DatabaseConstants.tableMarks,
        DatabaseConstants.tableAttendance,
        DatabaseConstants.tableTimetable,
        DatabaseConstants.tableDateSheets,
        DatabaseConstants.tableGrades,
        DatabaseConstants.tableExamEligibility,
        DatabaseConstants.tableWarningLetters,
        DatabaseConstants.tablePayments,
        DatabaseConstants.tableSalaryPayouts,
        DatabaseConstants.tableFees,
        DatabaseConstants.tableNotifications,
        DatabaseConstants.tablePromotions,
        DatabaseConstants.tableExams,
        DatabaseConstants.tableSubjects,
        DatabaseConstants.tableStudents,
        DatabaseConstants.tableTeachers,
        DatabaseConstants.tableClasses,
        DatabaseConstants.tableNotices,
        DatabaseConstants.tableParents,
        DatabaseConstants.tableEvents,
        DatabaseConstants.tableUsers,
        DatabaseConstants.tableSettings,
      ];

      for (final table in tables) {
        await txn.delete(table);
      }

      await txn.execute('PRAGMA foreign_keys = ON');
    });
  }

  /// Safely clean existing data while keeping schema intact.
  /// - Removes duplicate rows (best-effort based on common unique columns)
  /// - Removes obviously invalid rows (null/empty required fields)
  /// - Deletes orphaned records (best-effort)
  static Future<void> clearDatabaseData(Database db) async {
    // All cleanup runs in one transaction for consistency.
    await db.transaction((txn) async {
      // 1) Dedupe (best-effort). We can’t know all uniqueness constraints across versions,
      //    so we dedupe using known UNIQUE columns in schema.

      // Users: dedupe by username
      await _dedupeByUniqueColumn(
        txn,
        table: DatabaseConstants.tableUsers,
        uniqueColumn: DatabaseConstants.colUserUsername,
        pkColumn: DatabaseConstants.colId,
      );

      // Teachers: dedupe by teacher_id and employee_id
      await _dedupeByUniqueColumn(
        txn,
        table: DatabaseConstants.tableTeachers,
        uniqueColumn: DatabaseConstants.colTeacherTeacherId,
        pkColumn: DatabaseConstants.colId,
      );
      await _dedupeByUniqueColumn(
        txn,
        table: DatabaseConstants.tableTeachers,
        uniqueColumn: DatabaseConstants.colTeacherEmployeeId,
        pkColumn: DatabaseConstants.colId,
      );

      // Students: dedupe by student_id and admission_no
      await _dedupeByUniqueColumn(
        txn,
        table: DatabaseConstants.tableStudents,
        uniqueColumn: DatabaseConstants.colStudentStudentId,
        pkColumn: DatabaseConstants.colId,
      );
      await _dedupeByUniqueColumn(
        txn,
        table: DatabaseConstants.tableStudents,
        uniqueColumn: DatabaseConstants.colStudentAdmissionNo,
        pkColumn: DatabaseConstants.colId,
      );

      // Parents: dedupe by parent_id
      await _dedupeByUniqueColumn(
        txn,
        table: DatabaseConstants.tableParents,
        uniqueColumn: DatabaseConstants.colParentParentId,
        pkColumn: DatabaseConstants.colId,
      );

      // Subjects: dedupe by subject_code
      await _dedupeByUniqueColumn(
        txn,
        table: DatabaseConstants.tableSubjects,
        uniqueColumn: DatabaseConstants.colSubjectCode,
        pkColumn: DatabaseConstants.colId,
      );

      // 2) Remove invalid rows (best-effort checks)
      // Users: username must not be empty
      await txn.delete(
        DatabaseConstants.tableUsers,
        where:
            '${DatabaseConstants.colUserUsername} IS NULL OR TRIM(${DatabaseConstants.colUserUsername}) = ?',
        whereArgs: [''],
      );

      // Teachers: name must not be empty
      await txn.delete(
        DatabaseConstants.tableTeachers,
        where:
            '${DatabaseConstants.colTeacherName} IS NULL OR TRIM(${DatabaseConstants.colTeacherName}) = ?',
        whereArgs: [''],
      );

      // Parents: father_name must exist
      await txn.delete(
        DatabaseConstants.tableParents,
        where:
            '${DatabaseConstants.colParentFatherName} IS NULL OR TRIM(${DatabaseConstants.colParentFatherName}) = ?',
        whereArgs: [''],
      );

      // Students: first_name, last_name and parent_id/class_id should exist
      await txn.delete(
        DatabaseConstants.tableStudents,
        where:
            '(${DatabaseConstants.colStudentFirstName} IS NULL OR TRIM(${DatabaseConstants.colStudentFirstName}) = ?) '
            'OR (${DatabaseConstants.colStudentLastName} IS NULL OR TRIM(${DatabaseConstants.colStudentLastName}) = ?) '
            'OR ${DatabaseConstants.colStudentParentId} IS NULL '
            'OR ${DatabaseConstants.colStudentClassId} IS NULL',
        whereArgs: ['', ''],
      );

      // 3) Orphan cleanup (best-effort)
      // Attendance
      await txn.delete(
        DatabaseConstants.tableAttendance,
        where:
            '${DatabaseConstants.colAttendanceStudentId} NOT IN (SELECT ${DatabaseConstants.colId} FROM ${DatabaseConstants.tableStudents})',
      );
      await txn.delete(
        DatabaseConstants.tableAttendance,
        where:
            '${DatabaseConstants.colAttendanceClassId} NOT IN (SELECT ${DatabaseConstants.colId} FROM ${DatabaseConstants.tableClasses})',
      );

      // Marks
      await txn.delete(
        DatabaseConstants.tableMarks,
        where:
            '${DatabaseConstants.colMarksStudentId} NOT IN (SELECT ${DatabaseConstants.colId} FROM ${DatabaseConstants.tableStudents})',
      );
      await txn.delete(
        DatabaseConstants.tableMarks,
        where:
            '${DatabaseConstants.colMarksExamId} NOT IN (SELECT ${DatabaseConstants.colId} FROM ${DatabaseConstants.tableExams})',
      );
      await txn.delete(
        DatabaseConstants.tableMarks,
        where:
            '${DatabaseConstants.colMarksSubjectId} NOT IN (SELECT ${DatabaseConstants.colId} FROM ${DatabaseConstants.tableSubjects})',
      );

      // Results
      await txn.delete(
        DatabaseConstants.tableResults,
        where:
            '${DatabaseConstants.colResultStudentId} NOT IN (SELECT ${DatabaseConstants.colId} FROM ${DatabaseConstants.tableStudents})',
      );
      await txn.delete(
        DatabaseConstants.tableResults,
        where:
            '${DatabaseConstants.colResultExamId} NOT IN (SELECT ${DatabaseConstants.colId} FROM ${DatabaseConstants.tableExams})',
      );

      // Timetable
      await txn.delete(
        DatabaseConstants.tableTimetable,
        where:
            '${DatabaseConstants.colTimetableClassId} NOT IN (SELECT ${DatabaseConstants.colId} FROM ${DatabaseConstants.tableClasses})',
      );
      await txn.delete(
        DatabaseConstants.tableTimetable,
        where:
            '${DatabaseConstants.colTimetableSubjectId} NOT IN (SELECT ${DatabaseConstants.colId} FROM ${DatabaseConstants.tableSubjects})',
      );

      // Fees
      await txn.delete(
        DatabaseConstants.tableFees,
        where:
            '${DatabaseConstants.colFeeStudentId} NOT IN (SELECT ${DatabaseConstants.colId} FROM ${DatabaseConstants.tableStudents})',
      );

      await txn.delete(
        DatabaseConstants.tablePayments,
        where:
            '${DatabaseConstants.colPaymentStudentId} NOT IN (SELECT ${DatabaseConstants.colId} FROM ${DatabaseConstants.tableStudents})',
      );

      await txn.delete(
        DatabaseConstants.tableSalaryPayouts,
        where:
            '${DatabaseConstants.colSalaryPayoutTeacherId} NOT IN (SELECT ${DatabaseConstants.colId} FROM ${DatabaseConstants.tableTeachers})',
      );

      await txn.delete(
        DatabaseConstants.tableWarningLetters,
        where:
            '${DatabaseConstants.colWarningStudentId} NOT IN (SELECT ${DatabaseConstants.colId} FROM ${DatabaseConstants.tableStudents})',
      );

      // Notifications
      // No FK exists in current schema; keep as-is.
    });
  }

  static Future<void> _dedupeByUniqueColumn(
    DatabaseExecutor db,
    {
      required String table,
      required String uniqueColumn,
      required String pkColumn,
    }
  ) async {
    // Keep the smallest pk per unique value, delete the rest.
    // Works for SQLite >= 3.25 (window functions). If DB is older, this might fail,
    // but current Android/iOS SQLite versions support it.
    await db.execute('''
      DELETE FROM $table
      WHERE $pkColumn IN (
        SELECT $pkColumn FROM (
          SELECT $pkColumn,
                 ROW_NUMBER() OVER (PARTITION BY $uniqueColumn ORDER BY $pkColumn) AS rn
          FROM $table
          WHERE $uniqueColumn IS NOT NULL AND TRIM($uniqueColumn) <> ''
        ) t
        WHERE t.rn > 1
      )
    ''');
  }

  /// Drop all tables without changing their definitions or database version.
  ///
  /// Because onCreate SQL lives in DatabaseHelper, DatabaseHelper should call this.
  static Future<void> resetSchemaOnly(Database db) async {
    await db.transaction((txn) async {
      await txn.execute('PRAGMA foreign_keys = OFF');

      // Drop order: children first, parents last.
      const tables = [
        DatabaseConstants.tableResults,
        DatabaseConstants.tableMarks,
        DatabaseConstants.tableAttendance,
        DatabaseConstants.tableTimetable,
        DatabaseConstants.tableWarningLetters,
        DatabaseConstants.tablePayments,
        DatabaseConstants.tableSalaryPayouts,
        DatabaseConstants.tableFees,
        DatabaseConstants.tableNotifications,
        DatabaseConstants.tableExams,
        DatabaseConstants.tableSubjects,
        DatabaseConstants.tableStudents,
        DatabaseConstants.tableTeachers,
        DatabaseConstants.tableClasses,
        DatabaseConstants.tableNotices,
        DatabaseConstants.tableParents,
        DatabaseConstants.tableEvents,
        DatabaseConstants.tablePromotions,
        DatabaseConstants.tableUsers,
        DatabaseConstants.tableSettings,
      ];

      for (final t in tables) {
        await txn.execute('DROP TABLE IF EXISTS $t');
      }

      await txn.execute('PRAGMA foreign_keys = ON');
    });
  }
}
