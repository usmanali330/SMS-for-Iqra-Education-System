import 'package:sqflite/sqflite.dart';
import '../database/database_helper.dart';
import '../database/database_constants.dart';
import '../models/subject_model.dart';

class SubjectRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  Future<int> insertSubject(SubjectModel subject) async {
    final db = await _dbHelper.database;
    return await db.insert(DatabaseConstants.tableSubjects, subject.toMap());
  }

  Future<List<SubjectModel>> getSubjectsByClass(int classId) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      DatabaseConstants.tableSubjects,
      where: '${DatabaseConstants.colSubjectClassId} = ?',
      whereArgs: [classId],
    );
    return List.generate(maps.length, (i) => SubjectModel.fromMap(maps[i]));
  }

  Future<List<SubjectModel>> getAllSubjects() async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(DatabaseConstants.tableSubjects);
    return List.generate(maps.length, (i) => SubjectModel.fromMap(maps[i]));
  }

  Future<int> updateSubject(SubjectModel subject) async {
    final db = await _dbHelper.database;
    return await db.update(
      DatabaseConstants.tableSubjects,
      subject.toMap(),
      where: '${DatabaseConstants.colId} = ?',
      whereArgs: [subject.id],
    );
  }

  Future<int> deleteSubject(int id) async {
    final db = await _dbHelper.database;
    return await db.delete(
      DatabaseConstants.tableSubjects,
      where: '${DatabaseConstants.colId} = ?',
      whereArgs: [id],
    );
  }
}
