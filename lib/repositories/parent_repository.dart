import '../database/database_helper.dart';
import '../database/database_constants.dart';
import '../models/parent_model.dart';

class ParentRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  Future<int> insertParent(ParentModel parent) async {
    final db = await _dbHelper.database;
    if (db == null) return 0;
    final data = Map<String, dynamic>.from(parent.toMap())..remove('id');
    return await db.insert(DatabaseConstants.tableParents, data);
  }

  Future<List<ParentModel>> getAllParents() async {
    final db = await _dbHelper.database;
    if (db == null) return [];
    final List<Map<String, dynamic>> maps = await db.query(
      DatabaseConstants.tableParents,
    );
    return List.generate(maps.length, (i) => ParentModel.fromMap(maps[i]));
  }

  Future<ParentModel?> getParentById(int id) async {
    final db = await _dbHelper.database;
    if (db == null) return null;
    final List<Map<String, dynamic>> maps = await db.query(
      DatabaseConstants.tableParents,
      where: '${DatabaseConstants.colId} = ?',
      whereArgs: [id],
    );
    if (maps.isNotEmpty) {
      return ParentModel.fromMap(maps.first);
    }
    return null;
  }

  Future<ParentModel?> getParentByEmail(String email) async {
    final db = await _dbHelper.database;
    if (db == null || email.trim().isEmpty) return null;
    final rows = await db.query(
      DatabaseConstants.tableParents,
      where: 'LOWER(${DatabaseConstants.colParentEmail}) = LOWER(?)',
      whereArgs: [email.trim()],
      limit: 1,
    );
    return rows.isEmpty ? null : ParentModel.fromMap(rows.first);
  }

  Future<int> updateParent(ParentModel parent) async {
    final db = await _dbHelper.database;
    if (db == null) return 0;
    return await db.update(
      DatabaseConstants.tableParents,
      parent.toMap(),
      where: '${DatabaseConstants.colId} = ?',
      whereArgs: [parent.id],
    );
  }

  Future<int> deleteParent(int id) async {
    final db = await _dbHelper.database;
    if (db == null) return 0;
    return await db.delete(
      DatabaseConstants.tableParents,
      where: '${DatabaseConstants.colId} = ?',
      whereArgs: [id],
    );
  }
}
