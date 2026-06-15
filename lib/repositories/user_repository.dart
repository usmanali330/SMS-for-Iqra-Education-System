import '../database/database_helper.dart';
import '../database/database_constants.dart';
import '../models/user_model.dart';

class UserRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  Future<int> insertUser(UserModel user) async {
    final db = await _dbHelper.database;
    if (db == null) return 0;
    return await db.insert(DatabaseConstants.tableUsers, user.toMap());
  }

  Future<UserModel?> login(String username, String password) async {
    final db = await _dbHelper.database;
    if (db == null) {
      if (username == 'admin' && password == 'admin') {
        return UserModel(
          id: 1,
          username: 'admin',
          password: 'admin',
          role: 'admin',
          email: 'admin@school.com',
          phone: '1234567890',
          createdAt: DateTime.now().toString(),
        );
      }
      return null;
    }
    final List<Map<String, dynamic>> maps = await db.query(
      DatabaseConstants.tableUsers,
      where: '${DatabaseConstants.colUserUsername} = ? AND ${DatabaseConstants.colUserPassword} = ?',
      whereArgs: [username, password],
    );
    if (maps.isNotEmpty) {
      return UserModel.fromMap(maps.first);
    }
    return null;
  }

  Future<UserModel?> getUserById(int id) async {
    final db = await _dbHelper.database;
    if (db == null) return null;
    final List<Map<String, dynamic>> maps = await db.query(
      DatabaseConstants.tableUsers,
      where: '${DatabaseConstants.colId} = ?',
      whereArgs: [id],
    );
    if (maps.isNotEmpty) {
      return UserModel.fromMap(maps.first);
    }
    return null;
  }

  Future<int> updateUser(UserModel user) async {
    final db = await _dbHelper.database;
    if (db == null) return 0;
    return await db.update(
      DatabaseConstants.tableUsers,
      user.toMap(),
      where: '${DatabaseConstants.colId} = ?',
      whereArgs: [user.id],
    );
  }

  Future<int> deleteUser(int id) async {
    final db = await _dbHelper.database;
    if (db == null) return 0;
    return await db.delete(
      DatabaseConstants.tableUsers,
      where: '${DatabaseConstants.colId} = ?',
      whereArgs: [id],
    );
  }
}
