import 'package:sqflite/sqflite.dart';
import '../database/database_helper.dart';
import '../database/database_constants.dart';
import '../models/teacher_model.dart';
import '../utils/pagination.dart';

class TeacherRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  Future<int> insertTeacher(TeacherModel teacher) async {
    final db = await _dbHelper.database;
    if (db == null) return 0;
    final data = Map<String, dynamic>.from(teacher.toMap())..remove('id');
    return await db.insert(DatabaseConstants.tableTeachers, data);
  }

  Future<int> getTeacherCount({int? status, String? query}) async {
    final db = await _dbHelper.database;
    if (db == null) return 20; // Mock count for Web
    final parts = <String>[];
    final args = <Object?>[];
    _applyFilters(parts, args, status: status, query: query);
    final where = parts.isEmpty ? null : parts.join(' AND ');
    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM ${DatabaseConstants.tableTeachers}${where != null ? ' WHERE $where' : ''}',
      args,
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<int> getActiveTeacherCount() => getTeacherCount(status: 1);

  Future<List<TeacherModel>> getTeachersPage({
    int limit = kPageSize,
    int offset = 0,
    int? status,
    String? query,
  }) async {
    final db = await _dbHelper.database;
    if (db == null) {
      // Web Fallback: Mock Data
      return List.generate(
        20,
        (i) => TeacherModel(
          id: i + 1,
          teacherId: 'TCH-${1000 + i}',
          employeeId: 'EMP-${2000 + i}',
          name: 'Teacher Name ${i + 1}',
          email: 'teacher${i + 1}@school.com',
          phone: '0321100000${i}',
          qualification: 'M.Sc Mathematics',
          designation: 'Senior Teacher',
          joiningDate: '2020-01-15',
          salary: 45000.0,
          address: 'Street ${i + 1}, Education City',
          status: 1,
        ),
      );
    }
    final parts = <String>[];
    final args = <Object?>[];
    _applyFilters(parts, args, status: status, query: query);
    final List<Map<String, dynamic>> maps = await db.query(
      DatabaseConstants.tableTeachers,
      where: parts.isEmpty ? null : parts.join(' AND '),
      whereArgs: args.isEmpty ? null : args,
      orderBy: '${DatabaseConstants.colId} DESC',
      limit: limit,
      offset: offset,
    );
    return List.generate(maps.length, (i) => TeacherModel.fromMap(maps[i]));
  }

  Future<List<TeacherModel>> getAllTeachers({int? limit, int? offset}) =>
      getTeachersPage(limit: limit ?? kPageSize, offset: offset ?? 0);

  Future<TeacherModel?> getTeacherById(int id) async {
    final db = await _dbHelper.database;
    if (db == null) return null;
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

  Future<TeacherModel?> getTeacherByEmail(String email) async {
    final db = await _dbHelper.database;
    if (db == null || email.trim().isEmpty) return null;
    final rows = await db.query(
      DatabaseConstants.tableTeachers,
      where: 'LOWER(${DatabaseConstants.colTeacherEmail}) = LOWER(?)',
      whereArgs: [email.trim()],
      limit: 1,
    );
    return rows.isEmpty ? null : TeacherModel.fromMap(rows.first);
  }

  Future<int> updateTeacher(TeacherModel teacher) async {
    final db = await _dbHelper.database;
    if (db == null) return 0;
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
    if (db == null) return 0;
    return await db.delete(
      DatabaseConstants.tableTeachers,
      where: '${DatabaseConstants.colId} = ?',
      whereArgs: [id],
    );
  }

  void _applyFilters(
    List<String> parts,
    List<Object?> args, {
    int? status,
    String? query,
  }) {
    if (status != null) {
      parts.add('${DatabaseConstants.colStatus} = ?');
      args.add(status);
    }
    final trimmed = query?.trim();
    if (trimmed != null && trimmed.isNotEmpty) {
      parts.add(
        '(${DatabaseConstants.colTeacherName} LIKE ? OR '
        '${DatabaseConstants.colTeacherTeacherId} LIKE ? OR '
        '${DatabaseConstants.colTeacherEmployeeId} LIKE ? OR '
        '${DatabaseConstants.colTeacherEmail} LIKE ? OR '
        '${DatabaseConstants.colTeacherDesignation} LIKE ?)',
      );
      final q = '%$trimmed%';
      args.addAll([q, q, q, q, q]);
    }
  }
}
