import 'package:sqflite/sqflite.dart';
import '../database/database_helper.dart';
import '../database/database_constants.dart';
import '../models/notification_model.dart';

class NotificationRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  Future<int> insertNotification(NotificationModel notification) async {
    final db = await _dbHelper.database;
    final data = Map<String, dynamic>.from(notification.toMap())..remove('id');
    return await db.insert(DatabaseConstants.tableNotifications, data);
  }

  Future<int> getNotificationCount({int? userId}) async {
    final db = await _dbHelper.database;
    if (userId == null) {
      final result = await db.rawQuery(
        'SELECT COUNT(*) as count FROM ${DatabaseConstants.tableNotifications}',
      );
      return Sqflite.firstIntValue(result) ?? 0;
    }
    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM ${DatabaseConstants.tableNotifications} '
      'WHERE ${DatabaseConstants.colNotificationUserId} = ?',
      [userId],
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<List<NotificationModel>> getNotificationsPage({
    int limit = 25,
    int offset = 0,
    int? userId,
  }) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps;
    if (userId == null) {
      maps = await db.query(
        DatabaseConstants.tableNotifications,
        orderBy: '${DatabaseConstants.colCreatedAt} DESC',
        limit: limit,
        offset: offset,
      );
    } else {
      maps = await db.query(
        DatabaseConstants.tableNotifications,
        where: '${DatabaseConstants.colNotificationUserId} = ?',
        whereArgs: [userId],
        orderBy: '${DatabaseConstants.colCreatedAt} DESC',
        limit: limit,
        offset: offset,
      );
    }
    return List.generate(maps.length, (i) => NotificationModel.fromMap(maps[i]));
  }

  Future<List<NotificationModel>> getAllNotifications() =>
      getNotificationsPage(limit: 500, offset: 0);

  Future<List<NotificationModel>> getNotificationsByUser(int userId, {int? limit, int? offset}) =>
      getNotificationsPage(userId: userId, limit: limit ?? 25, offset: offset ?? 0);

  Future<int> markAsRead(int id) async {
    final db = await _dbHelper.database;
    return await db.update(
      DatabaseConstants.tableNotifications,
      {DatabaseConstants.colNotificationIsRead: 1},
      where: '${DatabaseConstants.colId} = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteNotification(int id) async {
    final db = await _dbHelper.database;
    return await db.delete(
      DatabaseConstants.tableNotifications,
      where: '${DatabaseConstants.colId} = ?',
      whereArgs: [id],
    );
  }
}
