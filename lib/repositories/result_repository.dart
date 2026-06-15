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

  Future<ResultModel?> getResultByStudentAndExam(int studentId, int examId) async {
    final db = await _dbHelper.database;
    if (db == null) return null;
    final List<Map<String, dynamic>> maps = await db.query(
      DatabaseConstants.tableResults,
      where: '${DatabaseConstants.colResultStudentId} = ? AND ${DatabaseConstants.colResultExamId} = ?',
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
}
