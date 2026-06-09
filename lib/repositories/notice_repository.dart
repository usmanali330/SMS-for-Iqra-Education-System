import 'package:sqflite/sqflite.dart';
import '../database/database_helper.dart';
import '../database/database_constants.dart';
import '../models/notice_model.dart';

class NoticeRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  Future<int> insertNotice(NoticeModel notice) async {
    final db = await _dbHelper.database;
    return await db.insert(DatabaseConstants.tableNotices, notice.toMap());
  }

  Future<List<NoticeModel>> getAllNotices() async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      DatabaseConstants.tableNotices,
      orderBy: '${DatabaseConstants.colId} DESC',
    );
    return List.generate(maps.length, (i) => NoticeModel.fromMap(maps[i]));
  }

  Future<int> updateNotice(NoticeModel notice) async {
    final db = await _dbHelper.database;
    return await db.update(
      DatabaseConstants.tableNotices,
      notice.toMap(),
      where: '${DatabaseConstants.colId} = ?',
      whereArgs: [notice.id],
    );
  }

  Future<int> deleteNotice(int id) async {
    final db = await _dbHelper.database;
    return await db.delete(
      DatabaseConstants.tableNotices,
      where: '${DatabaseConstants.colId} = ?',
      whereArgs: [id],
    );
  }
}
