import '../database/database_helper.dart';
import '../database/database_constants.dart';
import '../models/date_sheet_model.dart';

class DateSheetRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  Future<int> insertDateSheet(DateSheetModel dateSheet) async {
    final db = await _dbHelper.database;
    if (db == null) return 0;
    return await db.insert(DatabaseConstants.tableDateSheets, dateSheet.toMap());
  }

  Future<List<DateSheetModel>> getDateSheetByExam(int examId) async {
    final db = await _dbHelper.database;
    if (db == null) return [];
    final List<Map<String, dynamic>> maps = await db.query(
      DatabaseConstants.tableDateSheets,
      where: '${DatabaseConstants.colDateSheetExamId} = ?',
      whereArgs: [examId],
      orderBy: '${DatabaseConstants.colDateSheetDate} ASC',
    );
    return List.generate(maps.length, (i) => DateSheetModel.fromMap(maps[i]));
  }

  Future<int> updateDateSheet(DateSheetModel dateSheet) async {
    final db = await _dbHelper.database;
    if (db == null) return 0;
    return await db.update(
      DatabaseConstants.tableDateSheets,
      dateSheet.toMap(),
      where: '${DatabaseConstants.colId} = ?',
      whereArgs: [dateSheet.id],
    );
  }

  Future<int> deleteDateSheet(int id) async {
    final db = await _dbHelper.database;
    if (db == null) return 0;
    return await db.delete(
      DatabaseConstants.tableDateSheets,
      where: '${DatabaseConstants.colId} = ?',
      whereArgs: [id],
    );
  }
}
