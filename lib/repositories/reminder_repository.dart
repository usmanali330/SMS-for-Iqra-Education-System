import 'package:sqflite/sqflite.dart';
import '../database/database_helper.dart';
import '../database/database_constants.dart';
import '../models/models.dart';

class ReminderRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  Future<int> insertReminder(Reminder reminder) async {
    final db = await _dbHelper.database;
    if (db == null) return 0;
    final data = reminder.toJson();
    data.remove('id');
    return await db.insert(DatabaseConstants.tableReminders, data);
  }

  Future<List<Reminder>> getReminders({String? userId, bool? isCompleted}) async {
    final db = await _dbHelper.database;
    if (db == null) return [];

    String? whereClause;
    List<dynamic> whereArgs = [];

    if (userId != null) {
      whereClause = "assigned_user = ?";
      whereArgs.add(userId);
    }

    if (isCompleted != null) {
      whereClause = (whereClause == null) ? "is_completed = ?" : "$whereClause AND is_completed = ?";
      whereArgs.add(isCompleted ? 1 : 0);
    }

    final List<Map<String, dynamic>> maps = await db.query(
      DatabaseConstants.tableReminders,
      where: whereClause,
      whereArgs: whereArgs,
      orderBy: 'reminder_date ASC, reminder_time ASC',
    );
    
    return List.generate(maps.length, (i) => Reminder.fromJson(maps[i]));
  }

  Future<int> updateReminder(Reminder reminder) async {
    final db = await _dbHelper.database;
    if (db == null) return 0;
    return await db.update(
      DatabaseConstants.tableReminders,
      reminder.toJson(),
      where: 'id = ?',
      whereArgs: [reminder.id],
    );
  }

  Future<int> markAsCompleted(String id) async {
    final db = await _dbHelper.database;
    if (db == null) return 0;
    return await db.update(
      DatabaseConstants.tableReminders,
      {'is_completed': 1},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteReminder(String id) async {
    final db = await _dbHelper.database;
    if (db == null) return 0;
    return await db.delete(
      DatabaseConstants.tableReminders,
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
