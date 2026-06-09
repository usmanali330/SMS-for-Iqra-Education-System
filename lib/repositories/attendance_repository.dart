import 'package:sqflite/sqflite.dart';
import '../database/database_helper.dart';
import '../database/database_constants.dart';
import '../models/attendance_model.dart';

class AttendanceRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  Future<int> insertAttendance(AttendanceModel attendance) async {
    final db = await _dbHelper.database;
    return await db.insert(DatabaseConstants.tableAttendance, attendance.toMap());
  }

  Future<void> bulkInsertAttendance(List<AttendanceModel> list) async {
    final db = await _dbHelper.database;
    Batch batch = db.batch();
    for (var item in list) {
      batch.insert(DatabaseConstants.tableAttendance, item.toMap());
    }
    await batch.commit(noResult: true);
  }

  Future<List<AttendanceModel>> getAttendanceByDateAndClass(String date, int classId) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      DatabaseConstants.tableAttendance,
      where: '${DatabaseConstants.colAttendanceDate} = ? AND ${DatabaseConstants.colAttendanceClassId} = ?',
      whereArgs: [date, classId],
    );
    return List.generate(maps.length, (i) => AttendanceModel.fromMap(maps[i]));
  }

  Future<List<AttendanceModel>> getStudentAttendance(int studentId) async {
    final db = await _dbHelper.database;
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
    return await db.update(
      DatabaseConstants.tableAttendance,
      attendance.toMap(),
      where: '${DatabaseConstants.colId} = ?',
      whereArgs: [attendance.id],
    );
  }
}
