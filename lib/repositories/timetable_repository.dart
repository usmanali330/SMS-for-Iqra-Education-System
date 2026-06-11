import 'package:sqflite/sqflite.dart';
import '../database/database_helper.dart';
import '../database/database_constants.dart';
import '../models/timetable_model.dart';

class TimetableRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  Future<int> insertTimetable(TimetableModel timetable) async {
    final db = await _dbHelper.database;
    return await db.insert(DatabaseConstants.tableTimetable, timetable.toMap());
  }

  Future<List<TimetableModel>> getTimetableByClass(int classId) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      DatabaseConstants.tableTimetable,
      where: '${DatabaseConstants.colTimetableClassId} = ?',
      whereArgs: [classId],
      orderBy: '${DatabaseConstants.colTimetableDay} ASC, ${DatabaseConstants.colTimetableStartTime} ASC',
    );
    return List.generate(maps.length, (i) => TimetableModel.fromMap(maps[i]));
  }

  Future<List<TimetableModel>> getAllTimetable() async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      DatabaseConstants.tableTimetable,
      orderBy: '${DatabaseConstants.colTimetableClassId} ASC, ${DatabaseConstants.colTimetableDay} ASC, ${DatabaseConstants.colTimetableStartTime} ASC',
    );
    return List.generate(maps.length, (i) => TimetableModel.fromMap(maps[i]));
  }

  Future<int> updateTimetable(TimetableModel timetable) async {
    final db = await _dbHelper.database;
    return await db.update(
      DatabaseConstants.tableTimetable,
      timetable.toMap(),
      where: '${DatabaseConstants.colId} = ?',
      whereArgs: [timetable.id],
    );
  }

  Future<int> deleteTimetable(int id) async {
    final db = await _dbHelper.database;
    return await db.delete(
      DatabaseConstants.tableTimetable,
      where: '${DatabaseConstants.colId} = ?',
      whereArgs: [id],
    );
  }
}
