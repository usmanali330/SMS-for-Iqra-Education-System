import '../database/database_constants.dart';
import '../database/database_helper.dart';
import '../models/homework_model.dart';

class HomeworkRepository {
  final _helper = DatabaseHelper();
  Future<List<HomeworkModel>> list({
    required String date,
    int? classId,
    String? section,
  }) async {
    final db = await _helper.database;
    if (db == null) return [];
    final where = ['h.assigned_date=?'];
    final args = <Object?>[date];
    if (classId != null) {
      where.add('h.class_id=?');
      args.add(classId);
    }
    if (section != null) {
      where.add('h.section=?');
      args.add(section);
    }
    final rows = await db.rawQuery(
      'SELECT h.*,c.class_name,s.subject_name,t.name AS teacher_name FROM ${DatabaseConstants.tableHomework} h JOIN ${DatabaseConstants.tableClasses} c ON c.id=h.class_id JOIN ${DatabaseConstants.tableSubjects} s ON s.id=h.subject_id JOIN ${DatabaseConstants.tableTeachers} t ON t.id=h.teacher_id WHERE ${where.join(' AND ')} ORDER BY c.class_name,h.section,s.subject_name',
      args,
    );
    return rows.map(HomeworkModel.fromMap).toList();
  }

  Future<int> save(HomeworkModel homework) async {
    final db = await _helper.database;
    if (db == null) throw StateError('Database unavailable');
    final values = homework.toMap()
      ..['updated_at'] = DateTime.now().toIso8601String();
    if (homework.id == null) {
      values['created_at'] = DateTime.now().toIso8601String();
      return db.insert(DatabaseConstants.tableHomework, values);
    }
    final count = await db.update(
      DatabaseConstants.tableHomework,
      values,
      where: 'id=?',
      whereArgs: [homework.id],
    );
    if (count != 1) throw StateError('Homework record missing');
    return homework.id!;
  }

  Future<void> setStatus(int id, String status) async {
    if (!['Assigned', 'Checked'].contains(status))
      throw ArgumentError('Invalid homework status');
    final db = await _helper.database;
    if (db == null) throw StateError('Database unavailable');
    final count = await db.update(
      DatabaseConstants.tableHomework,
      {'status': status, 'updated_at': DateTime.now().toIso8601String()},
      where: 'id=?',
      whereArgs: [id],
    );
    if (count != 1) throw StateError('Homework record missing');
  }

  Future<List<HomeworkModel>> history({
    required int classId,
    required String section,
  }) async {
    final db = await _helper.database;
    if (db == null) return [];
    final rows = await db.rawQuery(
      'SELECT h.*,c.class_name,s.subject_name,t.name AS teacher_name FROM ${DatabaseConstants.tableHomework} h JOIN ${DatabaseConstants.tableClasses} c ON c.id=h.class_id JOIN ${DatabaseConstants.tableSubjects} s ON s.id=h.subject_id JOIN ${DatabaseConstants.tableTeachers} t ON t.id=h.teacher_id WHERE h.class_id=? AND h.section=? ORDER BY h.assigned_date DESC,h.id DESC',
      [classId, section],
    );
    return rows.map(HomeworkModel.fromMap).toList();
  }
}
