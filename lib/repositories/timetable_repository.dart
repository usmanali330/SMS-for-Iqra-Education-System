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

  Future<List<TimetableModel>> getTimetableByClass(int classId, {String? season}) async {
    final db = await _dbHelper.database;
    if (db == null) return [];
    final List<Map<String, dynamic>> maps = await db.query(
      DatabaseConstants.tableTimetable,
      where: season == null
          ? '${DatabaseConstants.colTimetableClassId} = ?'
          : '${DatabaseConstants.colTimetableClassId} = ? AND ${DatabaseConstants.colTimetableSeason} = ?',
      whereArgs: season == null ? [classId] : [classId, season],
      orderBy: '${DatabaseConstants.colTimetableDay} ASC, ${DatabaseConstants.colTimetableStartTime} ASC',
    );
    return List.generate(maps.length, (i) => TimetableModel.fromMap(maps[i]));
  }

  Future<List<TimetableModel>> getAllTimetable({String? season}) async {
    final db = await _dbHelper.database;
    if (db == null) return [];
    final List<Map<String, dynamic>> maps = await db.query(
      DatabaseConstants.tableTimetable,
      where: season == null ? null : '${DatabaseConstants.colTimetableSeason} = ?',
      whereArgs: season == null ? null : [season],
      orderBy: '${DatabaseConstants.colTimetableClassId} ASC, ${DatabaseConstants.colTimetableDay} ASC, ${DatabaseConstants.colTimetableStartTime} ASC',
    );
    return List.generate(maps.length, (i) => TimetableModel.fromMap(maps[i]));
  }

  Future<bool> hasTeacherConflict(TimetableModel candidate) async {
    if (candidate.teacherId == null) return false;
    final db = await _dbHelper.database;
    if (db == null) return false;
    final rows = await db.query(
      DatabaseConstants.tableTimetable,
      where: '${DatabaseConstants.colTimetableTeacherId} = ? AND '
          '${DatabaseConstants.colTimetableDay} = ? AND '
          '${DatabaseConstants.colTimetableSeason} = ? AND '
          '${DatabaseConstants.colId} != ?',
      whereArgs: [candidate.teacherId, candidate.day, candidate.season, candidate.id ?? -1],
    );
    int minutes(String value) {
      final match = RegExp(r'^(\d{1,2}):(\d{2})\s*(AM|PM)$', caseSensitive: false).firstMatch(value.trim());
      if (match == null) return -1;
      var hour = int.parse(match.group(1)!);
      final minute = int.parse(match.group(2)!);
      if (match.group(3)!.toUpperCase() == 'PM' && hour != 12) hour += 12;
      if (match.group(3)!.toUpperCase() == 'AM' && hour == 12) hour = 0;
      return hour * 60 + minute;
    }
    final start = minutes(candidate.startTime);
    final end = minutes(candidate.endTime);
    if (start < 0 || end < 0) return false;
    return rows.any((row) {
      final otherStart = minutes(row[DatabaseConstants.colTimetableStartTime] as String? ?? '');
      final otherEnd = minutes(row[DatabaseConstants.colTimetableEndTime] as String? ?? '');
      return otherStart >= 0 && otherEnd >= 0 && start < otherEnd && otherStart < end;
    });
  }

  Future<int> copySummerToWinter() async {
    final db = await _dbHelper.database;
    if (db == null) return 0;
    return db.transaction((txn) async {
      final rows = await txn.query(
        DatabaseConstants.tableTimetable,
        where: '${DatabaseConstants.colTimetableSeason} = ?',
        whereArgs: ['Summer'],
      );
      var copied = 0;
      for (final row in rows) {
        final exists = await txn.query(
          DatabaseConstants.tableTimetable,
          where: '${DatabaseConstants.colTimetableSeason} = ? AND '
              '${DatabaseConstants.colTimetableClassId} = ? AND '
              '${DatabaseConstants.colTimetableDay} = ? AND '
              '${DatabaseConstants.colTimetableStartTime} = ? AND '
              '${DatabaseConstants.colTimetableEndTime} = ? AND '
              '${DatabaseConstants.colTimetableSubjectId} = ?',
          whereArgs: [
            'Winter',
            row[DatabaseConstants.colTimetableClassId],
            row[DatabaseConstants.colTimetableDay],
            row[DatabaseConstants.colTimetableStartTime],
            row[DatabaseConstants.colTimetableEndTime],
            row[DatabaseConstants.colTimetableSubjectId],
          ],
          limit: 1,
        );
        if (exists.isNotEmpty) continue;
        final data = Map<String, dynamic>.from(row)
          ..remove(DatabaseConstants.colId)
          ..[DatabaseConstants.colTimetableSeason] = 'Winter';
        await txn.insert(DatabaseConstants.tableTimetable, data);
        copied++;
      }
      return copied;
    });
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
