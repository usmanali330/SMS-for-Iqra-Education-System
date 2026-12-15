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

  Future<List<AttendanceModel>> getAttendanceByDateAndClass(
    String date,
    int classId,
  ) async {
    final db = await _dbHelper.database;
    if (db == null) return [];
    final List<Map<String, dynamic>> maps = await db.query(
      DatabaseConstants.tableAttendance,
      where:
          '${DatabaseConstants.colAttendanceDate} = ? AND ${DatabaseConstants.colAttendanceClassId} = ?',
      whereArgs: [date, classId],
    );
    return List.generate(maps.length, (i) => AttendanceModel.fromMap(maps[i]));
  }

  Future<List<AttendanceModel>> getStudentAttendance(int studentId) async {
    final db = await _dbHelper.database;
    if (db == null) return [];
    final List<Map<String, dynamic>> maps = await db.query(
      DatabaseConstants.tableAttendance,
      where: '${DatabaseConstants.colAttendanceStudentId} = ?',
      whereArgs: [studentId],
      orderBy: '${DatabaseConstants.colAttendanceDate} DESC',
    );
    return List.generate(maps.length, (i) => AttendanceModel.fromMap(maps[i]));
  }

  Future<List<AttendanceDaySummary>> getRecentSchoolAttendanceSummary({
    int days = 5,
  }) async {
    if (days <= 0) return const [];
    final db = await _dbHelper.database;
    if (db == null) return const [];

    final today = DateTime.now();
    final dates = List.generate(days, (index) {
      final date = DateTime(
        today.year,
        today.month,
        today.day - (days - 1 - index),
      );
      return '${date.day.toString().padLeft(2, '0')}/'
          '${date.month.toString().padLeft(2, '0')}/${date.year}';
    });
    final displayDateByStoredDate = <String, String>{};
    for (final displayDate in dates) {
      final day = int.parse(displayDate.substring(0, 2));
      final month = int.parse(displayDate.substring(3, 5));
      final year = displayDate.substring(6, 10);
      displayDateByStoredDate[displayDate] = displayDate;
      displayDateByStoredDate[
        '$year-${month.toString().padLeft(2, '0')}-${day.toString().padLeft(2, '0')}'
      ] = displayDate;
    }
    final storedDates = displayDateByStoredDate.keys.toList();
    final rows = await db.query(
      DatabaseConstants.tableAttendance,
      columns: [
        DatabaseConstants.colId,
        DatabaseConstants.colAttendanceStudentId,
        DatabaseConstants.colAttendanceDate,
        DatabaseConstants.colAttendanceStatus,
      ],
      where:
          '${DatabaseConstants.colAttendanceDate} IN (${List.filled(storedDates.length, '?').join(', ')})',
      whereArgs: storedDates,
    );
    final latestRecordByStudentAndDate = <String, Map<String, dynamic>>{};
    for (final row in rows) {
      final displayDate =
          displayDateByStoredDate[row[DatabaseConstants.colAttendanceDate]];
      if (displayDate == null) continue;
      final studentId = row[DatabaseConstants.colAttendanceStudentId];
      final key = '$displayDate:$studentId';
      final previous = latestRecordByStudentAndDate[key];
      final rowId = (row[DatabaseConstants.colId] as num?)?.toInt() ?? 0;
      final previousId =
          (previous?[DatabaseConstants.colId] as num?)?.toInt() ?? -1;
      if (rowId >= previousId) latestRecordByStudentAndDate[key] = row;
    }
    final recordsByDate = <String, List<Map<String, dynamic>>>{
      for (final date in dates) date: <Map<String, dynamic>>[],
    };
    for (final entry in latestRecordByStudentAndDate.entries) {
      final displayDate = entry.key.substring(0, entry.key.lastIndexOf(':'));
      recordsByDate[displayDate]!.add(entry.value);
    }
    return [
      for (final date in dates)
        AttendanceDaySummary(
          date: date,
          presentCount: recordsByDate[date]!
              .where(
                (record) =>
                    record[DatabaseConstants.colAttendanceStatus]
                        ?.toString()
                        .toLowerCase() ==
                    'present',
              )
              .length,
          totalCount: recordsByDate[date]!.length,
        ),
    ];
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
