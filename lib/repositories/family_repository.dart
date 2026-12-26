import 'package:sqflite/sqflite.dart';
import '../database/database_helper.dart';

class FamilyRepository {
  final DatabaseHelper _helper = DatabaseHelper();

  Future<List<Map<String, Object?>>> suggest({
    String? fatherCnic,
    String? mobile,
  }) async {
    final db = await _helper.database;
    if (db == null) return [];
    final cnic = _digits(fatherCnic);
    final phone = _digits(mobile);
    if (cnic.isEmpty && phone.isEmpty) return [];
    return db.rawQuery(
      '''
      SELECT DISTINCT f.id, f.family_id, f.father_name, f.sibling_discount_enabled
      FROM families f JOIN family_parents fp ON fp.family_id=f.id
      JOIN parents p ON p.id=fp.parent_id
      WHERE (?<>'' AND REPLACE(REPLACE(COALESCE(p.father_cnic,''),'-',''),' ','')=?)
         OR (?<>'' AND REPLACE(REPLACE(COALESCE(p.father_mobile,p.phone,''),'-',''),' ','')=?)
      ORDER BY f.id DESC LIMIT 10
    ''',
      [cnic, cnic, phone, phone],
    );
  }

  Future<int> linkStudent({
    required int familyId,
    required int studentId,
  }) async {
    final db = await _helper.database;
    if (db == null) return 0;
    return db.transaction((txn) async {
      final family = await txn.query(
        'families',
        columns: ['id'],
        where: 'id=?',
        whereArgs: [familyId],
        limit: 1,
      );
      final student = await txn.query(
        'students',
        columns: ['id', 'parent_id'],
        where: 'id=?',
        whereArgs: [studentId],
        limit: 1,
      );
      if (family.isEmpty || student.isEmpty)
        throw StateError('Family or student no longer exists');
      await txn.insert('family_students', {
        'family_id': familyId,
        'student_id': studentId,
      }, conflictAlgorithm: ConflictAlgorithm.replace);
      await txn.update(
        'students',
        {'family_id': familyId},
        where: 'id=?',
        whereArgs: [studentId],
      );
      final parentId = student.first['parent_id'] as int?;
      if (parentId != null) {
        await txn.insert('family_parents', {
          'family_id': familyId,
          'parent_id': parentId,
        }, conflictAlgorithm: ConflictAlgorithm.ignore);
        await txn.update(
          'parents',
          {'family_id': familyId},
          where: 'id=?',
          whereArgs: [parentId],
        );
      }
      return 1;
    });
  }

  Future<List<Map<String, Object?>>> siblings(int familyId) async {
    final db = await _helper.database;
    if (db == null) return [];
    return db.rawQuery(
      '''
      SELECT s.id, s.student_id, s.admission_no, s.first_name, s.last_name,
        s.status, c.class_name, c.section
      FROM family_students fs JOIN students s ON s.id=fs.student_id
      LEFT JOIN classes c ON c.id=s.class_id
      WHERE fs.family_id=? ORDER BY s.first_name,s.last_name,s.id
    ''',
      [familyId],
    );
  }

  Future<int> setSiblingDiscount({
    required int familyId,
    required bool enabled,
    String? rule,
  }) async {
    final db = await _helper.database;
    if (db == null) return 0;
    // This is configuration only. No fee calculation reads or applies it.
    return db.update(
      'families',
      {
        'sibling_discount_enabled': enabled ? 1 : 0,
        'sibling_discount_rule': enabled ? rule : null,
      },
      where: 'id=?',
      whereArgs: [familyId],
    );
  }

  String _digits(String? value) => (value ?? '').replaceAll(RegExp(r'\D'), '');
}
