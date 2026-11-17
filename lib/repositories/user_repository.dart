import '../database/database_helper.dart';
import '../database/database_constants.dart';
import '../models/user_model.dart';

class UserRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  Future<bool> hasAdminAccount() async {
    final db = await _dbHelper.database;
    if (db == null) {
      throw StateError('The database is unavailable');
    }
    final admins = await db.query(
      DatabaseConstants.tableUsers,
      columns: [DatabaseConstants.colId],
      where: 'LOWER(${DatabaseConstants.colUserRole}) IN (?, ?)',
      whereArgs: ['admin', 'super_admin'],
      limit: 1,
    );
    return admins.isNotEmpty;
  }

  Future<int> createInitialAdmin({
    required String username,
    required String password,
  }) async {
    final db = await _dbHelper.database;
    if (db == null) {
      throw StateError('The database is unavailable');
    }
    final normalizedUsername = username.trim().toLowerCase();
    if (normalizedUsername.isEmpty || password.isEmpty) {
      throw ArgumentError('Username and password are required');
    }

    return db.transaction((txn) async {
      final admins = await txn.query(
        DatabaseConstants.tableUsers,
        columns: [DatabaseConstants.colId],
        where: 'LOWER(${DatabaseConstants.colUserRole}) IN (?, ?)',
        whereArgs: ['admin', 'super_admin'],
        limit: 1,
      );
      if (admins.isNotEmpty) {
        throw StateError('An admin account already exists');
      }

      return txn.insert(DatabaseConstants.tableUsers, {
        DatabaseConstants.colUserRole: 'admin',
        DatabaseConstants.colUserUsername: normalizedUsername,
        DatabaseConstants.colUserPassword: password,
        DatabaseConstants.colStatus: 1,
        DatabaseConstants.colCreatedAt: DateTime.now().toIso8601String(),
      });
    });
  }

  Future<int> insertUser(UserModel user) async {
    final db = await _dbHelper.database;
    if (db == null) return 0;
    final data = Map<String, dynamic>.from(user.toMap())..remove('id');
    return await db.insert(DatabaseConstants.tableUsers, data);
  }

  Future<UserModel?> login(String username, String password) async {
    final db = await _dbHelper.database;
    if (db == null) return null;
    final List<Map<String, dynamic>> maps = await db.query(
      DatabaseConstants.tableUsers,
      where:
          '(LOWER(${DatabaseConstants.colUserUsername}) = LOWER(?) OR '
          'LOWER(${DatabaseConstants.colUserEmail}) = LOWER(?)) AND '
          '${DatabaseConstants.colUserPassword} = ? AND ${DatabaseConstants.colStatus} = 1',
      whereArgs: [username.trim(), username.trim(), password],
    );
    if (maps.isNotEmpty) {
      return UserModel.fromMap(maps.first);
    }
    return null;
  }

  Future<int> upsertCredentials({
    required String role,
    required String username,
    required String email,
    required String password,
    String? phone,
  }) async {
    final db = await _dbHelper.database;
    if (db == null) return 0;
    final normalizedEmail = email.trim().toLowerCase();
    final normalizedUsername = username.trim().toLowerCase();
    if (normalizedUsername.isEmpty ||
        normalizedEmail.isEmpty ||
        password.isEmpty) {
      throw ArgumentError('Username, email and password are required');
    }
    final existing = await db.query(
      DatabaseConstants.tableUsers,
      columns: [DatabaseConstants.colId],
      where:
          'LOWER(${DatabaseConstants.colUserEmail}) = ? OR LOWER(${DatabaseConstants.colUserUsername}) = ?',
      whereArgs: [normalizedEmail, normalizedEmail],
      limit: 1,
    );
    final data = <String, dynamic>{
      DatabaseConstants.colUserRole: role.toLowerCase(),
      DatabaseConstants.colUserUsername: normalizedUsername,
      DatabaseConstants.colUserPassword: password,
      DatabaseConstants.colUserEmail: normalizedEmail,
      DatabaseConstants.colUserPhone: phone,
      DatabaseConstants.colStatus: 1,
      DatabaseConstants.colCreatedAt: DateTime.now().toIso8601String(),
    };
    if (existing.isEmpty) return db.insert(DatabaseConstants.tableUsers, data);
    final id = existing.first[DatabaseConstants.colId] as int;
    await db.update(
      DatabaseConstants.tableUsers,
      data,
      where: '${DatabaseConstants.colId} = ?',
      whereArgs: [id],
    );
    return id;
  }

  Future<UserModel?> getUserByEmail(String email) async {
    final db = await _dbHelper.database;
    if (db == null || email.trim().isEmpty) return null;
    final rows = await db.query(
      DatabaseConstants.tableUsers,
      where: 'LOWER(${DatabaseConstants.colUserEmail}) = LOWER(?)',
      whereArgs: [email.trim()],
      limit: 1,
    );
    return rows.isEmpty ? null : UserModel.fromMap(rows.first);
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
