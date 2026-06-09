import 'package:sqflite/sqflite.dart';
import '../database/database_helper.dart';
import '../database/database_constants.dart';
import '../models/marks_model.dart';

class MarksRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  Future<int> insertMarks(MarksModel marks) async {
    final db = await _dbHelper.database;
    return await db.insert(DatabaseConstants.tableMarks, marks.toMap());
  }

  Future<void> bulkInsertMarks(List<MarksModel> list) async {
    final db = await _dbHelper.database;
    Batch batch = db.batch();
    for (var item in list) {
      batch.insert(DatabaseConstants.tableMarks, item.toMap());
    }
    await batch.commit(noResult: true);
  }

  Future<List<MarksModel>> getMarksByExamAndStudent(int examId, int studentId) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      DatabaseConstants.tableMarks,
      where: '${DatabaseConstants.colMarksExamId} = ? AND ${DatabaseConstants.colMarksStudentId} = ?',
      whereArgs: [examId, studentId],
    );
    return List.generate(maps.length, (i) => MarksModel.fromMap(maps[i]));
  }

  Future<List<MarksModel>> getMarksByExamAndSubject(int examId, int subjectId) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      DatabaseConstants.tableMarks,
      where: '${DatabaseConstants.colMarksExamId} = ? AND ${DatabaseConstants.colMarksSubjectId} = ?',
      whereArgs: [examId, subjectId],
    );
    return List.generate(maps.length, (i) => MarksModel.fromMap(maps[i]));
  }

  Future<int> updateMarks(MarksModel marks) async {
    final db = await _dbHelper.database;
    return await db.update(
      DatabaseConstants.tableMarks,
      marks.toMap(),
      where: '${DatabaseConstants.colId} = ?',
      whereArgs: [marks.id],
    );
  }
}
