import 'package:sqflite/sqflite.dart';
import '../database/database_helper.dart';
import '../database/database_constants.dart';
import '../models/exam_model.dart';

class ExamRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  Future<int> insertExam(ExamModel exam) async {
    final db = await _dbHelper.database;
    return await db.insert(DatabaseConstants.tableExams, exam.toMap());
  }

  Future<List<ExamModel>> getAllExams() async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(DatabaseConstants.tableExams);
    return List.generate(maps.length, (i) => ExamModel.fromMap(maps[i]));
  }

  Future<List<ExamModel>> getExamsByClass(int classId) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      DatabaseConstants.tableExams,
      where: '${DatabaseConstants.colExamClassId} = ?',
      whereArgs: [classId],
    );
    return List.generate(maps.length, (i) => ExamModel.fromMap(maps[i]));
  }

  Future<int> updateExam(ExamModel exam) async {
    final db = await _dbHelper.database;
    return await db.update(
      DatabaseConstants.tableExams,
      exam.toMap(),
      where: '${DatabaseConstants.colId} = ?',
      whereArgs: [exam.id],
    );
  }

  Future<int> deleteExam(int id) async {
    final db = await _dbHelper.database;
    return await db.delete(
      DatabaseConstants.tableExams,
      where: '${DatabaseConstants.colId} = ?',
      whereArgs: [id],
    );
  }
}
