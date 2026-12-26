import 'package:sqflite/sqflite.dart';
import '../database/database_helper.dart';
import '../models/parent_model.dart';
import '../models/student_model.dart';

class AdmissionRepository {
  static const declarationText =
      'I hereby declare that all information provided in this Admission Form is true, accurate and complete to the best of my knowledge. I undertake to promptly notify the school administration of any changes to the information provided.\nI confirm that I have read and understood the school\'s rules, regulations, discipline policy and fee structure, and agree to abide by them. I undertake to ensure my child\'s regular attendance, punctuality, academic progress and respectful conduct.\nI agree to pay all approved school fees and applicable charges in accordance with the school\'s prescribed fee schedule and payment policy. I further undertake to cooperate with the school administration and teaching staff in all matters relating to my child\'s education, safety, discipline and overall development.\nI understand that failure to comply with the school\'s rules, regulations or policies may result in appropriate action in accordance with the school\'s established policies.';

  final DatabaseHelper _helper = DatabaseHelper();

  Future<int> save({
    required StudentModel student,
    required ParentModel parent,
    required bool acceptedDeclaration,
    required String declarationParentName,
    int? confirmedFamilyId,
    int? admissionInquiryId,
    bool editing = false,
    bool isReAdmission = false,
  }) async {
    final db = await _helper.database;
    if (db == null) throw StateError('Database is unavailable');
    return db.transaction((txn) async {
      final formB = student.formB?.trim();
      if (formB != null && formB.isNotEmpty) {
        final matches = await txn.query(
          'students',
          columns: ['id'],
          where:
              "REPLACE(REPLACE(student_form_b,'-',''),' ','') = ? AND (? IS NULL OR id <> ?)",
          whereArgs: [
            formB.replaceAll(RegExp(r'[- ]'), ''),
            student.id,
            student.id,
          ],
          limit: 1,
        );
        if (matches.isNotEmpty)
          throw StateError('A student with this B-Form already exists');
      }
      var parentId = student.parentId;
      var familyId = confirmedFamilyId ?? student.familyId;
      final confirmedExistingFamily = confirmedFamilyId != null;
      if (familyId == null) {
        familyId = await txn.insert('families', {
          'family_id': 'FAM-${DateTime.now().microsecondsSinceEpoch}',
          'father_cnic': parent.fatherCnic,
          'father_mobile': parent.fatherMobile ?? parent.phone,
          'father_name': parent.fatherName,
          'created_at': DateTime.now().toIso8601String(),
        });
      } else {
        final rows = await txn.query(
          'families',
          columns: ['id'],
          where: 'id=?',
          whereArgs: [familyId],
          limit: 1,
        );
        if (rows.isEmpty) throw StateError('Selected family no longer exists');
      }
      if (!editing && parentId == null && confirmedExistingFamily) {
        final existingProfiles = await txn.query(
          'family_parents',
          columns: ['parent_id'],
          where: 'family_id=?',
          whereArgs: [familyId],
          orderBy: 'parent_id',
          limit: 1,
        );
        if (existingProfiles.isNotEmpty) {
          parentId = existingProfiles.first['parent_id'] as int;
        }
      }
      final parentData = Map<String, Object?>.from(parent.toMap())
        ..remove('id')
        ..['family_id'] = familyId
        ..['phone'] = parent.fatherMobile ?? parent.phone;
      if (parentId == null) {
        parentId = await txn.insert('parents', parentData);
      } else {
        parentData.remove('parent_id');
        await txn.update(
          'parents',
          parentData,
          where: 'id=?',
          whereArgs: [parentId],
        );
      }
      final data = Map<String, Object?>.from(student.toMap())
        ..remove('id')
        ..['parent_id'] = parentId
        ..['family_id'] = familyId
        ..['lifecycle_status'] = student.status == 1 ? 'Active' : 'Inactive';
      int studentRowId;
      if (editing && student.id != null) {
        studentRowId = student.id!;
        await txn.update(
          'students',
          data,
          where: 'id=?',
          whereArgs: [studentRowId],
        );
      } else {
        final admissionNo = student.admissionNo?.trim().isNotEmpty == true
            ? student.admissionNo!.trim()
            : await _nextAdmissionNumber(txn);
        data['admission_no'] = admissionNo;
        var currentStudentId = student.studentId?.trim().isNotEmpty == true
            ? student.studentId!.trim()
            : await _nextStudentId(txn);
        var suffix = 1;
        while ((await txn.query(
          'students',
          columns: ['id'],
          where: 'student_id=?',
          whereArgs: [currentStudentId],
          limit: 1,
        )).isNotEmpty) {
          currentStudentId = '${await _nextStudentId(txn)}-$suffix';
          suffix++;
        }
        data['student_id'] = currentStudentId;
        studentRowId = await txn.insert('students', data);
      }
      await txn.insert('family_students', {
        'family_id': familyId,
        'student_id': studentRowId,
      }, conflictAlgorithm: ConflictAlgorithm.replace);
      await txn.insert('family_parents', {
        'family_id': familyId,
        'parent_id': parentId,
      }, conflictAlgorithm: ConflictAlgorithm.ignore);
      if (!editing) {
        await txn.insert('admission_history', {
          'student_id': studentRowId,
          'admission_no': student.admissionNo?.trim().isNotEmpty == true
              ? student.admissionNo!.trim()
              : await _admissionNumberFor(txn, studentRowId),
          'session': student.session,
          'class_id': student.classId,
          'section_id': student.sectionId,
          'admission_date':
              student.admissionDate ??
              DateTime.now().toIso8601String().substring(0, 10),
          'admission_type': student.admissionType ?? 'New',
          'status': 'Active',
          'created_at': DateTime.now().toIso8601String(),
        });
        if (acceptedDeclaration) {
          await txn.insert('declarations', {
            'student_id': studentRowId,
            'text_version': declarationText,
            'accepted': 1,
            'parent_name': declarationParentName.trim(),
            'accepted_date': DateTime.now().toIso8601String().substring(0, 10),
            'created_at': DateTime.now().toIso8601String(),
          });
        }
        for (final document in const [
          'B-Form/DOB copy',
          'Father CNIC',
          'Photo',
          'Previous Result Card',
          'School Leaving Certificate',
          'Signed Declaration',
        ]) {
          await txn.insert('student_documents', {
            'student_id': studentRowId,
            'document_type': document,
            'status': 'Pending',
            'updated_at': DateTime.now().toIso8601String(),
          }, conflictAlgorithm: ConflictAlgorithm.ignore);
        }
        if (admissionInquiryId != null) {
          final changed = await txn.update(
            'admission_inquiries',
            {
              'status': 'Admitted',
              'converted_student_id': studentRowId,
              'converted_at': DateTime.now().toIso8601String(),
              'next_follow_up_date': null,
              'updated_at': DateTime.now().toIso8601String(),
            },
            where: 'id=? AND converted_student_id IS NULL',
            whereArgs: [admissionInquiryId],
          );
          if (changed != 1)
            throw StateError(
              'This inquiry was already converted or no longer exists.',
            );
        }
      }
      if (editing && isReAdmission) {
        final readmissionDate = DateTime.now().toIso8601String().substring(
          0,
          10,
        );
        await txn.update(
          'students',
          {
            'status': 1,
            'lifecycle_status': 'Active',
            'admission_date': readmissionDate,
            'admission_type': 'Re-admission',
          },
          where: 'id=?',
          whereArgs: [studentRowId],
        );
        await txn.insert('admission_history', {
          'student_id': studentRowId,
          'admission_no':
              student.admissionNo ??
              await _admissionNumberFor(txn, studentRowId),
          'session': student.session,
          'class_id': student.classId,
          'section_id': student.sectionId,
          'admission_date': readmissionDate,
          'admission_type': 'Re-admission',
          'status': 'Active',
          'created_at': DateTime.now().toIso8601String(),
        });
      }
      return studentRowId;
    });
  }

  Future<String> _nextAdmissionNumber(Transaction txn) async {
    final rows = await txn.rawQuery(
      "SELECT COALESCE(MAX(id),0)+1 AS n FROM students",
    );
    var candidate =
        'ADM-${DateTime.now().year}-${(rows.first['n'] as int).toString().padLeft(5, '0')}';
    while ((await txn.query(
      'students',
      columns: ['id'],
      where: 'admission_no=?',
      whereArgs: [candidate],
      limit: 1,
    )).isNotEmpty) {
      final next = int.parse(candidate.split('-').last) + 1;
      candidate =
          'ADM-${DateTime.now().year}-${next.toString().padLeft(5, '0')}';
    }
    return candidate;
  }

  Future<String> _nextStudentId(Transaction txn) async {
    final year = DateTime.now().year;
    final rows = await txn.query(
      'students',
      columns: ['student_id'],
      where: 'student_id LIKE ?',
      whereArgs: ['%-IESZM-$year'],
    );
    var highestSequence = 0;
    final pattern = RegExp(r'^(\d+)-IESZM-\d{4}$');
    for (final row in rows) {
      final match = pattern.firstMatch(row['student_id'] as String? ?? '');
      final sequence = int.tryParse(match?.group(1) ?? '');
      if (sequence != null && sequence > highestSequence) {
        highestSequence = sequence;
      }
    }
    return '${(highestSequence + 1).toString().padLeft(3, '0')}-IESZM-$year';
  }

  Future<List<Map<String, Object?>>> getAdmissionHistory(int studentId) async {
    final db = await _helper.database;
    if (db == null) return [];
    return db.query(
      'admission_history',
      where: 'student_id=?',
      whereArgs: [studentId],
      orderBy: 'admission_date DESC, id DESC',
    );
  }

  Future<List<Map<String, Object?>>> getWithdrawalHistory(int studentId) async {
    final db = await _helper.database;
    if (db == null) return [];
    return db.query(
      'student_withdrawals',
      where: 'student_id=?',
      whereArgs: [studentId],
      orderBy: 'withdrawal_date DESC, id DESC',
    );
  }

  Future<void> withdrawStudent({
    required int studentId,
    required String reason,
    required DateTime withdrawalDate,
    String? destinationSchool,
  }) async {
    final db = await _helper.database;
    if (db == null) throw StateError('Database is unavailable');
    await db.transaction((txn) async {
      final students = await txn.query(
        'students',
        columns: ['id'],
        where: 'id=? AND COALESCE(status,1)<>0',
        whereArgs: [studentId],
        limit: 1,
      );
      if (students.isEmpty) throw StateError('Student is not active');
      final now = DateTime.now().toIso8601String();
      final date = withdrawalDate.toIso8601String().substring(0, 10);
      await txn.update(
        'students',
        {'status': 0, 'lifecycle_status': 'Withdrawn'},
        where: 'id=?',
        whereArgs: [studentId],
      );
      await txn.update(
        'admission_history',
        {'status': 'Withdrawn'},
        where: "student_id=? AND status='Active'",
        whereArgs: [studentId],
      );
      await txn.insert('student_withdrawals', {
        'student_id': studentId,
        'withdrawal_date': date,
        'reason': reason.trim(),
        'destination_school': destinationSchool?.trim().isEmpty == true
            ? null
            : destinationSchool?.trim(),
        'created_at': now,
      });
    });
  }

  Future<String> _admissionNumberFor(Transaction txn, int id) async {
    final rows = await txn.query(
      'students',
      columns: ['admission_no'],
      where: 'id=?',
      whereArgs: [id],
      limit: 1,
    );
    return rows.first['admission_no'] as String;
  }
}
