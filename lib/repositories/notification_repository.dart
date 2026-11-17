import 'package:sqflite/sqflite.dart';
import '../database/database_helper.dart';
import '../database/database_constants.dart';
import '../models/models.dart';

class NotificationRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  Future<int> insertNotification(AppNotification notification) async {
    final db = await _dbHelper.database;
    if (db == null) return 0;
    final data = notification.toJson();
    data.remove('id');
    return await db.insert(DatabaseConstants.tableNotifications, data);
  }

  Future<int> getNotificationCount({String? role, String? classId}) async {
    final db = await _dbHelper.database;
    if (db == null) return 0;

    String whereClause = '';
    List<dynamic> whereArgs = [];

    if (role != null || classId != null) {
      whereClause = "WHERE (LOWER(target_users) = 'all'";
      if (role != null) {
        whereClause += " OR LOWER(target_users) LIKE ?";
        whereArgs.add('%${role.toLowerCase()}%');
      }
      if (classId != null) {
        whereClause += " OR LOWER(target_users) LIKE ?";
        whereArgs.add('%${classId.toLowerCase()}%');
      }
      whereClause += ")";
    }

    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM ${DatabaseConstants.tableNotifications} $whereClause',
      whereArgs,
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<List<AppNotification>> getNotifications({
    int limit = 50,
    int offset = 0,
    String? role,
    String? classId,
  }) async {
    final db = await _dbHelper.database;
    if (db == null) return [];

    String? whereClause;
    List<dynamic> whereArgs = [];

    if (role != null || classId != null) {
      whereClause = "(LOWER(target_users) = 'all'";
      if (role != null) {
        whereClause += " OR LOWER(target_users) LIKE ?";
        whereArgs.add('%${role.toLowerCase()}%');
      }
      if (classId != null) {
        whereClause += " OR LOWER(target_users) LIKE ?";
        whereArgs.add('%${classId.toLowerCase()}%');
      }
      whereClause += ")";
    }

    final List<Map<String, dynamic>> maps = await db.query(
      DatabaseConstants.tableNotifications,
      where: whereClause,
      whereArgs: whereArgs,
      orderBy: 'created_date DESC',
      limit: limit,
      offset: offset,
    );

    return List.generate(maps.length, (i) => AppNotification.fromJson(maps[i]));
  }

  Future<int> markAsRead(String notificationId, String userId) async {
    final db = await _dbHelper.database;
    if (db == null) return 0;

    // Check if already marked as read
    final existing = await db.query(
      DatabaseConstants.tableNotificationReads,
      where: 'notification_id = ? AND user_id = ?',
      whereArgs: [notificationId, userId],
    );

    if (existing.isNotEmpty) return 0;

    return await db.insert(DatabaseConstants.tableNotificationReads, {
      'notification_id': notificationId,
      'user_id': userId,
      'read_date': DateTime.now().toIso8601String(),
    });
  }

  Future<int> markAsUnread(String notificationId, String userId) async {
    final db = await _dbHelper.database;
    if (db == null) return 0;
    return db.delete(
      DatabaseConstants.tableNotificationReads,
      where: '${DatabaseConstants.colReadNotificationId} = ? AND ${DatabaseConstants.colReadUserId} = ?',
      whereArgs: [notificationId, userId],
    );
  }

  Future<List<String>> getReadNotificationIds(String userId) async {
    final db = await _dbHelper.database;
    if (db == null) return [];

    final List<Map<String, dynamic>> maps = await db.query(
      DatabaseConstants.tableNotificationReads,
      columns: ['notification_id'],
      where: 'user_id = ?',
      whereArgs: [userId],
    );

    return maps.map((m) => m['notification_id'].toString()).toList();
  }

  Future<int> deleteNotification(String id) async {
    final db = await _dbHelper.database;
    if (db == null) return 0;
    return await db.delete(
      DatabaseConstants.tableNotifications,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<List<AppNotification>> getAllNotifications({
    int limit = 100,
    int offset = 0,
    String? search,
    String? category,
    String? priority,
  }) async {
    final db = await _dbHelper.database;
    if (db == null) return [];

    String? whereClause;
    List<dynamic> whereArgs = [];

    if (search != null || category != null || priority != null) {
      List<String> conditions = [];
      if (search != null) {
        conditions.add('(title LIKE ? OR description LIKE ?)');
        whereArgs.addAll(['%$search%', '%$search%']);
      }
      if (category != null) {
        conditions.add('category = ?');
        whereArgs.add(category);
      }
      if (priority != null) {
        conditions.add('priority = ?');
        whereArgs.add(priority);
      }
      whereClause = conditions.join(' AND ');
    }

    final List<Map<String, dynamic>> maps = await db.query(
      DatabaseConstants.tableNotifications,
      where: whereClause,
      whereArgs: whereArgs,
      orderBy: 'created_date DESC',
      limit: limit,
      offset: offset,
    );

    return List.generate(maps.length, (i) => AppNotification.fromJson(maps[i]));
  }

  Future<int> updateNotification(AppNotification notification) async {
    final db = await _dbHelper.database;
    if (db == null) return 0;

    final data = notification.toJson();
    data.remove('id');

    return await db.update(
      DatabaseConstants.tableNotifications,
      data,
      where: 'id = ?',
      whereArgs: [notification.id],
    );
  }

  Future<int> getNotificationCountForUser(
    String userId,
    String role, {
    String? classId,
  }) async {
    final db = await _dbHelper.database;
    if (db == null) return 0;

    final readIds = await getReadNotificationIds(userId);
    final readClause = readIds.isEmpty
        ? ''
        : 'AND id NOT IN (${readIds.map((id) => "'$id'").join(',')})';

    String whereClause = "(LOWER(target_users) = 'all'";
    List<dynamic> whereArgs = [];

    whereClause += " OR LOWER(target_users) LIKE ?";
    whereArgs.add('%user:${userId.toLowerCase()}%');

    whereClause += " OR LOWER(target_users) LIKE ?";
    whereArgs.add('%${role.toLowerCase()}%');

    if (classId != null) {
      whereClause += " OR LOWER(target_users) LIKE ?";
      whereArgs.add('%${classId.toLowerCase()}%');
    }

    whereClause += ") $readClause";

    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM ${DatabaseConstants.tableNotifications} WHERE $whereClause',
      whereArgs,
    );

    return Sqflite.firstIntValue(result) ?? 0;
  }

  /// Get notifications for a specific user with pagination
  Future<List<AppNotification>> getNotificationsForUser(
    String userId, {
    String? role,
    String? classId,
    int limit = 20,
    int offset = 0,
  }) async {
    final db = await _dbHelper.database;
    if (db == null) return [];

    final readIds = await getReadNotificationIds(userId);

    String whereClause = "(LOWER(target_users) = 'all'";
    List<dynamic> whereArgs = [];

    whereClause += " OR LOWER(target_users) LIKE ?";
    whereArgs.add('%user:${userId.toLowerCase()}%');

    if (role != null) {
      whereClause += " OR LOWER(target_users) LIKE ?";
      whereArgs.add('%${role.toLowerCase()}%');
    }

    if (classId != null) {
      whereClause += " OR LOWER(target_users) LIKE ?";
      whereArgs.add('%${classId.toLowerCase()}%');
    }

    whereClause += ")";

    if (readIds.isNotEmpty) {
      // We still want to show read notifications, just ordered differently
      // This is handled in the provider layer
    }

    final List<Map<String, dynamic>> maps = await db.query(
      DatabaseConstants.tableNotifications,
      where: whereClause,
      whereArgs: whereArgs,
      orderBy: 'created_date DESC',
      limit: limit,
      offset: offset,
    );

    return List.generate(maps.length, (i) => AppNotification.fromJson(maps[i]));
  }

  /// Get total notification count for a user
  Future<int> getTotalNotificationCount(
    String userId, {
    String? role,
    String? classId,
  }) async {
    return getNotificationCountForUser(userId, role ?? '', classId: classId);
  }

  /// Get total count of all notifications
  Future<int> getTotalCount() async {
    final db = await _dbHelper.database;
    if (db == null) return 0;

    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM ${DatabaseConstants.tableNotifications}',
    );

    return Sqflite.firstIntValue(result) ?? 0;
  }
}
