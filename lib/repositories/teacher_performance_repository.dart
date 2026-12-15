import 'dart:convert';
import 'package:sqflite/sqflite.dart';
import '../database/database_constants.dart';
import '../database/database_helper.dart';

class TeacherPerformanceRepository {
  final _helper = DatabaseHelper();
  Future<List<Map<String, Object?>>> criteria() async {
    final db = await _helper.database;
    if (db == null) return [];
    return db.query(
      DatabaseConstants.tableTeacherCriteria,
      where: 'active=1',
      orderBy: 'id',
    );
  }

  Future<void> saveCriteria(List<Map<String, Object?>> rows) async {
    final db = await _helper.database;
    if (db == null) throw StateError('Database unavailable');
    await db.transaction((txn) async {
      for (final r in rows) {
        final name = (r['name'] as String).trim(), weight = r['weight'] as int;
        if (name.isEmpty || weight < 0)
          throw ArgumentError(
            'Criteria names and non-negative weights are required',
          );
        await txn.insert(DatabaseConstants.tableTeacherCriteria, {
          'name': name,
          'weight': weight,
          'source': r['source'] ?? 'manual',
          'active': 1,
        }, conflictAlgorithm: ConflictAlgorithm.replace);
      }
    });
  }

  Future<Map<String, Object?>> autoData(
    int teacherId,
    String periodType,
    String period,
  ) async {
    final db = await _helper.database;
    if (db == null) return {};
    final p = periodType == 'Monthly' ? '$period-%' : '%';
    final attendance = await db.rawQuery(
      'SELECT COUNT(*) total, SUM(CASE WHEN lower(status)="present" THEN 1 ELSE 0 END) present FROM ${DatabaseConstants.tableAttendance} a JOIN ${DatabaseConstants.tableClasses} c ON c.id=a.class_id WHERE c.class_teacher=(SELECT name FROM ${DatabaseConstants.tableTeachers} WHERE id=?) AND a.date LIKE ?',
      [teacherId, p],
    );
    final syllabus = await db.rawQuery(
      'SELECT COUNT(*) total,SUM(CASE WHEN status="Completed" THEN 1 ELSE 0 END) completed FROM ${DatabaseConstants.tableSyllabusTopics} WHERE teacher_id=? AND (?="Term" OR planned_date LIKE ?)',
      [teacherId, periodType, p],
    );
    final results = await db.rawQuery(
      'SELECT AVG(r.percentage) average,COUNT(*) total FROM ${DatabaseConstants.tableResults} r JOIN ${DatabaseConstants.tableExams} e ON e.id=r.exam_id JOIN ${DatabaseConstants.tableClasses} c ON c.id=e.class_id WHERE c.class_teacher=(SELECT name FROM ${DatabaseConstants.tableTeachers} WHERE id=?) AND (?="Term" OR e.start_date LIKE ?)',
      [teacherId, periodType, p],
    );
    final homework = await db.rawQuery(
      'SELECT COUNT(*) total,SUM(CASE WHEN status="Checked" THEN 1 ELSE 0 END) checked FROM ${DatabaseConstants.tableHomework} WHERE teacher_id=? AND (?="Term" OR assigned_date LIKE ?)',
      [teacherId, periodType, p],
    );
    return {
      'attendance': attendance.first,
      'syllabus': syllabus.first,
      'results': results.first,
      'homework': homework.first,
    };
  }

  Future<List<Map<String, Object?>>> history(int teacherId) async {
    final db = await _helper.database;
    if (db == null) return [];
    return db.query(
      DatabaseConstants.tableTeacherEvaluations,
      where: 'teacher_id=?',
      whereArgs: [teacherId],
      orderBy: 'period DESC',
    );
  }

  Future<void> saveEvaluation({
    required int teacherId,
    required String periodType,
    required String period,
    required double? score,
    required String remarks,
    required Map<String, Object?> data,
  }) async {
    final db = await _helper.database;
    if (db == null) throw StateError('Database unavailable');
    await db.insert(DatabaseConstants.tableTeacherEvaluations, {
      'teacher_id': teacherId,
      'period_type': periodType,
      'period': period,
      'score': score,
      'remarks': remarks,
      'data_json': jsonEncode(data),
      'created_at': DateTime.now().toIso8601String(),
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }
}
