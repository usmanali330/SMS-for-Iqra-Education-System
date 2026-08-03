import 'package:sqflite/sqflite.dart';
import '../database/database_helper.dart';
import '../database/database_constants.dart';
import '../models/exam_model.dart';

class ExamRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  Future<int> insertExam(ExamModel exam) async {
    final db = await _dbHelper.database;
    if (db == null) return 0;
    return await db.insert(DatabaseConstants.tableExams, exam.toMap());
  }

  Future<int> getExamCount({String? query}) async {
    final db = await _dbHelper.database;
    if (db == null) return 3; // Mock count for Web
    final trimmed = query?.trim();
    if (trimmed == null || trimmed.isEmpty) {
      final result = await db.rawQuery(
        'SELECT COUNT(*) as count FROM ${DatabaseConstants.tableExams}',
      );
      return Sqflite.firstIntValue(result) ?? 0;
    }
    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM ${DatabaseConstants.tableExams} '
      'WHERE ${DatabaseConstants.colExamName} LIKE ?',
      ['%$trimmed%'],
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<List<ExamModel>> getExamsPage({int limit = 25, int offset = 0, String? query}) async {
    final db = await _dbHelper.database;
    if (db == null) {
      // Web Fallback: Mock Data
      return [
        ExamModel(id: 1, examName: 'Mid-Term 2023', examType: 'Mid-Term', classId: 1, startDate: '2023-11-01', endDate: '2023-11-15', totalMarks: 100, passingMarks: 40),
        ExamModel(id: 2, examName: 'Final Exam 2023', examType: 'Final Exam', classId: 1, startDate: '2023-12-01', endDate: '2023-12-15', totalMarks: 100, passingMarks: 40),
        ExamModel(id: 3, examName: 'Monthly Test Oct', examType: 'Monthly Test', classId: 1, startDate: '2023-10-01', endDate: '2023-10-05', totalMarks: 100, passingMarks: 40),
      ];
    }
    final trimmed = query?.trim();
    final List<Map<String, dynamic>> maps;
    if (trimmed == null || trimmed.isEmpty) {
      maps = await db.query(
        DatabaseConstants.tableExams,
        orderBy: '${DatabaseConstants.colId} DESC',
        limit: limit,
        offset: offset,
      );
    } else {
      maps = await db.query(
        DatabaseConstants.tableExams,
        where: '${DatabaseConstants.colExamName} LIKE ?',
        whereArgs: ['%$trimmed%'],
        orderBy: '${DatabaseConstants.colId} DESC',
        limit: limit,
        offset: offset,
      );
    }
    return List.generate(maps.length, (i) => ExamModel.fromMap(maps[i]));
  }

  Future<List<ExamModel>> getAllExams() => getExamsPage(limit: 500, offset: 0);

  Future<ExamModel?> getExamById(int id) async {
    final db = await _dbHelper.database;
    if (db == null) return null;
    final maps = await db.query(
      DatabaseConstants.tableExams,
      where: '${DatabaseConstants.colId} = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return ExamModel.fromMap(maps.first);
  }

  Future<List<ExamModel>> getExamsByClass(int classId) async {
    final db = await _dbHelper.database;
    if (db == null) {
      return [
        ExamModel(id: 1, examName: 'Mid-Term 2023', examType: 'Mid-Term', classId: classId, startDate: '2023-11-01', endDate: '2023-11-15', totalMarks: 100, passingMarks: 40),
      ];
    }
    final List<Map<String, dynamic>> maps = await db.query(
      DatabaseConstants.tableExams,
      where: '${DatabaseConstants.colExamClassId} = ?',
      whereArgs: [classId],
    );
    return List.generate(maps.length, (i) => ExamModel.fromMap(maps[i]));
  }

  Future<int> updateExam(ExamModel exam) async {
    final db = await _dbHelper.database;
    if (db == null) return 0;
    return await db.update(
      DatabaseConstants.tableExams,
      exam.toMap(),
      where: '${DatabaseConstants.colId} = ?',
      whereArgs: [exam.id],
    );
  }

  Future<int> deleteExam(int id) async {
    final db = await _dbHelper.database;
    if (db == null) return 0;
    return await db.delete(
      DatabaseConstants.tableExams,
      where: '${DatabaseConstants.colId} = ?',
      whereArgs: [id],
    );
  }
}
