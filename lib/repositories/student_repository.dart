import 'package:sqflite/sqflite.dart';
import '../database/database_helper.dart';
import '../database/database_constants.dart';
import '../models/student_model.dart';
import '../utils/pagination.dart';

class StudentRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  Future<int> insertStudent(
    StudentModel student, {
    int? admissionInquiryId,
  }) async {
    final db = await _dbHelper.database;
    if (db == null) return 0;
    final data = Map<String, dynamic>.from(student.toMap())..remove('id');
    if (admissionInquiryId == null) {
      return db.insert(DatabaseConstants.tableStudents, data);
    }
    return db.transaction((txn) async {
      final studentId = await txn.insert(DatabaseConstants.tableStudents, data);
      final now = DateTime.now().toIso8601String();
      final linked = await txn.update(
        DatabaseConstants.tableAdmissionInquiries,
        {
          'status': 'Admitted',
          'converted_student_id': studentId,
          'converted_at': now,
          'next_follow_up_date': null,
          'updated_at': now,
        },
        where: 'id=? AND converted_student_id IS NULL',
        whereArgs: [admissionInquiryId],
      );
      if (linked != 1) {
        throw StateError(
          'This inquiry was already converted or no longer exists.',
        );
      }
      return studentId;
    });
  }

  Future<bool> admissionNoExists(
    String admissionNo, {
    int? excludingStudentId,
  }) async {
    final db = await _dbHelper.database;
    if (db == null) return false;
    final rows = await db.query(
      DatabaseConstants.tableStudents,
      columns: [DatabaseConstants.colId],
      where: excludingStudentId == null
          ? '${DatabaseConstants.colStudentAdmissionNo} = ?'
          : '${DatabaseConstants.colStudentAdmissionNo} = ? AND ${DatabaseConstants.colId} <> ?',
      whereArgs: excludingStudentId == null
          ? [admissionNo.trim()]
          : [admissionNo.trim(), excludingStudentId],
      limit: 1,
    );
    return rows.isNotEmpty;
  }

  Future<List<Map<String, Object?>>> findAdmissionDuplicates({
    required String name,
    required String fatherName,
    required String dateOfBirth,
    int? excludingStudentId,
  }) async {
    final db = await _dbHelper.database;
    if (db == null) return [];
    final rows = await db.rawQuery(
      '''
      SELECT id, student_id, admission_no, first_name, father_name, date_of_birth
      FROM students
      WHERE LOWER(TRIM(first_name || ' ' || COALESCE(last_name,'')))=LOWER(TRIM(?))
        AND LOWER(TRIM(COALESCE(father_name,'')))=LOWER(TRIM(?))
        AND date_of_birth=? AND (? IS NULL OR id<>?)
      LIMIT 10
    ''',
      [name, fatherName, dateOfBirth, excludingStudentId, excludingStudentId],
    );
    return rows;
  }

  Future<Map<String, Object?>?> findReAdmissionRecord({
    required String name,
    required String fatherName,
    required String dateOfBirth,
    String? formB,
  }) async {
    final db = await _dbHelper.database;
    if (db == null) return null;
    final normalizedFormB = (formB ?? '').replaceAll(RegExp(r'[- ]'), '');
    final rows = await db.rawQuery(
      '''
      SELECT id, student_id, admission_no, first_name, father_name, date_of_birth
      FROM students
      WHERE (?<>'' AND REPLACE(REPLACE(student_form_b,'-',''),' ','')=?)
         OR (LOWER(TRIM(first_name || ' ' || COALESCE(last_name,'')))=LOWER(TRIM(?))
          AND LOWER(TRIM(COALESCE(father_name,'')))=LOWER(TRIM(?))
          AND date_of_birth=?)
      ORDER BY id DESC LIMIT 1
    ''',
      [normalizedFormB, normalizedFormB, name, fatherName, dateOfBirth],
    );
    return rows.isEmpty ? null : rows.first;
  }

  Future<int> getStudentCount({
    int? classId,
    int? status,
    String? query,
  }) async {
    final db = await _dbHelper.database;
    if (db == null) return 0;
    final parts = <String>[];
    final args = <Object?>[];
    _applyFilters(parts, args, classId: classId, status: status, query: query);
    final where = parts.isEmpty ? null : parts.join(' AND ');
    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM ${DatabaseConstants.tableStudents}${where != null ? ' WHERE $where' : ''}',
      args,
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<int> getActiveStudentCount() async {
    return getStudentCount(status: 1);
  }

  Future<Map<String, int>> getStudentStatusCounts() async {
    final db = await _dbHelper.database;
    if (db == null) return {'total': 0, 'active': 0, 'inactive': 0};
    final rows = await db.rawQuery('''
      SELECT COUNT(*) AS total,
        SUM(CASE WHEN COALESCE(status, 1) <> 0 THEN 1 ELSE 0 END) AS active,
        SUM(CASE WHEN COALESCE(status, 1) = 0 THEN 1 ELSE 0 END) AS inactive
      FROM ${DatabaseConstants.tableStudents}
    ''');
    final row = rows.first;
    return {
      'total': row['total'] as int? ?? 0,
      'active': row['active'] as int? ?? 0,
      'inactive': row['inactive'] as int? ?? 0,
    };
  }

  Future<List<StudentModel>> getStudentsPage({
    int limit = kPageSize,
    int offset = 0,
    int? classId,
    int? status,
    String? query,
  }) async {
    final db = await _dbHelper.database;
    if (db == null) return [];
    final parts = <String>[];
    final args = <Object?>[];
    _applyFilters(parts, args, classId: classId, status: status, query: query);
    final List<Map<String, dynamic>> maps = await db.query(
      DatabaseConstants.tableStudents,
      where: parts.isEmpty ? null : parts.join(' AND '),
      whereArgs: args.isEmpty ? null : args,
      orderBy: '${DatabaseConstants.colId} DESC',
      limit: limit,
      offset: offset,
    );
    return List.generate(maps.length, (i) => StudentModel.fromMap(maps[i]));
  }

  Future<List<StudentModel>> getAllStudents({int? limit, int? offset}) =>
      getStudentsPage(limit: limit ?? kPageSize, offset: offset ?? 0);

  Future<List<StudentModel>> getStudentsByIds(List<int> ids) async {
    if (ids.isEmpty) return [];
    final db = await _dbHelper.database;
    if (db == null) return [];
    final placeholders = List.filled(ids.length, '?').join(',');
    final maps = await db.query(
      DatabaseConstants.tableStudents,
      where: '${DatabaseConstants.colId} IN ($placeholders)',
      whereArgs: ids,
    );
    return List.generate(maps.length, (i) => StudentModel.fromMap(maps[i]));
  }

  Future<StudentModel?> findByIdentifier(String identifier) async {
    final trimmed = identifier.trim();
    if (trimmed.isEmpty) return null;
    final db = await _dbHelper.database;
    if (db == null) return null;
    final maps = await db.query(
      DatabaseConstants.tableStudents,
      where:
          '${DatabaseConstants.colStudentStudentId} = ? OR '
          '${DatabaseConstants.colStudentAdmissionNo} = ? OR '
          '${DatabaseConstants.colStudentRollNo} = ?',
      whereArgs: [trimmed, trimmed, trimmed],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return StudentModel.fromMap(maps.first);
  }

  Future<StudentModel?> getStudentById(int id) async {
    final db = await _dbHelper.database;
    if (db == null) return null;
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

  Future<List<StudentModel>> getStudentsByClass(
    int classId, {
    int? limit,
    int? offset,
  }) => getStudentsPage(
    classId: classId,
    limit: limit ?? kPageSize,
    offset: offset ?? 0,
  );

  Future<int> updateStudent(StudentModel student) async {
    final db = await _dbHelper.database;
    if (db == null) return 0;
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
    if (db == null) return 0;

    return await db.transaction((txn) async {
      final updated = await txn.update(
        DatabaseConstants.tableStudents,
        {DatabaseConstants.colStatus: 0, 'lifecycle_status': 'Inactive'},
        where: '${DatabaseConstants.colId} = ? AND COALESCE(status,1) <> 0',
        whereArgs: [id],
      );
      return updated == 0 ? 0 : -updated;
    });
  }

  Future<List<StudentModel>> searchStudents(
    String query, {
    int limit = kPageSize,
    int offset = 0,
  }) => getStudentsPage(query: query, limit: limit, offset: offset);

  Future<StudentModel?> getStudentByEmail(String email) async {
    final db = await _dbHelper.database;
    if (db == null || email.trim().isEmpty) return null;
    final rows = await db.query(
      DatabaseConstants.tableStudents,
      where: 'LOWER(${DatabaseConstants.colStudentEmail}) = LOWER(?)',
      whereArgs: [email.trim()],
      limit: 1,
    );
    return rows.isEmpty ? null : StudentModel.fromMap(rows.first);
  }

  Future<List<StudentModel>> getStudentsByParentId(int parentId) async {
    final db = await _dbHelper.database;
    if (db == null) return [];
    final rows = await db.query(
      DatabaseConstants.tableStudents,
      where: '${DatabaseConstants.colStudentParentId} = ?',
      whereArgs: [parentId],
      orderBy: '${DatabaseConstants.colStudentFirstName} ASC',
    );
    return rows.map(StudentModel.fromMap).toList();
  }

  void _applyFilters(
    List<String> parts,
    List<Object?> args, {
    int? classId,
    int? status,
    String? query,
  }) {
    if (classId != null) {
      parts.add('${DatabaseConstants.colStudentClassId} = ?');
      args.add(classId);
    }
    if (status != null) {
      parts.add('${DatabaseConstants.colStatus} = ?');
      args.add(status);
    } else {
      parts.add(
        '(${DatabaseConstants.colStatus} IS NULL OR ${DatabaseConstants.colStatus} <> 0)',
      );
    }
    final trimmed = query?.trim();
    if (trimmed != null && trimmed.isNotEmpty) {
      parts.add(
        '(${DatabaseConstants.colStudentFirstName} LIKE ? OR '
        '${DatabaseConstants.colStudentLastName} LIKE ? OR '
        '${DatabaseConstants.colStudentStudentId} LIKE ? OR '
        '${DatabaseConstants.colStudentAdmissionNo} LIKE ? OR '
        '${DatabaseConstants.colStudentRollNo} LIKE ? OR '
        '${DatabaseConstants.colStudentFatherName} LIKE ? OR '
        '${DatabaseConstants.colStudentMobileNo} LIKE ? OR '
        '(COALESCE(${DatabaseConstants.colStudentFirstName},\'\') || \' \' || '
        'COALESCE(${DatabaseConstants.colStudentLastName},\'\')) LIKE ?)',
      );
      final q = '%$trimmed%';
      args.addAll([q, q, q, q, q, q, q, q]);
    }
  }
}
