import 'package:sqflite/sqflite.dart';

class Migrations {
  static Future<void> runMigrations(Database db, int oldVersion, int newVersion) async {
    for (int i = oldVersion + 1; i <= newVersion; i++) {
      await _executeMigration(db, i);
    }
  }

  static Future<void> _executeMigration(Database db, int version) async {
    switch (version) {
      case 2:
        // Example: await db.execute('ALTER TABLE users ADD COLUMN last_login TEXT');
        break;
      // Add more cases for future versions
    }
  }
}
