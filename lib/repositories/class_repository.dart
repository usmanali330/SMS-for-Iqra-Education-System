import 'package:sqflite/sqflite.dart';
import '../database/database_helper.dart';
import '../database/database_constants.dart';
import '../models/class_model.dart';

class ClassRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  Future<int> insertClass(ClassModel classModel) async {
    final db = await _dbHelper.database;
    if (db == null) return 0;
    final data = Map<String, dynamic>.from(classModel.toMap())..remove('id');
    return await db.insert(DatabaseConstants.tableClasses, data);
  }

  Future<int> getClassCount({String? query}) async {
    final db = await _dbHelper.database;
    if (db == null) return 0;
    final trimmed = query?.trim();
    if (trimmed == null || trimmed.isEmpty) {
      final result = await db.rawQuery(
        'SELECT COUNT(*) as count FROM ${DatabaseConstants.tableClasses}',
      );
      return Sqflite.firstIntValue(result) ?? 0;
    }
    final q = '%$trimmed%';
    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM ${DatabaseConstants.tableClasses} '
      'WHERE ${DatabaseConstants.colClassName} LIKE ? OR '
      '${DatabaseConstants.colClassSection} LIKE ? OR '
      '${DatabaseConstants.colClassTeacher} LIKE ?',
      [q, q, q],
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<List<ClassModel>> getClassesPage({
    int limit = 25,
    int offset = 0,
    String? query,
  }) async {
    final db = await _dbHelper.database;
    
    if (db == null) return [];

    final trimmed = query?.trim();
    final List<Map<String, dynamic>> maps;
    if (trimmed == null || trimmed.isEmpty) {
      maps = await db.query(
        DatabaseConstants.tableClasses,
        orderBy: '${DatabaseConstants.colClassName} ASC',
        limit: limit,
        offset: offset,
      );
    } else {
      final q = '%$trimmed%';
      maps = await db.query(
        DatabaseConstants.tableClasses,
        where:
            '${DatabaseConstants.colClassName} LIKE ? OR '
            '${DatabaseConstants.colClassSection} LIKE ? OR '
            '${DatabaseConstants.colClassTeacher} LIKE ?',
        whereArgs: [q, q, q],
        orderBy: '${DatabaseConstants.colClassName} ASC',
        limit: limit,
        offset: offset,
      );
    }
    return List.generate(maps.length, (i) => ClassModel.fromMap(maps[i]));
  }

  Future<List<ClassModel>> getAllClasses() => getClassesPage(limit: 500, offset: 0);

  Future<Map<int, int>> getStudentCountsGrouped() async {
    final db = await _dbHelper.database;
    if (db == null) return {};
    final rows = await db.rawQuery(
      'SELECT ${DatabaseConstants.colStudentClassId} as class_id, COUNT(*) as count '
      'FROM ${DatabaseConstants.tableStudents} '
      'WHERE ${DatabaseConstants.colStudentClassId} IS NOT NULL '
      'GROUP BY ${DatabaseConstants.colStudentClassId}',
    );
    return {
      for (final row in rows)
        if (row['class_id'] != null) row['class_id'] as int: row['count'] as int,
    };
  }

  Future<ClassModel?> getClassById(int id) async {
    final db = await _dbHelper.database;
    if (db == null) return null;
    final List<Map<String, dynamic>> maps = await db.query(
      DatabaseConstants.tableClasses,
      where: '${DatabaseConstants.colId} = ?',
      whereArgs: [id],
    );
    if (maps.isNotEmpty) {
      return ClassModel.fromMap(maps.first);
    }
    return null;
  }

  Future<int> updateClass(ClassModel classModel) async {
    final db = await _dbHelper.database;
    if (db == null) return 0;
    final data = Map<String, dynamic>.from(classModel.toMap())..remove('id');
    return await db.update(
      DatabaseConstants.tableClasses,
      data,
      where: '${DatabaseConstants.colId} = ?',
      whereArgs: [classModel.id],
    );
  }

  Future<int> getStudentCountByClass(int classId) async {
    final db = await _dbHelper.database;
    if (db == null) return 0;
    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM ${DatabaseConstants.tableStudents} WHERE ${DatabaseConstants.colStudentClassId} = ?',
      [classId],
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<int> deleteClass(int id) async {
    final db = await _dbHelper.database;
    if (db == null) return 0;
    return db.transaction((txn) async {
      final dependencies = <String, String>{
      'students': DatabaseConstants.tableStudents,
      'subjects': DatabaseConstants.tableSubjects,
      'exams': DatabaseConstants.tableExams,
      'attendance records': DatabaseConstants.tableAttendance,
      'time table entries': DatabaseConstants.tableTimetable,
    };
    final blocking = <String>[];
    for (final entry in dependencies.entries) {
      final column = entry.value == DatabaseConstants.tableStudents
          ? DatabaseConstants.colStudentClassId
          : entry.value == DatabaseConstants.tableSubjects
              ? DatabaseConstants.colSubjectClassId
              : entry.value == DatabaseConstants.tableExams
                  ? DatabaseConstants.colExamClassId
                  : entry.value == DatabaseConstants.tableAttendance
                      ? DatabaseConstants.colAttendanceClassId
                      : DatabaseConstants.colTimetableClassId;
      final rows = await txn.rawQuery(
        'SELECT COUNT(*) AS count FROM ${entry.value} WHERE $column = ?',
        [id],
      );
      if ((rows.first['count'] as int? ?? 0) > 0) blocking.add(entry.key);
    }
      if (blocking.isNotEmpty) {
        throw StateError('Cannot delete class: linked ${blocking.join(', ')} exist.');
      }
      return txn.delete(DatabaseConstants.tableClasses,
          where: '${DatabaseConstants.colId} = ?', whereArgs: [id]);
    });
  }
}
