import 'package:sqflite/sqflite.dart';
import 'database_constants.dart';

class StudentDevelopmentSchema {
  static Future<void> createTables(DatabaseExecutor db) async {
    await db.execute(
      '''CREATE TABLE IF NOT EXISTS ${DatabaseConstants.tableSyllabusTopics} (
      id INTEGER PRIMARY KEY AUTOINCREMENT, session TEXT NOT NULL, class_id INTEGER NOT NULL,
      subject_id INTEGER NOT NULL, term TEXT NOT NULL, chapter TEXT NOT NULL, topic TEXT NOT NULL,
      teacher_id INTEGER, planned_date TEXT NOT NULL, completion_date TEXT,
      status TEXT NOT NULL DEFAULT 'Pending' CHECK(status IN ('Pending','In Progress','Completed')),
      remarks TEXT, FOREIGN KEY(class_id) REFERENCES ${DatabaseConstants.tableClasses}(id),
      FOREIGN KEY(subject_id) REFERENCES ${DatabaseConstants.tableSubjects}(id),
      FOREIGN KEY(teacher_id) REFERENCES ${DatabaseConstants.tableTeachers}(id))''',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_syllabus_lookup ON ${DatabaseConstants.tableSyllabusTopics}(session,class_id,subject_id,status)',
    );
    await db.execute(
      '''CREATE TABLE IF NOT EXISTS ${DatabaseConstants.tableDisciplineIncidents} (
      id INTEGER PRIMARY KEY AUTOINCREMENT, student_id INTEGER NOT NULL, class_id INTEGER,
      incident_date TEXT NOT NULL, incident_type TEXT NOT NULL, severity TEXT NOT NULL,
      description TEXT NOT NULL, action_taken TEXT NOT NULL, reported_by TEXT NOT NULL,
      status TEXT NOT NULL DEFAULT 'Open' CHECK(status IN ('Open','Resolved')),
      fine_amount INTEGER NOT NULL DEFAULT 0, fine_confirmed INTEGER NOT NULL DEFAULT 0,
      fee_id INTEGER, created_at TEXT NOT NULL, resolved_at TEXT,
      FOREIGN KEY(student_id) REFERENCES ${DatabaseConstants.tableStudents}(id),
      FOREIGN KEY(class_id) REFERENCES ${DatabaseConstants.tableClasses}(id),
      FOREIGN KEY(fee_id) REFERENCES ${DatabaseConstants.tableFees}(id))''',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_discipline_student ON ${DatabaseConstants.tableDisciplineIncidents}(student_id,incident_date)',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_discipline_class ON ${DatabaseConstants.tableDisciplineIncidents}(class_id,incident_date)',
    );
    await db.execute(
      '''CREATE TABLE IF NOT EXISTS ${DatabaseConstants.tableTeacherCriteria} (
      id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT NOT NULL UNIQUE,
      weight INTEGER NOT NULL CHECK(weight>=0), active INTEGER NOT NULL DEFAULT 1,
      source TEXT NOT NULL DEFAULT 'manual')''',
    );
    await db.execute(
      '''CREATE TABLE IF NOT EXISTS ${DatabaseConstants.tableTeacherEvaluations} (
      id INTEGER PRIMARY KEY AUTOINCREMENT, teacher_id INTEGER NOT NULL, period_type TEXT NOT NULL,
      period TEXT NOT NULL, score REAL, remarks TEXT, data_json TEXT NOT NULL DEFAULT '{}',
      created_at TEXT NOT NULL, UNIQUE(teacher_id,period_type,period),
      FOREIGN KEY(teacher_id) REFERENCES ${DatabaseConstants.tableTeachers}(id))''',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_teacher_evaluation_period ON ${DatabaseConstants.tableTeacherEvaluations}(period_type,period,teacher_id)',
    );
    const defaults = [
      ('Attendance', 20, 'attendance'),
      ('Punctuality', 15, 'manual'),
      ('Syllabus completion', 20, 'syllabus'),
      ('Class results', 20, 'results'),
      ('Observation', 15, 'manual'),
      ('Conduct', 10, 'manual'),
    ];
    for (final (name, weight, source) in defaults) {
      await db.insert(DatabaseConstants.tableTeacherCriteria, {
        'name': name,
        'weight': weight,
        'source': source,
      }, conflictAlgorithm: ConflictAlgorithm.ignore);
    }
  }
}
