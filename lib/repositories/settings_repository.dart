import '../database/database_helper.dart';
import '../database/database_constants.dart';
import '../models/models.dart';

class SettingsRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  Future<int> updateSettings(SchoolSettings settings) async {
    final db = await _dbHelper.database;
    if (db == null) return 0;
    
    final List<Map<String, dynamic>> maps = await db.query(DatabaseConstants.tableSettings);
    if (maps.isEmpty) {
      return await db.insert(DatabaseConstants.tableSettings, settings.toJson());
    } else {
      return await db.update(
        DatabaseConstants.tableSettings,
        settings.toJson(),
        where: '${DatabaseConstants.colId} = ?',
        whereArgs: [maps.first[DatabaseConstants.colId]],
      );
    }
  }

  Future<SchoolSettings?> getSettings() async {
    final db = await _dbHelper.database;
    if (db == null) return null;
    final List<Map<String, dynamic>> maps = await db.query(DatabaseConstants.tableSettings);
    if (maps.isNotEmpty) {
      return SchoolSettings.fromJson(maps.first);
    }
    return null;
  }
}
