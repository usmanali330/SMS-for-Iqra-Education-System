import 'package:sqflite/sqflite.dart';

import '../database/database_helper.dart';

class StudentLifecycleRepository {
  final DatabaseHelper _helper = DatabaseHelper();

  Future<List<Map<String, Object?>>> activeStudents() async {
    final db = await _database();
    return db.rawQuery('''
      SELECT s.id, s.student_id, s.admission_no, s.first_name, s.last_name,
        s.father_name, s.student_form_b, s.father_nic, s.date_of_birth,
        s.admission_date, s.class_id, s.address, c.class_name,
        (SELECT class_id FROM admission_history h
          WHERE h.student_id=s.id ORDER BY h.admission_date ASC, h.id ASC LIMIT 1
        ) AS admitted_class_id,
        COALESCE((SELECT SUM(MAX(f.amount - COALESCE(f.discount_amount,0) -
          COALESCE((SELECT SUM(p.amount) FROM payments p
            WHERE p.fee_id=f.id AND COALESCE(p.is_voided,0)=0),0),0))
          FROM fees f WHERE f.student_id=s.id),0) AS arrears_due
      FROM students s LEFT JOIN classes c ON c.id=s.class_id
      WHERE COALESCE(s.status,1)<>0
      ORDER BY s.first_name, s.last_name
    ''');
  }

  Future<List<Map<String, Object?>>> classes() async {
    final db = await _database();
    return db.query('classes', orderBy: 'class_name, section');
  }

  Future<List<Map<String, Object?>>> withdrawals({
    String? status,
    int? year,
    int? classId,
    String? query,
  }) async {
    final db = await _database();
    final clauses = <String>[];
    final args = <Object?>[];
    if (status != null) {
      clauses.add('w.status=?');
      args.add(status);
    }
    if (year != null) {
      clauses.add("substr(w.withdrawal_date,1,4)=?");
      args.add(year.toString());
    }
    if (classId != null) {
      clauses.add('w.withdrawn_class_id=?');
      args.add(classId);
    }
    final search = query?.trim();
    if (search != null && search.isNotEmpty) {
      clauses.add(
        '(w.student_name LIKE ? OR w.admission_no LIKE ? OR w.student_serial LIKE ? OR w.father_name LIKE ?)',
      );
      final pattern = '%$search%';
      args.addAll([pattern, pattern, pattern, pattern]);
    }
    final where = clauses.isEmpty ? '' : 'WHERE ${clauses.join(' AND ')}';
    return db.rawQuery('''
      SELECT w.*, c.class_name AS withdrawn_class_name,
        ac.class_name AS admitted_class_name
      FROM student_withdrawals w
      LEFT JOIN classes c ON c.id=w.withdrawn_class_id
      LEFT JOIN classes ac ON ac.id=w.admitted_class_id
      $where
      ORDER BY w.withdrawal_date DESC, w.id DESC
    ''', args);
  }

  Future<int> createWithdrawal({
    required int studentId,
    required int withdrawnClassId,
    required DateTime withdrawalDate,
    required String reason,
    String? otherReason,
  }) async {
    final db = await _database();
    return db.transaction((txn) async {
      final rows = await txn.rawQuery(
        '''
        SELECT s.*, c.class_name AS current_class_name,
          (SELECT class_id FROM admission_history h
            WHERE h.student_id=s.id
            ORDER BY h.admission_date ASC, h.id ASC LIMIT 1
          ) AS admitted_class_id,
          COALESCE((SELECT SUM(MAX(f.amount - COALESCE(f.discount_amount,0) -
            COALESCE((SELECT SUM(p.amount) FROM payments p
              WHERE p.fee_id=f.id AND COALESCE(p.is_voided,0)=0),0),0))
            FROM fees f WHERE f.student_id=s.id),0) AS arrears_due
        FROM students s LEFT JOIN classes c ON c.id=s.class_id
        WHERE s.id=? AND COALESCE(s.status,1)<>0
      ''',
        [studentId],
      );
      if (rows.isEmpty) throw StateError('Student is not active.');
      final student = rows.first;
      final classRows = await txn.query(
        'classes',
        columns: ['id'],
        where: 'id=?',
        whereArgs: [withdrawnClassId],
        limit: 1,
      );
      if (classRows.isEmpty) throw StateError('Selected class was not found.');
      final fullName = [
        student['first_name'],
        student['last_name'],
      ].whereType<String>().where((part) => part.trim().isNotEmpty).join(' ');
      final now = DateTime.now().toIso8601String();
      return txn.insert('student_withdrawals', {
        'student_id': studentId,
        'admission_no': student['admission_no'],
        'student_serial': student['student_id'] ?? student['id'].toString(),
        'student_name': fullName,
        'father_name': student['father_name'],
        'student_cnic': student['student_form_b'],
        'father_cnic': student['father_nic'],
        'date_of_birth': student['date_of_birth'],
        'current_class_name': student['current_class_name'],
        'admitted_class_id':
            student['admitted_class_id'] ?? student['class_id'],
        'withdrawn_class_id': withdrawnClassId,
        'address': student['address'],
        'arrears_due': student['arrears_due'],
        'withdrawal_date': withdrawalDate.toIso8601String().substring(0, 10),
        'reason': reason,
        'reason_other': reason == 'Other' ? otherReason?.trim() : null,
        'status': 'Pending',
        'created_at': now,
        'updated_at': now,
      });
    });
  }

  Future<void> setWithdrawalStatus({
    required int id,
    required String status,
    required String approvedBy,
    String? rejectionReason,
  }) async {
    final db = await _database();
    await db.transaction((txn) async {
      final rows = await txn.query(
        'student_withdrawals',
        columns: ['student_id', 'status'],
        where: 'id=?',
        whereArgs: [id],
        limit: 1,
      );
      if (rows.isEmpty) throw StateError('Withdrawal request was not found.');
      final current = rows.first['status'];
      if ((status == 'Approved' || status == 'Rejected') &&
          current != 'Pending') {
        throw StateError('Only pending withdrawals can be reviewed.');
      }
      if (status == 'Completed' && current != 'Approved') {
        throw StateError('Only approved withdrawals can be completed.');
      }
      if (!const {'Approved', 'Rejected', 'Completed'}.contains(status)) {
        throw ArgumentError.value(status, 'status');
      }
      final now = DateTime.now().toIso8601String();
      final changes = <String, Object?>{
        'status': status,
        'updated_at': now,
      };
      if (status == 'Approved') {
        changes.addAll({
          'approved_by': approvedBy.trim(),
          'approved_at': now,
          'rejection_reason': null,
          'rejected_by': null,
        });
      } else if (status == 'Rejected') {
        changes.addAll({
          'rejected_by': approvedBy.trim(),
          'rejection_reason': rejectionReason?.trim(),
        });
      }
      await txn.update(
        'student_withdrawals',
        changes,
        where: 'id=?',
        whereArgs: [id],
      );
      if (status == 'Completed') {
        final studentId = rows.first['student_id'] as int;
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
      }
    });
  }

  Future<List<Map<String, Object?>>> slcRecords({String? query}) async {
    final db = await _database();
    final search = query?.trim();
    if (search == null || search.isEmpty) {
      return db.rawQuery('''
        SELECT x.*, w.status AS withdrawal_status
        FROM student_slcs x
        LEFT JOIN student_withdrawals w ON w.id=x.withdrawal_id
        ORDER BY x.issue_date DESC, x.id DESC
      ''');
    }
    final pattern = '%$search%';
    return db.rawQuery(
      '''
      SELECT x.*, w.status AS withdrawal_status
      FROM student_slcs x
      LEFT JOIN student_withdrawals w ON w.id=x.withdrawal_id
      WHERE x.slc_number LIKE ? OR x.student_name LIKE ? OR x.admission_no LIKE ?
      ORDER BY x.issue_date DESC, x.id DESC
    ''',
      [pattern, pattern, pattern],
    );
  }

  Future<Map<String, Object?>?> withdrawalById(int id) async {
    final db = await _database();
    final rows = await db.rawQuery(
      '''
      SELECT w.*, c.class_name AS withdrawn_class_name,
        ac.class_name AS admitted_class_name
      FROM student_withdrawals w
      LEFT JOIN classes c ON c.id=w.withdrawn_class_id
      LEFT JOIN classes ac ON ac.id=w.admitted_class_id
      WHERE w.id=?
    ''',
      [id],
    );
    return rows.isEmpty ? null : rows.first;
  }

  Future<Map<String, Object?>?> verifySlc(String number) async {
    final db = await _database();
    final rows = await db.query(
      'student_slcs',
      where: 'UPPER(slc_number)=UPPER(?)',
      whereArgs: [number.trim()],
      limit: 1,
    );
    return rows.isEmpty ? null : rows.first;
  }

  Future<Map<String, Object?>?> slcById(int id) async {
    final db = await _database();
    final rows = await db.query(
      'student_slcs',
      where: 'id=?',
      whereArgs: [id],
      limit: 1,
    );
    return rows.isEmpty ? null : rows.first;
  }

  Future<int> issueSlc({
    required int withdrawalId,
    required String registrationNo,
    required String principalName,
    required String issuedBy,
    required String conduct,
    required String reason,
    int? duplicateOfId,
  }) async {
    final db = await _database();
    return db.transaction((txn) async {
      final rows = await txn.rawQuery(
        '''
        SELECT w.*, s.student_form_b, s.admission_date,
          s.class_id AS present_class_id, c.class_name AS present_class_name,
          ac.class_name AS admitted_class_name
        FROM student_withdrawals w
        JOIN students s ON s.id=w.student_id
        LEFT JOIN classes c ON c.id=s.class_id
        LEFT JOIN classes ac ON ac.id=w.admitted_class_id
        WHERE w.id=? AND w.status='Completed'
      ''',
        [withdrawalId],
      );
      if (rows.isEmpty) {
        throw StateError(
          'Complete the approved withdrawal before issuing an SLC.',
        );
      }
      if (duplicateOfId != null) {
        final original = await txn.query(
          'student_slcs',
          columns: ['id', 'student_id', 'status'],
          where: 'id=?',
          whereArgs: [duplicateOfId],
          limit: 1,
        );
        if (original.isEmpty ||
            original.first['student_id'] != rows.first['student_id']) {
          throw StateError('The original SLC does not belong to this student.');
        }
      }
      final next =
          Sqflite.firstIntValue(
            await txn.rawQuery(
              'SELECT COALESCE(MAX(id),0)+1 FROM student_slcs',
            ),
          ) ??
          1;
      final today = DateTime.now().toIso8601String().substring(0, 10);
      final number =
          'SLC-${DateTime.now().year}-${next.toString().padLeft(6, '0')}';
      final withdrawal = rows.first;
      final actionAt = DateTime.now().toIso8601String();
      final slcId = await txn.insert('student_slcs', {
        'slc_number': number,
        'student_id': withdrawal['student_id'],
        'withdrawal_id': withdrawalId,
        'duplicate_of_id': duplicateOfId,
        'student_serial': withdrawal['student_serial'],
        'admission_no': withdrawal['admission_no'],
        'school_registration_no': registrationNo.trim(),
        'student_name': withdrawal['student_name'],
        'father_name': withdrawal['father_name'],
        'date_of_birth': withdrawal['date_of_birth'],
        'date_of_admission': withdrawal['admission_date'],
        'admitted_class_name': withdrawal['admitted_class_name'],
        'present_class_name': withdrawal['present_class_name'],
        'form_b': withdrawal['student_form_b'] ?? withdrawal['student_cnic'],
        'father_cnic': withdrawal['father_cnic'],
        'date_of_leaving': withdrawal['withdrawal_date'],
        'issue_date': today,
        'reason_for_leaving': reason.trim(),
        'conduct': conduct.trim(),
        'principal_name': principalName.trim(),
        'issued_by': issuedBy.trim(),
        'status': 'Issued',
        'created_at': actionAt,
      });
      await txn.insert('student_slc_history', {
        'slc_id': slcId,
        'action': duplicateOfId == null ? 'Issued' : 'Duplicate issued',
        'action_by': issuedBy.trim(),
        'action_at': actionAt,
        'notes': duplicateOfId == null
            ? null
            : 'Duplicate of SLC record $duplicateOfId',
      });
      return slcId;
    });
  }

  Future<void> recordSlcAction({
    required int slcId,
    required String action,
    required String actionBy,
    String? notes,
  }) async {
    final db = await _database();
    await db.transaction((txn) async {
      final rows = await txn.query(
        'student_slcs',
        columns: ['status'],
        where: 'id=?',
        whereArgs: [slcId],
        limit: 1,
      );
      if (rows.isEmpty) throw StateError('SLC record was not found.');
      if (action == 'Cancelled') {
        if (rows.first['status'] != 'Issued') {
          throw StateError('Only an issued SLC can be cancelled.');
        }
        await txn.update(
          'student_slcs',
          {'status': 'Cancelled'},
          where: 'id=?',
          whereArgs: [slcId],
        );
      } else if (action != 'Reprinted') {
        throw ArgumentError.value(action, 'action');
      }
      await txn.insert('student_slc_history', {
        'slc_id': slcId,
        'action': action,
        'action_by': actionBy.trim(),
        'action_at': DateTime.now().toIso8601String(),
        'notes': notes?.trim(),
      });
    });
  }

  Future<List<Map<String, Object?>>> slcHistory(int slcId) async {
    final db = await _database();
    return db.query(
      'student_slc_history',
      where: 'slc_id=?',
      whereArgs: [slcId],
      orderBy: 'action_at DESC, id DESC',
    );
  }

  Future<Map<String, Object?>> withdrawalReport({
    required int year,
    int? classId,
  }) async {
    final db = await _database();
    final args = <Object?>[year.toString()];
    final classClause = classId == null ? '' : ' AND w.withdrawn_class_id=?';
    if (classId != null) args.add(classId);
    final totals = await db.rawQuery('''
      SELECT COUNT(*) AS total,
        SUM(CASE WHEN w.status='Pending' THEN 1 ELSE 0 END) AS pending,
        SUM(CASE WHEN w.status='Approved' THEN 1 ELSE 0 END) AS approved,
        SUM(CASE WHEN w.status='Rejected' THEN 1 ELSE 0 END) AS rejected,
        SUM(CASE WHEN w.status='Completed' THEN 1 ELSE 0 END) AS completed
      FROM student_withdrawals w
      WHERE substr(w.withdrawal_date,1,4)=?$classClause
    ''', args);
    final byReason = await db.rawQuery('''
      SELECT reason, COUNT(*) AS count FROM student_withdrawals w
      WHERE substr(w.withdrawal_date,1,4)=?$classClause
      GROUP BY reason ORDER BY count DESC
    ''', args);
    final byClass = await db.rawQuery('''
      SELECT COALESCE(c.class_name,'Unknown') AS class_name, COUNT(*) AS count
      FROM student_withdrawals w LEFT JOIN classes c ON c.id=w.withdrawn_class_id
      WHERE substr(w.withdrawal_date,1,4)=?$classClause
      GROUP BY w.withdrawn_class_id ORDER BY count DESC
    ''', args);
    return {'totals': totals.first, 'reasons': byReason, 'classes': byClass};
  }

  Future<Database> _database() async {
    final db = await _helper.database;
    if (db == null) throw StateError('Database is unavailable.');
    return db;
  }
}
