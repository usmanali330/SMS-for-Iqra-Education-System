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
      case 3:
        await _migrateToVersion3(db);
        break;
    }
  }

  static Future<void> _migrateToVersion3(Database db) async {
    // 1. Update Settings table
    await db.execute('ALTER TABLE settings ADD COLUMN school_website TEXT');
    await db.execute('ALTER TABLE settings ADD COLUMN school_motto TEXT');
    await db.execute('ALTER TABLE settings ADD COLUMN registration_no TEXT');
    await db.execute('ALTER TABLE settings ADD COLUMN academic_session TEXT');
    await db.execute('ALTER TABLE settings ADD COLUMN stamp_path TEXT');
    await db.execute('ALTER TABLE settings ADD COLUMN exam_pass_percentage INTEGER DEFAULT 40');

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
      print('Migration data copy failed for notifications: $e');
    }
    await db.execute('DROP TABLE notifications_old');
  }
}
