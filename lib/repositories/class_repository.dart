import 'package:sqflite/sqflite.dart';
import '../database/database_helper.dart';
import '../database/database_constants.dart';
import '../models/class_model.dart';

class ClassRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  Future<int> insertClass(ClassModel classModel) async {
    final db = await _dbHelper.database;
    return await db.insert(DatabaseConstants.tableClasses, classModel.toMap());
  }

  Future<List<ClassModel>> getAllClasses() async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(DatabaseConstants.tableClasses);
    return List.generate(maps.length, (i) => ClassModel.fromMap(maps[i]));
  }

  Future<ClassModel?> getClassById(int id) async {
    final db = await _dbHelper.database;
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
    return await db.update(
      DatabaseConstants.tableClasses,
      classModel.toMap(),
      where: '${DatabaseConstants.colId} = ?',
      whereArgs: [classModel.id],
    );
  }

  Future<int> deleteClass(int id) async {
    final db = await _dbHelper.database;
    return await db.delete(
      DatabaseConstants.tableClasses,
      where: '${DatabaseConstants.colId} = ?',
      whereArgs: [id],
    );
  }
}
