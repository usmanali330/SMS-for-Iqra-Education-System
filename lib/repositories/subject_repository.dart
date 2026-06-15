import 'package:sqflite/sqflite.dart';
import '../database/database_helper.dart';
import '../database/database_constants.dart';
import '../models/subject_model.dart';

class SubjectRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  Future<int> insertSubject(SubjectModel subject) async {
    final db = await _dbHelper.database;
    if (db == null) return 0;
    return await db.insert(DatabaseConstants.tableSubjects, subject.toMap());
  }

  Future<List<SubjectModel>> getSubjectsByClass(int classId) async {
    final db = await _dbHelper.database;
    if (db == null) {
      return [
        SubjectModel(id: 1, subjectCode: 'SUB-101', subjectName: 'Mathematics', classId: classId, teacherId: 1, totalMarks: 100),
        SubjectModel(id: 2, subjectCode: 'SUB-102', subjectName: 'English', classId: classId, teacherId: 2, totalMarks: 100),
      ];
    }
    final List<Map<String, dynamic>> maps = await db.query(
      DatabaseConstants.tableSubjects,
      where: '${DatabaseConstants.colSubjectClassId} = ?',
      whereArgs: [classId],
    );
    return List.generate(maps.length, (i) => SubjectModel.fromMap(maps[i]));
  }

  Future<int> getSubjectCount() async {
    final db = await _dbHelper.database;
    if (db == null) return 6; // Mock count for Web
    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM ${DatabaseConstants.tableSubjects}',
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<List<SubjectModel>> getSubjectsPage({int limit = 25, int offset = 0}) async {
    final db = await _dbHelper.database;
    if (db == null) {
      // Web Fallback: Mock Data
      return [
        SubjectModel(id: 1, subjectCode: 'SUB-101', subjectName: 'Mathematics', classId: 1, teacherId: 1, totalMarks: 100),
        SubjectModel(id: 2, subjectCode: 'SUB-102', subjectName: 'English', classId: 1, teacherId: 2, totalMarks: 100),
        SubjectModel(id: 3, subjectCode: 'SUB-103', subjectName: 'Science', classId: 1, teacherId: 3, totalMarks: 100),
        SubjectModel(id: 4, subjectCode: 'SUB-104', subjectName: 'Urdu', classId: 1, teacherId: 4, totalMarks: 100),
        SubjectModel(id: 5, subjectCode: 'SUB-105', subjectName: 'Islamiyat', classId: 1, teacherId: 5, totalMarks: 100),
        SubjectModel(id: 6, subjectCode: 'SUB-106', subjectName: 'Computer', classId: 1, teacherId: 6, totalMarks: 100),
      ];
    }
    final List<Map<String, dynamic>> maps = await db.query(
      DatabaseConstants.tableSubjects,
      orderBy: '${DatabaseConstants.colSubjectName} ASC',
      limit: limit,
      offset: offset,
    );
    return List.generate(maps.length, (i) => SubjectModel.fromMap(maps[i]));
  }

  Future<List<SubjectModel>> getAllSubjects() => getSubjectsPage(limit: 500, offset: 0);

  Future<int> updateSubject(SubjectModel subject) async {
    final db = await _dbHelper.database;
    if (db == null) return 0;
    return await db.update(
      DatabaseConstants.tableSubjects,
      subject.toMap(),
      where: '${DatabaseConstants.colId} = ?',
      whereArgs: [subject.id],
    );
  }

  Future<int> deleteSubject(int id) async {
    final db = await _dbHelper.database;
    if (db == null) return 0;
    return await db.delete(
      DatabaseConstants.tableSubjects,
      where: '${DatabaseConstants.colId} = ?',
      whereArgs: [id],
    );
  }
}
