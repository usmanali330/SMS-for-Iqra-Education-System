import '../database/database_helper.dart';
import '../database/database_constants.dart';
import '../models/promotion_model.dart';

class PromotionRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  Future<int> insertPromotion(PromotionModel promotion) async {
    final db = await _dbHelper.database;
    if (db == null) return 0;
    return await db.insert(
      DatabaseConstants.tablePromotions,
      promotion.toMap(),
    );
  }

  Future<List<PromotionModel>> getPromotionsByStudent(int studentId) async {
    final db = await _dbHelper.database;
    if (db == null) return [];
    final List<Map<String, dynamic>> maps = await db.query(
      DatabaseConstants.tablePromotions,
      where: '${DatabaseConstants.colPromotionStudentId} = ?',
      whereArgs: [studentId],
      orderBy: '${DatabaseConstants.colPromotionDate} DESC',
    );
    return List.generate(maps.length, (i) => PromotionModel.fromMap(maps[i]));
  }
}
