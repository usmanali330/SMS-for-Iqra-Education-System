import '../database/database_helper.dart';
import '../database/database_constants.dart';
import '../models/event_model.dart';

class EventRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  Future<int> insertEvent(EventModel event) async {
    final db = await _dbHelper.database;
    if (db == null) return 0;
    return await db.insert(DatabaseConstants.tableEvents, event.toMap());
  }

  Future<List<EventModel>> getAllEvents() async {
    final db = await _dbHelper.database;
    if (db == null) return [];
    final List<Map<String, dynamic>> maps = await db.query(
      DatabaseConstants.tableEvents,
      orderBy: '${DatabaseConstants.colEventDate} ASC',
    );
    return List.generate(maps.length, (i) => EventModel.fromMap(maps[i]));
  }

  Future<int> updateEvent(EventModel event) async {
    final db = await _dbHelper.database;
    if (db == null) return 0;
    return await db.update(
      DatabaseConstants.tableEvents,
      event.toMap(),
      where: '${DatabaseConstants.colId} = ?',
      whereArgs: [event.id],
    );
  }

  Future<int> deleteEvent(int id) async {
    final db = await _dbHelper.database;
    if (db == null) return 0;
    return await db.delete(
      DatabaseConstants.tableEvents,
      where: '${DatabaseConstants.colId} = ?',
      whereArgs: [id],
    );
  }
}
