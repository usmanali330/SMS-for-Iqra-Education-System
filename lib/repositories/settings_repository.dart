import 'package:sqflite/sqflite.dart';
import '../database/database_helper.dart';
import '../database/database_constants.dart';
import '../models/settings_model.dart';

class SettingsRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  Future<int> updateSettings(SettingsModel settings) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(DatabaseConstants.tableSettings);
    if (maps.isEmpty) {
      return await db.insert(DatabaseConstants.tableSettings, settings.toMap());
    } else {
      return await db.update(
        DatabaseConstants.tableSettings,
        settings.toMap(),
        where: '${DatabaseConstants.colId} = ?',
        whereArgs: [maps.first[DatabaseConstants.colId]],
      );
    }
  }

  Future<SettingsModel?> getSettings() async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(DatabaseConstants.tableSettings);
    if (maps.isNotEmpty) {
      return SettingsModel.fromMap(maps.first);
    }
    return null;
  }
}
