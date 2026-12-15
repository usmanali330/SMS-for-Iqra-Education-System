import '../database/database_constants.dart';
import '../database/database_helper.dart';

class TaskInquiryService {
  final DatabaseHelper _helper = DatabaseHelper();

  Future<List<Map<String, Object?>>> tasks({
    String query = '',
    String? status,
  }) async {
    final db = await _helper.database;
    if (db == null) return [];
    final where = <String>[];
    final args = <Object?>[];
    if (query.trim().isNotEmpty) {
      where.add('(t.title LIKE ? OR t.details LIKE ? OR s.name LIKE ?)');
      args.addAll([
        '%${query.trim()}%',
        '%${query.trim()}%',
        '%${query.trim()}%',
      ]);
    }
    if (status != null) {
      where.add('t.status = ?');
      args.add(status);
    }
    return db.rawQuery(
      '''SELECT t.*, s.name AS staff_name FROM ${DatabaseConstants.tableTasks} t
      LEFT JOIN ${DatabaseConstants.tableTeachers} s ON s.id=t.assigned_staff_id
      ${where.isEmpty ? '' : 'WHERE ${where.join(' AND ')}'} ORDER BY t.due_date,t.id DESC''',
      args,
    );
  }

  Future<List<Map<String, Object?>>> duties() async {
    final db = await _helper.database;
    if (db == null) return [];
    return db.rawQuery(
      '''SELECT d.*, s.name AS staff_name FROM ${DatabaseConstants.tableDuties} d
      JOIN ${DatabaseConstants.tableTeachers} s ON s.id=d.assigned_staff_id
      WHERE d.active=1 ORDER BY d.weekday,d.start_time''',
    );
  }

  Future<List<Map<String, Object?>>> dueTasks() async {
    final db = await _helper.database;
    if (db == null) return [];
    final today = DateTime.now().toIso8601String().substring(0, 10);
    return db.rawQuery(
      '''SELECT t.*, s.name AS staff_name FROM ${DatabaseConstants.tableTasks} t
      LEFT JOIN ${DatabaseConstants.tableTeachers} s ON s.id=t.assigned_staff_id
      WHERE t.status <> 'Completed' AND t.due_date < ? ORDER BY t.due_date''',
      [today],
    );
  }

  Future<List<Map<String, Object?>>> inquiries({
    String query = '',
    String? status,
  }) async {
    final db = await _helper.database;
    if (db == null) return [];
    final where = <String>[];
    final args = <Object?>[];
    if (query.trim().isNotEmpty) {
      where.add(
        '(student_name LIKE ? OR father_name LIKE ? OR phone LIKE ? OR whatsapp LIKE ? OR class_wanted LIKE ? OR source LIKE ?)',
      );
      args.addAll(List.filled(6, '%${query.trim()}%'));
    }
    if (status != null) {
      where.add('status=?');
      args.add(status);
    }
    return db.query(
      DatabaseConstants.tableAdmissionInquiries,
      where: where.isEmpty ? null : where.join(' AND '),
      whereArgs: args.isEmpty ? null : args,
      orderBy: 'inquiry_date DESC,id DESC',
    );
  }

  Future<List<Map<String, Object?>>> dueFollowups() async {
    final db = await _helper.database;
    if (db == null) return [];
    final today = DateTime.now().toIso8601String().substring(0, 10);
    return db.query(
      DatabaseConstants.tableAdmissionInquiries,
      where:
          "next_follow_up_date IS NOT NULL AND next_follow_up_date <= ? AND status NOT IN ('Admitted','Rejected','Lost')",
      whereArgs: [today],
      orderBy: 'next_follow_up_date',
    );
  }

  Future<void> saveTask(Map<String, Object?> row, {int? id}) async {
    final db = await _helper.database;
    if (db == null) throw StateError('Database is unavailable.');
    final now = DateTime.now().toIso8601String();
    final data = {...row, 'updated_at': now};
    if (id == null) {
      data['created_at'] = now;
      await db.insert(DatabaseConstants.tableTasks, data);
    } else {
      await db.update(
        DatabaseConstants.tableTasks,
        data,
        where: 'id=?',
        whereArgs: [id],
      );
    }
  }

  Future<void> setTaskStatus(int id, String status) async {
    final db = await _helper.database;
    if (db == null) throw StateError('Database is unavailable.');
    await db.update(
      DatabaseConstants.tableTasks,
      {'status': status, 'updated_at': DateTime.now().toIso8601String()},
      where: 'id=?',
      whereArgs: [id],
    );
  }

  Future<void> saveDuty(Map<String, Object?> row, {int? id}) async {
    final db = await _helper.database;
    if (db == null) throw StateError('Database is unavailable.');
    final start = row['start_time'] as String;
    final end = row['end_time'] as String;
    if (start.compareTo(end) >= 0)
      throw ArgumentError('End time must be after start time.');
    final day = row['weekday'];
    final recurrence = row['recurrence'];
    final clashes = await db.rawQuery(
      '''SELECT d.id, s.name AS staff_name FROM ${DatabaseConstants.tableDuties} d
      JOIN ${DatabaseConstants.tableTeachers} s ON s.id=d.assigned_staff_id
      WHERE d.active=1 AND d.assigned_staff_id=? AND (? IS NULL OR d.recurrence='Daily' OR d.weekday=?)
      AND d.start_time < ? AND d.end_time > ? AND (? IS NULL OR d.id<>?)
      AND (?='Daily' OR d.recurrence='Daily' OR d.weekday=?)''',
      [row['assigned_staff_id'], day, day, end, start, id, id, recurrence, day],
    );
    if (clashes.isNotEmpty)
      throw StateError(
        'Duty clashes with another duty assigned to this staff member.',
      );
    if (id == null)
      await db.insert(DatabaseConstants.tableDuties, {
        ...row,
        'created_at': DateTime.now().toIso8601String(),
      });
    else
      await db.update(
        DatabaseConstants.tableDuties,
        row,
        where: 'id=?',
        whereArgs: [id],
      );
  }

  Future<void> archiveDuty(int id) async {
    final db = await _helper.database;
    if (db == null) throw StateError('Database is unavailable.');
    await db.update(
      DatabaseConstants.tableDuties,
      {'active': 0},
      where: 'id=?',
      whereArgs: [id],
    );
  }

  Future<int> saveInquiry(Map<String, Object?> row, {int? id}) async {
    final db = await _helper.database;
    if (db == null) throw StateError('Database is unavailable.');
    final now = DateTime.now().toIso8601String();
    if (id == null)
      return db.insert(DatabaseConstants.tableAdmissionInquiries, {
        ...row,
        'created_at': now,
        'updated_at': now,
      });
    await db.update(
      DatabaseConstants.tableAdmissionInquiries,
      {...row, 'updated_at': now},
      where: 'id=? AND converted_student_id IS NULL',
      whereArgs: [id],
    );
    return id;
  }

  Future<void> addFollowup(
    int inquiryId,
    String notes,
    String date,
    String? nextDate,
  ) async {
    final db = await _helper.database;
    if (db == null) throw StateError('Database is unavailable.');
    await db.transaction((txn) async {
      await txn.insert(DatabaseConstants.tableInquiryFollowups, {
        'inquiry_id': inquiryId,
        'follow_up_date': date,
        'notes': notes,
        'next_follow_up_date': nextDate,
        'created_at': DateTime.now().toIso8601String(),
      });
      await txn.update(
        DatabaseConstants.tableAdmissionInquiries,
        {
          'next_follow_up_date': nextDate,
          'updated_at': DateTime.now().toIso8601String(),
        },
        where: 'id=?',
        whereArgs: [inquiryId],
      );
    });
  }

  Future<List<Map<String, Object?>>> followups(int inquiryId) async {
    final db = await _helper.database;
    if (db == null) return [];
    return db.query(
      DatabaseConstants.tableInquiryFollowups,
      where: 'inquiry_id=?',
      whereArgs: [inquiryId],
      orderBy: 'follow_up_date DESC,id DESC',
    );
  }

  Future<bool> markConverted(int inquiryId, int studentId) async {
    final db = await _helper.database;
    if (db == null) throw StateError('Database is unavailable.');
    final count = await db.update(
      DatabaseConstants.tableAdmissionInquiries,
      {
        'status': 'Admitted',
        'converted_student_id': studentId,
        'converted_at': DateTime.now().toIso8601String(),
        'next_follow_up_date': null,
        'updated_at': DateTime.now().toIso8601String(),
      },
      where: 'id=? AND converted_student_id IS NULL',
      whereArgs: [inquiryId],
    );
    return count == 1;
  }

  Future<Map<String, List<Map<String, Object?>>>> inquiryReports() async {
    final db = await _helper.database;
    if (db == null) return {};
    final result = <String, List<Map<String, Object?>>>{};
    for (final field in ['status', 'source', 'class_wanted']) {
      result[field] = await db.rawQuery(
        'SELECT $field AS label, COUNT(*) AS total FROM ${DatabaseConstants.tableAdmissionInquiries} GROUP BY $field ORDER BY total DESC',
      );
    }
    return result;
  }
}
