import '../database/database_helper.dart';
import '../database/database_constants.dart';
import '../models/grade_model.dart';

class GradeRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  Future<int> insertGrade(GradeModel grade) async {
    final db = await _dbHelper.database;
    if (db == null) return 0;
    return await db.insert(DatabaseConstants.tableGrades, grade.toMap());
  }

  Future<List<GradeModel>> getAllGrades() async {
    final db = await _dbHelper.database;
    if (db == null) return [];
    final List<Map<String, dynamic>> maps = await db.query(
      DatabaseConstants.tableGrades,
      orderBy: '${DatabaseConstants.colGradeMinPercentage} DESC',
    );
    return List.generate(maps.length, (i) => GradeModel.fromMap(maps[i]));
  }

  Future<int> updateGrade(GradeModel grade) async {
    final db = await _dbHelper.database;
    if (db == null) return 0;
    return await db.update(
      DatabaseConstants.tableGrades,
      grade.toMap(),
      where: '${DatabaseConstants.colId} = ?',
      whereArgs: [grade.id],
    );
  }

  Future<int> deleteGrade(int id) async {
    final db = await _dbHelper.database;
    if (db == null) return 0;
    return await db.delete(
      DatabaseConstants.tableGrades,
      where: '${DatabaseConstants.colId} = ?',
      whereArgs: [id],
    );
  }
}
