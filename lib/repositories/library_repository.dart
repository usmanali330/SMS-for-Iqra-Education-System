import 'package:sqflite/sqflite.dart';
import '../database/database_helper.dart';
import '../database/database_constants.dart';
import '../models/models.dart';

class LibraryRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  // Book Operations
  Future<int> insertBook(LibraryBook book) async {
    final db = await _dbHelper.database;
    if (db == null) return 0;
    final data = book.toJson();
    data.remove('id');
    return await db.insert(DatabaseConstants.tableLibraryBooks, data);
  }

  Future<List<LibraryBook>> getAllBooks({
    String? search,
    String? category,
    int limit = 100,
    int offset = 0,
  }) async {
    final db = await _dbHelper.database;
    if (db == null) return [];

    String? whereClause;
    List<dynamic> whereArgs = [];

    if (search != null || category != null) {
      List<String> conditions = [];
      if (search != null) {
        conditions.add('(title LIKE ? OR author LIKE ? OR isbn LIKE ?)');
        whereArgs.addAll(['%$search%', '%$search%', '%$search%']);
      }
      if (category != null) {
        conditions.add('category = ?');
        whereArgs.add(category);
      }
      whereClause = conditions.join(' AND ');
    }

    final List<Map<String, dynamic>> maps = await db.query(
      DatabaseConstants.tableLibraryBooks,
      where: whereClause,
      whereArgs: whereArgs,
      orderBy: 'created_at DESC, title ASC',
      limit: limit,
      offset: offset,
    );

    return List.generate(maps.length, (i) => LibraryBook.fromJson(maps[i]));
  }

  Future<int> updateBook(LibraryBook book) async {
    final db = await _dbHelper.database;
    if (db == null) return 0;
    final data = book.toJson();
    data.remove('id');
    return await db.update(
      DatabaseConstants.tableLibraryBooks,
      data,
      where: 'id = ?',
      whereArgs: [book.id],
    );
  }

  Future<int> deleteBook(String id) async {
    final db = await _dbHelper.database;
    if (db == null) return 0;
    return await db.delete(
      DatabaseConstants.tableLibraryBooks,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<LibraryBook?> getBookById(String id) async {
    final db = await _dbHelper.database;
    if (db == null) return null;
    final List<Map<String, dynamic>> maps = await db.query(
      DatabaseConstants.tableLibraryBooks,
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isEmpty) return null;
    return LibraryBook.fromJson(maps.first);
  }

  // Book Issue Operations
  Future<int> issueBook(BookIssue issue) async {
    final db = await _dbHelper.database;
    if (db == null) return 0;

    // Begin transaction
    final batch = db.batch();

    // Insert issue record
    final issueData = issue.toJson();
    issueData.remove('id');
    batch.insert(DatabaseConstants.tableBookIssues, issueData);

    // Update available quantity
    batch.rawUpdate(
      'UPDATE ${DatabaseConstants.tableLibraryBooks} SET available_quantity = available_quantity - 1 WHERE id = ? AND available_quantity > 0',
      [issue.bookId],
    );

    final results = await batch.commit();
    return results.first as int;
  }

  Future<int> returnBook(String issueId) async {
    final db = await _dbHelper.database;
    if (db == null) return 0;

    // Get issue details
    final issues = await db.query(
      DatabaseConstants.tableBookIssues,
      where: 'id = ?',
      whereArgs: [issueId],
    );

    if (issues.isEmpty) return 0;

    final issue = issues.first;
    final bookId = issue['book_id'];
    final returnDate = DateTime.now();
    final dueDate = DateTime.parse(issue['due_date'] as String);
    
    // Calculate fine if overdue (1 per day)
    double fine = 0.0;
    if (returnDate.isAfter(dueDate)) {
      final daysLate = returnDate.difference(dueDate).inDays;
      fine = daysLate * 1.0;
    }

    // Begin transaction
    final batch = db.batch();

    // Update issue record
    batch.rawUpdate(
      'UPDATE ${DatabaseConstants.tableBookIssues} SET status = ?, return_date = ?, fine = ? WHERE id = ?',
      ['returned', returnDate.toIso8601String(), fine, issueId],
    );

    // Update available quantity
    batch.rawUpdate(
      'UPDATE ${DatabaseConstants.tableLibraryBooks} SET available_quantity = available_quantity + 1 WHERE id = ?',
      [bookId],
    );

    final results = await batch.commit();
    return results.first as int;
  }

  Future<List<BookIssue>> getActiveIssues({
    int? studentId,
    int? bookId,
    bool overdueOnly = false,
  }) async {
    final db = await _dbHelper.database;
    if (db == null) return [];

    List<String> conditions = ['status = ?'];
    List<dynamic> whereArgs = ['issued'];

    if (studentId != null) {
      conditions.add('student_id = ?');
      whereArgs.add(studentId);
    }

    if (bookId != null) {
      conditions.add('book_id = ?');
      whereArgs.add(bookId);
    }

    if (overdueOnly) {
      conditions.add('due_date < ?');
      whereArgs.add(DateTime.now().toIso8601String());
    }

    final List<Map<String, dynamic>> maps = await db.rawQuery('''
      SELECT bi.*, lb.title as book_title
      FROM ${DatabaseConstants.tableBookIssues} bi
      LEFT JOIN ${DatabaseConstants.tableLibraryBooks} lb ON bi.book_id = lb.id
      WHERE ${conditions.join(' AND ')}
      ORDER BY bi.due_date ASC
    ''', whereArgs);

    return List.generate(maps.length, (i) => BookIssue.fromJson(maps[i]));
  }

  Future<List<BookIssue>> getIssueHistory({
    int? studentId,
    int limit = 50,
    int offset = 0,
  }) async {
    final db = await _dbHelper.database;
    if (db == null) return [];

    String? whereClause;
    List<dynamic> whereArgs = [];

    if (studentId != null) {
      whereClause = 'WHERE bi.student_id = ?';
      whereArgs.add(studentId);
    } else {
      whereClause = '';
    }

    final List<Map<String, dynamic>> maps = await db.rawQuery('''
      SELECT bi.*, lb.title as book_title
      FROM ${DatabaseConstants.tableBookIssues} bi
      LEFT JOIN ${DatabaseConstants.tableLibraryBooks} lb ON bi.book_id = lb.id
      $whereClause
      ORDER BY bi.issue_date DESC
      LIMIT $limit OFFSET $offset
    ''', whereArgs);

    return List.generate(maps.length, (i) => BookIssue.fromJson(maps[i]));
  }

  Future<int> getActiveIssuesCount({int? studentId}) async {
    final db = await _dbHelper.database;
    if (db == null) return 0;

    String? whereClause = 'status = ?';
    List<dynamic> whereArgs = ['issued'];

    if (studentId != null) {
      whereClause += ' AND student_id = ?';
      whereArgs.add(studentId);
    }

    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM ${DatabaseConstants.tableBookIssues} WHERE $whereClause',
      whereArgs,
    );

    return (result.first['count'] as int?) ?? 0;
  }
}
