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
    }
  }

  static Future<void> _migrateToVersion7(Database db) async {
    print('Migration v7: Creating vehicle_maintenance table...');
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
    print('Migration v7: vehicle_maintenance table created successfully');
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

    print('Migration v4: Library and Transport tables created successfully');
  }

  static Future<void> _migrateToVersion5(Database db) async {
    // Check if created_at column exists in transport_vehicles
    try {
      // Try to query the column - if it fails, we need to recreate the table
      await db.rawQuery('SELECT created_at FROM transport_vehicles LIMIT 1');
      print('Migration v5: created_at column already exists in transport_vehicles');
    } catch (e) {
      // Column doesn't exist, need to recreate table
      print('Migration v5: Adding created_at column to transport_vehicles...');
      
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
        print('Migration v5: No data to copy or copy failed: $e');
      }

      // Drop old table and rename new one
      await db.execute('DROP TABLE transport_vehicles');
      await db.execute('ALTER TABLE transport_vehicles_new RENAME TO transport_vehicles');
      
      print('Migration v5: transport_vehicles table updated successfully');
    }
  }

  static Future<void> _migrateToVersion6(Database db) async {
    print('Migration v6: Ensuring all required tables exist...');
    
    // Ensure library_books table exists
    try {
      await db.rawQuery('SELECT * FROM library_books LIMIT 1');
      print('Migration v6: library_books table exists');
    } catch (e) {
      print('Migration v6: Creating library_books table...');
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
      print('Migration v6: book_issues table exists');
    } catch (e) {
      print('Migration v6: Creating book_issues table...');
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
      print('Migration v6: transport_vehicles.created_at exists');
    } catch (e) {
      print('Migration v6: Recreating transport_vehicles with created_at...');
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
        print('Migration v6: No data to copy: $e');
      }

      await db.execute('DROP TABLE IF EXISTS transport_vehicles');
      await db.execute('ALTER TABLE transport_vehicles_new RENAME TO transport_vehicles');
    }

    // Ensure student_transport table exists
    try {
      await db.rawQuery('SELECT * FROM student_transport LIMIT 1');
      print('Migration v6: student_transport table exists');
    } catch (e) {
      print('Migration v6: Creating student_transport table...');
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

    print('Migration v6: All tables verified and created successfully');
  }
}
