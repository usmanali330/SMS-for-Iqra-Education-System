import 'package:sqflite/sqflite.dart';

import 'database_constants.dart';
import 'database_seed_repository.dart';
import 'database_seeder.dart';

/// Enhanced seeder with idempotent seeding and FK-safe table clearing.
class DatabaseSeederEnhanced {
  static Future<void> seed(Database db, {bool force = false}) async {
    if (!force && await _isPopulated(db)) {
      return;
    }

    if (force) {
      await clearDatabase(db);
    }

    await DatabaseSeeder.seed(db);
    await DatabaseSeedRepository.ensureSingleRowSetting(db);
  }

  static Future<bool> _isPopulated(Database db) async {
    final count = Sqflite.firstIntValue(
      await db.rawQuery(
        'SELECT COUNT(*) FROM ${DatabaseConstants.tableUsers}',
      ),
    );
    return (count ?? 0) > 0;
  }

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
}
