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
    if (db == null) {
      return [
        EventModel(id: 1, title: 'Annual Sports Day', description: 'Annual sports competition for all classes.', eventDate: '2023-12-15', eventType: 'Sports'),
        EventModel(id: 2, title: 'Parent-Teacher Meeting', description: 'Term 1 progress discussion.', eventDate: '2023-11-20', eventType: 'Meeting'),
        EventModel(id: 3, title: 'Winter Break', description: 'School closed for winter holidays.', eventDate: '2023-12-24', eventType: 'Holiday'),
      ];
    }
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
