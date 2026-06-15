import '../database/database_helper.dart';
import '../database/database_constants.dart';
import '../models/exam_eligibility_model.dart';

class ExamEligibilityRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  Future<int> insertEligibility(ExamEligibilityModel eligibility) async {
    final db = await _dbHelper.database;
    if (db == null) return 0;
    return await db.insert(
      DatabaseConstants.tableExamEligibility,
      eligibility.toMap(),
    );
  }

  Future<List<ExamEligibilityModel>> getEligibilityByExam(int examId) async {
    final db = await _dbHelper.database;
    if (db == null) return [];
    final List<Map<String, dynamic>> maps = await db.query(
      DatabaseConstants.tableExamEligibility,
      where: '${DatabaseConstants.colEligibilityExamId} = ?',
      whereArgs: [examId],
    );
    return List.generate(maps.length, (i) => ExamEligibilityModel.fromMap(maps[i]));
  }

  Future<ExamEligibilityModel?> getStudentEligibility(int examId, int studentId) async {
    final db = await _dbHelper.database;
    if (db == null) return null;
    final List<Map<String, dynamic>> maps = await db.query(
      DatabaseConstants.tableExamEligibility,
      where: '${DatabaseConstants.colEligibilityExamId} = ? AND ${DatabaseConstants.colEligibilityStudentId} = ?',
      whereArgs: [examId, studentId],
    );
    if (maps.isEmpty) return null;
    return ExamEligibilityModel.fromMap(maps.first);
  }

  Future<int> updateEligibility(ExamEligibilityModel eligibility) async {
    final db = await _dbHelper.database;
    if (db == null) return 0;
    return await db.update(
      DatabaseConstants.tableExamEligibility,
      eligibility.toMap(),
      where: '${DatabaseConstants.colId} = ?',
      whereArgs: [eligibility.id],
    );
  }

  Future<int> saveEligibility(ExamEligibilityModel eligibility) async {
    final existing = await getStudentEligibility(eligibility.examId, eligibility.studentId);
    if (existing != null) {
      return await updateEligibility(eligibility.copyWith(id: existing.id));
    } else {
      return await insertEligibility(eligibility);
    }
  }
}
