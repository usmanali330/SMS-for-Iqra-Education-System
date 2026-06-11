import 'package:sqflite/sqflite.dart';
import '../database/database_helper.dart';
import '../database/database_constants.dart';
import '../models/student_model.dart';

class StudentRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  Future<int> insertStudent(StudentModel student) async {
    final db = await _dbHelper.database;
    final data = Map<String, dynamic>.from(student.toMap())..remove('id');
    return await db.insert(DatabaseConstants.tableStudents, data);
  }

  Future<int> getStudentCount() async {
    final db = await _dbHelper.database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM ${DatabaseConstants.tableStudents}',
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<List<StudentModel>> getAllStudents({int? limit, int? offset}) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      DatabaseConstants.tableStudents,
      limit: limit,
      offset: offset,
      orderBy: '${DatabaseConstants.colId} DESC',
    );
    return List.generate(maps.length, (i) => StudentModel.fromMap(maps[i]));
  }

  Future<StudentModel?> getStudentById(int id) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      DatabaseConstants.tableStudents,
      where: '${DatabaseConstants.colId} = ?',
      whereArgs: [id],
    );
    if (maps.isNotEmpty) {
      return StudentModel.fromMap(maps.first);
    }
    return null;
  }

  Future<List<StudentModel>> getStudentsByClass(int classId) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      DatabaseConstants.tableStudents,
      where: '${DatabaseConstants.colStudentClassId} = ?',
      whereArgs: [classId],
    );
    return List.generate(maps.length, (i) => StudentModel.fromMap(maps[i]));
  }

  Future<int> updateStudent(StudentModel student) async {
    final db = await _dbHelper.database;
    final data = Map<String, dynamic>.from(student.toMap())..remove('id');
    return await db.update(
      DatabaseConstants.tableStudents,
      data,
      where: '${DatabaseConstants.colId} = ?',
      whereArgs: [student.id],
    );
  }

  Future<int> deleteStudent(int id) async {
    final db = await _dbHelper.database;
    return await db.delete(
      DatabaseConstants.tableStudents,
      where: '${DatabaseConstants.colId} = ?',
      whereArgs: [id],
    );
  }

  Future<List<StudentModel>> searchStudents(String query) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      DatabaseConstants.tableStudents,
      where: '${DatabaseConstants.colStudentFirstName} LIKE ? OR ${DatabaseConstants.colStudentAdmissionNo} LIKE ?',
      whereArgs: ['%$query%', '%$query%'],
    );
    return List.generate(maps.length, (i) => StudentModel.fromMap(maps[i]));
  }
}
