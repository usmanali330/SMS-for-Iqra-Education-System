import 'package:sqflite/sqflite.dart';
import '../database/database_helper.dart';
import '../database/database_constants.dart';
import '../models/notice_model.dart';

class NoticeRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  Future<int> insertNotice(NoticeModel notice) async {
    final db = await _dbHelper.database;
    if (db == null) return 0;
    return await db.insert(DatabaseConstants.tableNotices, notice.toMap());
  }

  Future<int> getNoticeCount() async {
    final db = await _dbHelper.database;
    if (db == null) return 3; // Mock count for Web
    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM ${DatabaseConstants.tableNotices}',
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<List<NoticeModel>> getNoticesPage({int limit = 25, int offset = 0}) async {
    final db = await _dbHelper.database;
    if (db == null) {
      // Web Fallback: Mock Data
      return [
        NoticeModel(
          id: 1,
          title: 'School Reopening',
          description: 'The school will reopen on Monday after the winter break.',
          category: 'Academic',
          createdBy: 'Admin',
          createdDate: DateTime.now().subtract(const Duration(days: 2)).toIso8601String(),
        ),
        NoticeModel(
          id: 2,
          title: 'Annual Sports Day',
          description: 'The annual sports day will be held on the 15th of next month.',
          category: 'Events',
          createdBy: 'Admin',
          createdDate: DateTime.now().subtract(const Duration(days: 5)).toIso8601String(),
        ),
        NoticeModel(
          id: 3,
          title: 'Fee Reminder',
          description: 'Please clear your outstanding dues by the end of this week.',
          category: 'Finance',
          createdBy: 'Accountant',
          createdDate: DateTime.now().subtract(const Duration(days: 1)).toIso8601String(),
        ),
      ];
    }
    final List<Map<String, dynamic>> maps = await db.query(
      DatabaseConstants.tableNotices,
      orderBy: '${DatabaseConstants.colId} DESC',
      limit: limit,
      offset: offset,
    );
    return List.generate(maps.length, (i) => NoticeModel.fromMap(maps[i]));
  }

  Future<List<NoticeModel>> getAllNotices() => getNoticesPage(limit: 500, offset: 0);

  Future<int> updateNotice(NoticeModel notice) async {
    final db = await _dbHelper.database;
    if (db == null) return 0;
    return await db.update(
      DatabaseConstants.tableNotices,
      notice.toMap(),
      where: '${DatabaseConstants.colId} = ?',
      whereArgs: [notice.id],
    );
  }

  Future<int> deleteNotice(int id) async {
    final db = await _dbHelper.database;
    if (db == null) return 0;
    return await db.delete(
      DatabaseConstants.tableNotices,
      where: '${DatabaseConstants.colId} = ?',
      whereArgs: [id],
    );
  }
}
