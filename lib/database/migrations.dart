import 'package:sqflite/sqflite.dart';

import 'accounting_schema.dart';

class Migrations {
  static Future<void> runMigrations(Database db, int oldVersion, int newVersion) async {
    for (int i = oldVersion + 1; i <= newVersion; i++) {
      await _executeMigration(db, i);
    }
  }

  static Future<void> _executeMigration(Database db, int version) async {
    switch (version) {
      case 2:
        await AccountingSchema.createTables(db);
        break;
    }
  }
}
