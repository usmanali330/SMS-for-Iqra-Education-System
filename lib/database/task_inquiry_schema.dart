import 'package:sqflite/sqflite.dart';
import 'database_constants.dart';

class TaskInquirySchema {
  static Future<void> createTables(DatabaseExecutor db) async {
    await db.execute(
      '''CREATE TABLE IF NOT EXISTS ${DatabaseConstants.tableTasks} (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      title TEXT NOT NULL,
      details TEXT,
      assigned_staff_id INTEGER,
      priority TEXT NOT NULL DEFAULT 'Normal' CHECK(priority IN ('Low','Normal','High','Urgent')),
      due_date TEXT NOT NULL,
      status TEXT NOT NULL DEFAULT 'Open' CHECK(status IN ('Open','In Progress','Completed')),
      remarks TEXT,
      created_at TEXT NOT NULL,
      updated_at TEXT NOT NULL,
      FOREIGN KEY(assigned_staff_id) REFERENCES ${DatabaseConstants.tableTeachers}(id) ON DELETE SET NULL
    )''',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_admin_tasks_due ON ${DatabaseConstants.tableTasks}(status,due_date)',
    );
    await db.execute(
      '''CREATE TABLE IF NOT EXISTS ${DatabaseConstants.tableDuties} (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      title TEXT NOT NULL,
      duty_type TEXT NOT NULL CHECK(duty_type IN ('Gate','Break','Assembly','Exam','Other')),
      assigned_staff_id INTEGER NOT NULL,
      recurrence TEXT NOT NULL CHECK(recurrence IN ('Daily','Weekly')),
      weekday INTEGER,
      start_time TEXT NOT NULL,
      end_time TEXT NOT NULL,
      active INTEGER NOT NULL DEFAULT 1,
      remarks TEXT,
      created_at TEXT NOT NULL,
      FOREIGN KEY(assigned_staff_id) REFERENCES ${DatabaseConstants.tableTeachers}(id) ON DELETE RESTRICT,
      CHECK((recurrence='Daily' AND weekday IS NULL) OR (recurrence='Weekly' AND weekday BETWEEN 1 AND 7)),
      CHECK(start_time < end_time)
    )''',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_recurring_duties_staff ON ${DatabaseConstants.tableDuties}(assigned_staff_id,active,weekday,start_time,end_time)',
    );
    await db.execute(
      '''CREATE TABLE IF NOT EXISTS ${DatabaseConstants.tableAdmissionInquiries} (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      student_name TEXT NOT NULL,
      father_name TEXT NOT NULL,
      phone TEXT,
      whatsapp TEXT,
      class_wanted TEXT NOT NULL,
      previous_school TEXT,
      source TEXT NOT NULL,
      inquiry_date TEXT NOT NULL,
      notes TEXT,
      status TEXT NOT NULL DEFAULT 'New' CHECK(status IN ('New','Contacted','Visit Scheduled','Test','Admitted','Rejected','Lost')),
      next_follow_up_date TEXT,
      converted_student_id INTEGER UNIQUE,
      converted_at TEXT,
      created_at TEXT NOT NULL,
      updated_at TEXT NOT NULL,
      FOREIGN KEY(converted_student_id) REFERENCES ${DatabaseConstants.tableStudents}(id) ON DELETE SET NULL
    )''',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_admission_inquiries_status ON ${DatabaseConstants.tableAdmissionInquiries}(status,inquiry_date)',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_admission_inquiries_followup ON ${DatabaseConstants.tableAdmissionInquiries}(next_follow_up_date,status)',
    );
    await db.execute(
      '''CREATE TABLE IF NOT EXISTS ${DatabaseConstants.tableInquiryFollowups} (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      inquiry_id INTEGER NOT NULL,
      follow_up_date TEXT NOT NULL,
      notes TEXT NOT NULL,
      next_follow_up_date TEXT,
      created_at TEXT NOT NULL,
      FOREIGN KEY(inquiry_id) REFERENCES ${DatabaseConstants.tableAdmissionInquiries}(id) ON DELETE CASCADE
    )''',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_inquiry_followups_inquiry ON ${DatabaseConstants.tableInquiryFollowups}(inquiry_id,follow_up_date)',
    );
  }
}
