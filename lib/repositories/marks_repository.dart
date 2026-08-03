import 'package:sqflite/sqflite.dart';
import '../database/database_helper.dart';
import '../database/database_constants.dart';
import '../models/marks_model.dart';
import '../models/result_model.dart';

class MarksRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  Future<int> insertMarks(MarksModel marks) async {
    final db = await _dbHelper.database;
    if (db == null) return 0;
    return await db.insert(DatabaseConstants.tableMarks, marks.toMap());
  }

  Future<void> bulkInsertMarks(List<MarksModel> list) async {
    final db = await _dbHelper.database;
    if (db == null) return;
    await db.transaction((txn) async {
      final batch = txn.batch();
      for (var item in list) {
        // SQLite REPLACE only works when a UNIQUE constraint exists. The
        // existing production schema does not guarantee one for marks, so keep
        // the old table and make the upsert explicit to prevent duplicate
        // student/exam/subject marks.
        batch.delete(
          DatabaseConstants.tableMarks,
          where:
              '${DatabaseConstants.colMarksExamId} = ? AND '
              '${DatabaseConstants.colMarksStudentId} = ? AND '
              '${DatabaseConstants.colMarksSubjectId} = ?',
          whereArgs: [item.examId, item.studentId, item.subjectId],
        );
        batch.insert(
          DatabaseConstants.tableMarks,
          Map<String, dynamic>.from(item.toMap())..remove('id'),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
      await batch.commit(noResult: true);
    });
  }

  Future<void> saveMarksAndResults({
    required List<MarksModel> marks,
    required List<ResultModel> results,
  }) async {
    final db = await _dbHelper.database;
    if (db == null) return;

    await db.transaction((txn) async {
      final batch = txn.batch();
      for (final item in marks) {
        batch.delete(
          DatabaseConstants.tableMarks,
          where:
              '${DatabaseConstants.colMarksExamId} = ? AND '
              '${DatabaseConstants.colMarksStudentId} = ? AND '
              '${DatabaseConstants.colMarksSubjectId} = ?',
          whereArgs: [item.examId, item.studentId, item.subjectId],
        );
        batch.insert(
          DatabaseConstants.tableMarks,
          Map<String, dynamic>.from(item.toMap())..remove('id'),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
      await batch.commit(noResult: true);

      for (final result in results) {
        final map = Map<String, dynamic>.from(result.toMap())..remove('id');
        final updated = await txn.update(
          DatabaseConstants.tableResults,
          map,
          where:
              '${DatabaseConstants.colResultStudentId} = ? AND ${DatabaseConstants.colResultExamId} = ?',
          whereArgs: [result.studentId, result.examId],
        );
        if (updated == 0) {
          await txn.insert(
            DatabaseConstants.tableResults,
            map,
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }
      }
    });
  }

  Future<List<MarksModel>> getMarksByExamAndStudent(
    int examId,
    int studentId,
  ) async {
    final db = await _dbHelper.database;
    if (db == null) {
      return [
        MarksModel(
          id: 1,
          examId: examId,
          studentId: studentId,
          subjectId: 1,
          obtainedMarks: 85,
          totalMarks: 100,
          remarks: 'Excellent',
        ),
        MarksModel(
          id: 2,
          examId: examId,
          studentId: studentId,
          subjectId: 2,
          obtainedMarks: 78,
          totalMarks: 100,
          remarks: 'Good',
        ),
      ];
    }
    final List<Map<String, dynamic>> maps = await db.query(
      DatabaseConstants.tableMarks,
      where:
          '${DatabaseConstants.colMarksExamId} = ? AND ${DatabaseConstants.colMarksStudentId} = ?',
      whereArgs: [examId, studentId],
    );
    return List.generate(maps.length, (i) => MarksModel.fromMap(maps[i]));
  }

  Future<List<MarksModel>> getMarksByExamAndSubject(
    int examId,
    int subjectId,
  ) async {
    final db = await _dbHelper.database;
    if (db == null) {
      return [
        MarksModel(
          id: 1,
          examId: examId,
          studentId: 1,
          subjectId: subjectId,
          obtainedMarks: 85,
          totalMarks: 100,
          remarks: 'Excellent',
        ),
        MarksModel(
          id: 2,
          examId: examId,
          studentId: 2,
          subjectId: subjectId,
          obtainedMarks: 72,
          totalMarks: 100,
          remarks: 'Good',
        ),
      ];
    }
    final List<Map<String, dynamic>> maps = await db.query(
      DatabaseConstants.tableMarks,
      where:
          '${DatabaseConstants.colMarksExamId} = ? AND ${DatabaseConstants.colMarksSubjectId} = ?',
      whereArgs: [examId, subjectId],
    );
    return List.generate(maps.length, (i) => MarksModel.fromMap(maps[i]));
  }

  Future<List<MarksModel>> getMarksByExamAndClass(
    int examId,
    int classId,
  ) async {
    final db = await _dbHelper.database;
    if (db == null) return [];
    final List<Map<String, dynamic>> maps = await db.rawQuery(
      '''
      SELECT m.* FROM ${DatabaseConstants.tableMarks} m
      JOIN ${DatabaseConstants.tableStudents} s ON m.${DatabaseConstants.colMarksStudentId} = s.${DatabaseConstants.colId}
      WHERE m.${DatabaseConstants.colMarksExamId} = ? AND s.${DatabaseConstants.colStudentClassId} = ?
    ''',
      [examId, classId],
    );
    return List.generate(maps.length, (i) => MarksModel.fromMap(maps[i]));
  }

  Future<int> deleteMarks(int examId, int studentId, int subjectId) async {
    final db = await _dbHelper.database;
    if (db == null) return 0;
    return await db.delete(
      DatabaseConstants.tableMarks,
      where:
          '${DatabaseConstants.colMarksExamId} = ? AND ${DatabaseConstants.colMarksStudentId} = ? AND ${DatabaseConstants.colMarksSubjectId} = ?',
      whereArgs: [examId, studentId, subjectId],
    );
  }

  Future<void> upsertMarks(MarksModel marks) async {
    await bulkInsertMarks([marks]);
  }
}
