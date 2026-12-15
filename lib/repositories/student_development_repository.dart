import '../database/database_constants.dart';
import '../database/database_helper.dart';
import '../models/discipline_incident_model.dart';
import '../models/syllabus_topic_model.dart';

class StudentDevelopmentRepository {
  final _helper = DatabaseHelper();
  Future<List<SyllabusTopic>> topics({
    String? session,
    int? classId,
    int? subjectId,
    int? teacherId,
  }) async {
    final db = await _helper.database;
    if (db == null) return [];
    final w = <String>[];
    final a = <Object?>[];
    for (final f in [
      (session, 'session'),
      (classId, 'class_id'),
      (subjectId, 'subject_id'),
      (teacherId, 'teacher_id'),
    ]) {
      if (f.$1 != null) {
        w.add('s.${f.$2}=?');
        a.add(f.$1);
      }
    }
    final rows = await db.rawQuery(
      'SELECT s.*,c.class_name,u.subject_name,t.name AS teacher_name FROM ${DatabaseConstants.tableSyllabusTopics} s JOIN ${DatabaseConstants.tableClasses} c ON c.id=s.class_id JOIN ${DatabaseConstants.tableSubjects} u ON u.id=s.subject_id LEFT JOIN ${DatabaseConstants.tableTeachers} t ON t.id=s.teacher_id ${w.isEmpty ? '' : 'WHERE ${w.join(' AND ')}'} ORDER BY s.session DESC,c.class_name,u.subject_name,s.term,s.chapter,s.id',
      a,
    );
    return rows.map(SyllabusTopic.fromMap).toList();
  }

  Future<int> saveTopic(SyllabusTopic t) async {
    final db = await _helper.database;
    if (db == null) throw StateError('Database unavailable');
    final data = <String, Object?>{
      'session': t.session,
      'class_id': t.classId,
      'subject_id': t.subjectId,
      'term': t.term,
      'chapter': t.chapter,
      'topic': t.topic,
      'teacher_id': t.teacherId,
      'planned_date': t.plannedDate,
      'completion_date': t.completionDate,
      'status': t.status,
      'remarks': t.remarks,
    };
    if (t.id == null)
      return db.insert(DatabaseConstants.tableSyllabusTopics, data);
    await db.update(
      DatabaseConstants.tableSyllabusTopics,
      data,
      where: 'id=?',
      whereArgs: [t.id],
    );
    return t.id!;
  }

  Future<void> updateTopicStatus(
    int id,
    String status, {
    String? completionDate,
    String? remarks,
  }) async {
    final db = await _helper.database;
    if (db == null) throw StateError('Database unavailable');
    if (!['Pending', 'In Progress', 'Completed'].contains(status))
      throw ArgumentError('Invalid topic status');
    await db.update(
      DatabaseConstants.tableSyllabusTopics,
      {
        'status': status,
        'completion_date': status == 'Completed'
            ? (completionDate ??
                  DateTime.now().toIso8601String().substring(0, 10))
            : null,
        'remarks': remarks,
      },
      where: 'id=?',
      whereArgs: [id],
    );
  }

  Future<int> copySession(String from, String to) async {
    if (from == to || to.trim().isEmpty)
      throw ArgumentError('Choose a different target session');
    final db = await _helper.database;
    if (db == null) throw StateError('Database unavailable');
    return db.transaction((txn) async {
      final rows = await txn.query(
        DatabaseConstants.tableSyllabusTopics,
        where: 'session=?',
        whereArgs: [from],
      );
      var count = 0;
      for (final r in rows) {
        await txn.insert(DatabaseConstants.tableSyllabusTopics, {
          ...r..remove('id'),
          'session': to,
          'completion_date': null,
          'status': 'Pending',
        });
        count++;
      }
      return count;
    });
  }

  Future<Map<String, Object?>> syllabusProgress({
    required int teacherId,
  }) async {
    final db = await _helper.database;
    if (db == null) return {};
    final rows = await db.rawQuery(
      'SELECT COUNT(*) total,SUM(CASE WHEN status="Completed" THEN 1 ELSE 0 END) completed FROM ${DatabaseConstants.tableSyllabusTopics} WHERE teacher_id=?',
      [teacherId],
    );
    return rows.first;
  }

  Future<List<DisciplineIncident>> incidents({
    int? studentId,
    int? classId,
    String? status,
  }) async {
    final db = await _helper.database;
    if (db == null) return [];
    final w = <String>[];
    final a = <Object?>[];
    if (studentId != null) {
      w.add('d.student_id=?');
      a.add(studentId);
    }
    if (classId != null) {
      w.add('d.class_id=?');
      a.add(classId);
    }
    if (status != null) {
      w.add('d.status=?');
      a.add(status);
    }
    final rows = await db.rawQuery(
      'SELECT d.*,s.first_name || \' \' || COALESCE(s.last_name,\'\') student_name,c.class_name FROM ${DatabaseConstants.tableDisciplineIncidents} d JOIN ${DatabaseConstants.tableStudents} s ON s.id=d.student_id LEFT JOIN ${DatabaseConstants.tableClasses} c ON c.id=d.class_id ${w.isEmpty ? '' : 'WHERE ${w.join(' AND ')}'} ORDER BY d.incident_date DESC,d.id DESC',
      a,
    );
    return rows.map(DisciplineIncident.fromMap).toList();
  }

  Future<int> saveIncident(Map<String, Object?> v) async {
    final db = await _helper.database;
    if (db == null) throw StateError('Database unavailable');
    return db.insert(DatabaseConstants.tableDisciplineIncidents, v);
  }

  Future<void> resolveIncident(int id) async {
    final db = await _helper.database;
    if (db == null) throw StateError('Database unavailable');
    await db.update(
      DatabaseConstants.tableDisciplineIncidents,
      {'status': 'Resolved', 'resolved_at': DateTime.now().toIso8601String()},
      where: 'id=?',
      whereArgs: [id],
    );
  }

  Future<int> createFineFee({
    required int incidentId,
    required int studentId,
    required int classId,
    required int amount,
    required String date,
  }) async {
    if (amount <= 0) throw ArgumentError('Fine must be positive');
    final db = await _helper.database;
    if (db == null) throw StateError('Database unavailable');
    return db.transaction((txn) async {
      final i = await txn.query(
        DatabaseConstants.tableDisciplineIncidents,
        where: 'id=? AND fine_confirmed=0 AND fine_amount>0 AND fee_id IS NULL',
        whereArgs: [incidentId],
        limit: 1,
      );
      if (i.isEmpty)
        throw StateError('Fine already charged or incident not eligible');
      final feeId = await txn.insert(DatabaseConstants.tableFees, {
        'student_id': studentId,
        'fee_type': 'Discipline fine',
        'amount': amount / 100,
        'due_date': date,
        'payment_status': 'Pending',
      });
      await txn.update(
        DatabaseConstants.tableDisciplineIncidents,
        {'fine_confirmed': 1, 'fee_id': feeId},
        where: 'id=?',
        whereArgs: [incidentId],
      );
      return feeId;
    });
  }
}
