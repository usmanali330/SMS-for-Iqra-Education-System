import '../database/database_helper.dart';
import '../database/database_constants.dart';
import '../models/timetable_model.dart';

class TimetableRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  Future<int> insertTimetable(TimetableModel timetable) async {
    final db = await _dbHelper.database;
    if (db == null) return 0;
    return await db.insert(DatabaseConstants.tableTimetable, timetable.toMap());
  }

  Future<List<TimetableModel>> getTimetableByClass(int classId) async {
    final db = await _dbHelper.database;
    if (db == null) {
      return [
        TimetableModel(id: 1, classId: classId, subjectId: 1, teacherId: 1, day: 'Monday', startTime: '08:00', endTime: '09:00', roomNo: 'A1'),
        TimetableModel(id: 2, classId: classId, subjectId: 2, teacherId: 2, day: 'Monday', startTime: '09:00', endTime: '10:00', roomNo: 'A1'),
        TimetableModel(id: 3, classId: classId, subjectId: 3, teacherId: 3, day: 'Tuesday', startTime: '08:00', endTime: '09:00', roomNo: 'B2'),
      ];
    }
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
    if (db == null) {
      return [
        TimetableModel(id: 1, classId: 1, subjectId: 1, teacherId: 1, day: 'Monday', startTime: '08:00', endTime: '09:00', roomNo: 'A1'),
        TimetableModel(id: 2, classId: 1, subjectId: 2, teacherId: 2, day: 'Monday', startTime: '09:00', endTime: '10:00', roomNo: 'A1'),
        TimetableModel(id: 3, classId: 2, subjectId: 3, teacherId: 3, day: 'Tuesday', startTime: '08:00', endTime: '09:00', roomNo: 'B2'),
      ];
    }
    final List<Map<String, dynamic>> maps = await db.query(
      DatabaseConstants.tableTimetable,
      orderBy: '${DatabaseConstants.colTimetableClassId} ASC, ${DatabaseConstants.colTimetableDay} ASC, ${DatabaseConstants.colTimetableStartTime} ASC',
    );
    return List.generate(maps.length, (i) => TimetableModel.fromMap(maps[i]));
  }

  Future<int> updateTimetable(TimetableModel timetable) async {
    final db = await _dbHelper.database;
    if (db == null) return 0;
    return await db.update(
      DatabaseConstants.tableTimetable,
      timetable.toMap(),
      where: '${DatabaseConstants.colId} = ?',
      whereArgs: [timetable.id],
    );
  }

  Future<int> deleteTimetable(int id) async {
    final db = await _dbHelper.database;
    if (db == null) return 0;
    return await db.delete(
      DatabaseConstants.tableTimetable,
      where: '${DatabaseConstants.colId} = ?',
      whereArgs: [id],
    );
  }
}
