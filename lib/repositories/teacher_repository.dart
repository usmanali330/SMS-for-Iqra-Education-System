import 'package:sqflite/sqflite.dart';
import '../database/database_helper.dart';
import '../database/database_constants.dart';
import '../models/teacher_model.dart';

class TeacherRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  Future<int> insertTeacher(TeacherModel teacher) async {
    final db = await _dbHelper.database;
    final data = Map<String, dynamic>.from(teacher.toMap())..remove('id');
    return await db.insert(DatabaseConstants.tableTeachers, data);
  }

  Future<List<TeacherModel>> getAllTeachers() async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(DatabaseConstants.tableTeachers);
    return List.generate(maps.length, (i) => TeacherModel.fromMap(maps[i]));
  }

  Future<TeacherModel?> getTeacherById(int id) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      DatabaseConstants.tableTeachers,
      where: '${DatabaseConstants.colId} = ?',
      whereArgs: [id],
    );
    if (maps.isNotEmpty) {
      return TeacherModel.fromMap(maps.first);
    }
    return null;
  }

  Future<int> updateTeacher(TeacherModel teacher) async {
    final db = await _dbHelper.database;
    final data = Map<String, dynamic>.from(teacher.toMap())..remove('id');
    return await db.update(
      DatabaseConstants.tableTeachers,
      data,
      where: '${DatabaseConstants.colId} = ?',
      whereArgs: [teacher.id],
    );
  }

  Future<int> deleteTeacher(int id) async {
    final db = await _dbHelper.database;
    return await db.delete(
      DatabaseConstants.tableTeachers,
      where: '${DatabaseConstants.colId} = ?',
      whereArgs: [id],
    );
  }
}
