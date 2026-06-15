import '../database/database_helper.dart';
import '../database/database_constants.dart';
import '../models/attendance_model.dart';

class AttendanceRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  Future<int> insertAttendance(AttendanceModel attendance) async {
    final db = await _dbHelper.database;
    if (db == null) return 0;
    final data = Map<String, dynamic>.from(attendance.toMap())..remove('id');
    return await db.insert(DatabaseConstants.tableAttendance, data);
  }

  Future<void> replaceAttendanceForDateAndClass(
    String date,
    int classId,
    List<AttendanceModel> list,
  ) async {
    final db = await _dbHelper.database;
    if (db == null) return;
    await db.transaction((txn) async {
      await txn.delete(
        DatabaseConstants.tableAttendance,
        where:
            '${DatabaseConstants.colAttendanceDate} = ? AND ${DatabaseConstants.colAttendanceClassId} = ?',
        whereArgs: [date, classId],
      );
      final batch = txn.batch();
      for (final item in list) {
        final data = Map<String, dynamic>.from(item.toMap())..remove('id');
        batch.insert(DatabaseConstants.tableAttendance, data);
      }
      await batch.commit(noResult: true);
    });
  }

  Future<void> bulkInsertAttendance(List<AttendanceModel> list) async {
    if (list.isEmpty) return;
    await replaceAttendanceForDateAndClass(
      list.first.date,
      list.first.classId,
      list,
    );
  }

  Future<List<AttendanceModel>> getAttendanceByDateAndClass(String date, int classId) async {
    final db = await _dbHelper.database;
    if (db == null) {
      // Web Fallback: Mock Data
      return List.generate(5, (i) => AttendanceModel(
        id: i + 1,
        studentId: i + 1,
        classId: classId,
        date: date,
        status: i % 4 == 0 ? 'Absent' : 'Present',
      ));
    }
    final List<Map<String, dynamic>> maps = await db.query(
      DatabaseConstants.tableAttendance,
      where: '${DatabaseConstants.colAttendanceDate} = ? AND ${DatabaseConstants.colAttendanceClassId} = ?',
      whereArgs: [date, classId],
    );
    return List.generate(maps.length, (i) => AttendanceModel.fromMap(maps[i]));
  }

  Future<List<AttendanceModel>> getStudentAttendance(int studentId) async {
    final db = await _dbHelper.database;
    if (db == null) {
      // Web Fallback: Mock Data
      return List.generate(10, (i) => AttendanceModel(
        id: i + 1,
        studentId: studentId,
        classId: 1,
        date: DateTime.now().subtract(Duration(days: i)).toIso8601String().split('T')[0],
        status: i % 5 == 0 ? 'Absent' : 'Present',
      ));
    }
    final List<Map<String, dynamic>> maps = await db.query(
      DatabaseConstants.tableAttendance,
      where: '${DatabaseConstants.colAttendanceStudentId} = ?',
      whereArgs: [studentId],
      orderBy: '${DatabaseConstants.colAttendanceDate} DESC',
    );
    return List.generate(maps.length, (i) => AttendanceModel.fromMap(maps[i]));
  }

  Future<int> updateAttendance(AttendanceModel attendance) async {
    final db = await _dbHelper.database;
    if (db == null) return 0;
    return await db.update(
      DatabaseConstants.tableAttendance,
      attendance.toMap(),
      where: '${DatabaseConstants.colId} = ?',
      whereArgs: [attendance.id],
    );
  }
}
