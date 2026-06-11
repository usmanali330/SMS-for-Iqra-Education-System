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

  Future<List<NotificationModel>> getAllNotifications() async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      DatabaseConstants.tableNotifications,
      orderBy: '${DatabaseConstants.colCreatedAt} DESC',
    );
    return List.generate(maps.length, (i) => NotificationModel.fromMap(maps[i]));
  }

  Future<List<NotificationModel>> getNotificationsByUser(int userId) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      DatabaseConstants.tableNotifications,
      where: '${DatabaseConstants.colNotificationUserId} = ?',
      whereArgs: [userId],
      orderBy: '${DatabaseConstants.colCreatedAt} DESC',
    );
    return List.generate(maps.length, (i) => NotificationModel.fromMap(maps[i]));
  }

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
