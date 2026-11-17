import 'package:sqflite/sqflite.dart';
import '../database/database_helper.dart';
import '../database/database_constants.dart';
import '../models/subject_model.dart';

class SubjectRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  Future<int> insertSubject(SubjectModel subject) async {
    final db = await _dbHelper.database;
    if (db == null) return 0;
    return await db.insert(DatabaseConstants.tableSubjects, subject.toMap());
  }

  Future<List<SubjectModel>> getSubjectsByClass(int classId) async {
    final db = await _dbHelper.database;
    if (db == null) return [];
    final List<Map<String, dynamic>> maps = await db.query(
      DatabaseConstants.tableSubjects,
      where: '${DatabaseConstants.colSubjectClassId} = ?',
      whereArgs: [classId],
    );
    return List.generate(maps.length, (i) => SubjectModel.fromMap(maps[i]));
  }

  Future<int> getSubjectCount() async {
    final db = await _dbHelper.database;
    if (db == null) return 0;
    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM ${DatabaseConstants.tableSubjects}',
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<List<SubjectModel>> getSubjectsPage({int limit = 25, int offset = 0}) async {
    final db = await _dbHelper.database;
    if (db == null) return [];
    final List<Map<String, dynamic>> maps = await db.query(
      DatabaseConstants.tableSubjects,
      orderBy: '${DatabaseConstants.colSubjectName} ASC',
      limit: limit,
      offset: offset,
    );
    return List.generate(maps.length, (i) => SubjectModel.fromMap(maps[i]));
  }

  Future<List<SubjectModel>> getAllSubjects() => getSubjectsPage(limit: 500, offset: 0);

  Future<int> updateSubject(SubjectModel subject) async {
    final db = await _dbHelper.database;
    if (db == null) return 0;
    return await db.update(
      DatabaseConstants.tableSubjects,
      subject.toMap(),
      where: '${DatabaseConstants.colId} = ?',
      whereArgs: [subject.id],
    );
  }

  Future<int> deleteSubject(int id) async {
    final db = await _dbHelper.database;
    if (db == null) return 0;
    return db.transaction((txn) async {
      final links = <String, String>{
      'exams': DatabaseConstants.tableExams,
      'exam papers': DatabaseConstants.tableDateSheets,
      'marks': DatabaseConstants.tableMarks,
      'time table entries': DatabaseConstants.tableTimetable,
    };
    final blocking = <String>[];
    for (final entry in links.entries) {
      final rows = await txn.rawQuery(
        'SELECT COUNT(*) AS count FROM ${entry.value} WHERE '
        '${entry.value == DatabaseConstants.tableDateSheets ? DatabaseConstants.colDateSheetSubjectId : DatabaseConstants.colExamSubjectId} = ?',
        [id],
      );
      if ((rows.first['count'] as int? ?? 0) > 0) blocking.add(entry.key);
    }
      if (blocking.isNotEmpty) {
        throw StateError('Cannot delete subject: linked ${blocking.join(', ')} exist.');
      }
      return txn.delete(
        DatabaseConstants.tableSubjects,
        where: '${DatabaseConstants.colId} = ?',
        whereArgs: [id],
      );
    });
  }
}
