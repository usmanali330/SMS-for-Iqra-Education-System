import 'package:sqflite/sqflite.dart';
import 'database_constants.dart';

class HomeworkSchema {
  static Future<void> createTables(DatabaseExecutor db) async {
    await db.execute('''CREATE TABLE IF NOT EXISTS ${DatabaseConstants.tableHomework} (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      class_id INTEGER NOT NULL,
      section TEXT NOT NULL,
      subject_id INTEGER NOT NULL,
      teacher_id INTEGER NOT NULL,
      assigned_date TEXT NOT NULL,
      due_date TEXT NOT NULL,
      details TEXT NOT NULL,
      attachment_path TEXT,
      status TEXT NOT NULL DEFAULT 'Assigned' CHECK(status IN ('Assigned','Checked')),
      created_at TEXT NOT NULL,
      updated_at TEXT NOT NULL,
      FOREIGN KEY(class_id) REFERENCES ${DatabaseConstants.tableClasses}(id),
      FOREIGN KEY(subject_id) REFERENCES ${DatabaseConstants.tableSubjects}(id),
      FOREIGN KEY(teacher_id) REFERENCES ${DatabaseConstants.tableTeachers}(id)
    )''');
    await db.execute('CREATE INDEX IF NOT EXISTS idx_homework_diary ON ${DatabaseConstants.tableHomework}(class_id,section,assigned_date)');
    await db.execute('CREATE INDEX IF NOT EXISTS idx_homework_due ON ${DatabaseConstants.tableHomework}(due_date,status)');
  }
}
