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

  Future<int> applyPromotion(PromotionModel promotion) async {
    final db = await _dbHelper.database;
    if (db == null) return 0;
    return db.transaction((txn) async {
      final studentRows = await txn.query(
        DatabaseConstants.tableStudents,
        columns: [DatabaseConstants.colStudentClassId],
        where: '${DatabaseConstants.colId} = ?',
        whereArgs: [promotion.studentId],
        limit: 1,
      );
      if (studentRows.isEmpty || promotion.newClassId == null) {
        throw StateError('The student or destination class is no longer available.');
      }
      final oldClassId = studentRows.first[DatabaseConstants.colStudentClassId] as int?;
      final destinationRows = await txn.query(
        DatabaseConstants.tableClasses,
        columns: [DatabaseConstants.colId],
        where: '${DatabaseConstants.colId} = ?',
        whereArgs: [promotion.newClassId],
        limit: 1,
      );
      if (destinationRows.isEmpty || oldClassId != promotion.oldClassId || oldClassId == promotion.newClassId) {
        throw StateError('The class selection changed. Refresh and try again.');
      }
      if (oldClassId != promotion.newClassId) {
        final existingRolls = await txn.query(
          DatabaseConstants.tableStudents,
          columns: [DatabaseConstants.colStudentRollNo],
          where: '${DatabaseConstants.colStudentClassId} = ? AND ${DatabaseConstants.colStudentRollNo} IS NOT NULL',
          whereArgs: [promotion.newClassId],
        );
        final occupied = existingRolls.map((row) => row[DatabaseConstants.colStudentRollNo].toString()).toSet();
        var nextRoll = 1;
        while (occupied.contains('$nextRoll')) {
          nextRoll++;
        }
        await txn.update(
          DatabaseConstants.tableStudents,
          {
            DatabaseConstants.colStudentClassId: promotion.newClassId,
            DatabaseConstants.colStudentRollNo: '$nextRoll',
          },
          where: '${DatabaseConstants.colId} = ?',
          whereArgs: [promotion.studentId],
        );
      }
      final data = Map<String, dynamic>.from(promotion.toMap())
        ..remove('id')
        ..[DatabaseConstants.colPromotionOldClassId] = oldClassId
        ..[DatabaseConstants.colPromotionBy] = 'Admin';
      return txn.insert(DatabaseConstants.tablePromotions, data);
    });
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

  Future<List<PromotionModel>> getAllPromotions({int limit = 500}) async {
    final db = await _dbHelper.database;
    if (db == null) return [];
    final rows = await db.query(
      DatabaseConstants.tablePromotions,
      orderBy: '${DatabaseConstants.colPromotionDate} DESC',
      limit: limit,
    );
    return rows.map(PromotionModel.fromMap).toList();
  }
}
