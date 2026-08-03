import 'package:sqflite/sqflite.dart';

import '../database/database_helper.dart';
import '../database/database_constants.dart';
import '../models/result_model.dart';

class ResultRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  Future<int> insertResult(ResultModel result) async {
    final db = await _dbHelper.database;
    if (db == null) return 0;
    return await db.insert(DatabaseConstants.tableResults, result.toMap());
  }

  Future<ResultModel?> getResultByStudentAndExam(
    int studentId,
    int examId,
  ) async {
    final db = await _dbHelper.database;
    if (db == null) return null;
    final List<Map<String, dynamic>> maps = await db.query(
      DatabaseConstants.tableResults,
      where:
          '${DatabaseConstants.colResultStudentId} = ? AND ${DatabaseConstants.colResultExamId} = ?',
      whereArgs: [studentId, examId],
    );
    if (maps.isNotEmpty) {
      return ResultModel.fromMap(maps.first);
    }
    return null;
  }

  Future<List<ResultModel>> getResultsByExam(int examId) async {
    final db = await _dbHelper.database;
    if (db == null) return [];
    final List<Map<String, dynamic>> maps = await db.query(
      DatabaseConstants.tableResults,
      where: '${DatabaseConstants.colResultExamId} = ?',
      whereArgs: [examId],
      orderBy: '${DatabaseConstants.colResultRank} ASC',
    );
    return List.generate(maps.length, (i) => ResultModel.fromMap(maps[i]));
  }

  Future<int> updateResult(ResultModel result) async {
    final db = await _dbHelper.database;
    if (db == null) return 0;
    return await db.update(
      DatabaseConstants.tableResults,
      result.toMap(),
      where: '${DatabaseConstants.colId} = ?',
      whereArgs: [result.id],
    );
  }

  Future<int> deleteResultByStudentAndExam(int studentId, int examId) async {
    final db = await _dbHelper.database;
    if (db == null) return 0;
    return await db.delete(
      DatabaseConstants.tableResults,
      where:
          '${DatabaseConstants.colResultStudentId} = ? AND ${DatabaseConstants.colResultExamId} = ?',
      whereArgs: [studentId, examId],
    );
  }

  Future<void> upsertResults(List<ResultModel> results) async {
    final db = await _dbHelper.database;
    if (db == null || results.isEmpty) return;

    await db.transaction((txn) async {
      for (final result in results) {
        final map = Map<String, dynamic>.from(result.toMap())..remove('id');
        final updated = await txn.update(
          DatabaseConstants.tableResults,
          map,
          where:
              '${DatabaseConstants.colResultStudentId} = ? AND ${DatabaseConstants.colResultExamId} = ?',
          whereArgs: [result.studentId, result.examId],
        );
        if (updated == 0) {
          await txn.insert(
            DatabaseConstants.tableResults,
            map,
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }
      }
    });
  }
}
