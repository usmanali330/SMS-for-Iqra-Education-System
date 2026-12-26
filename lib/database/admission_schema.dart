import 'package:sqflite/sqflite.dart';

/// Additive schema for family links and admission records. Existing student
/// rows and identifiers are retained in place.
class AdmissionSchema {
  static Future<void> migrate(DatabaseExecutor db) async {
    await db.execute('''CREATE TABLE IF NOT EXISTS families (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      family_id TEXT NOT NULL UNIQUE,
      father_cnic TEXT,
      father_mobile TEXT,
      father_name TEXT,
      sibling_discount_enabled INTEGER NOT NULL DEFAULT 0,
      sibling_discount_rule TEXT,
      created_at TEXT NOT NULL
    )''');
    await db.execute('''CREATE TABLE IF NOT EXISTS family_students (
      family_id INTEGER NOT NULL,
      student_id INTEGER NOT NULL UNIQUE,
      PRIMARY KEY(family_id, student_id),
      FOREIGN KEY(family_id) REFERENCES families(id) ON DELETE RESTRICT,
      FOREIGN KEY(student_id) REFERENCES students(id) ON DELETE RESTRICT
    )''');
    await db.execute('''CREATE TABLE IF NOT EXISTS family_parents (
      family_id INTEGER NOT NULL,
      parent_id INTEGER NOT NULL,
      PRIMARY KEY(family_id, parent_id),
      FOREIGN KEY(family_id) REFERENCES families(id) ON DELETE RESTRICT,
      FOREIGN KEY(parent_id) REFERENCES parents(id) ON DELETE RESTRICT
    )''');
    await db.execute('''CREATE TABLE IF NOT EXISTS migration_issues (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      migration_version INTEGER NOT NULL,
      issue_type TEXT NOT NULL,
      issue_detail TEXT NOT NULL,
      created_at TEXT NOT NULL
    )''');

    await _addColumn(db, 'students', 'family_id', 'INTEGER');
    await _addColumn(db, 'students', 'session', 'TEXT');
    await _addColumn(db, 'students', 'class_applied_for', 'TEXT');
    await _addColumn(
      db,
      'students',
      'admission_type',
      "TEXT NOT NULL DEFAULT 'New'",
    );
    await _addColumn(db, 'students', 'photo_path', 'TEXT');
    await _addColumn(db, 'students', 'father_mobile', 'TEXT');
    await _addColumn(db, 'students', 'mother_mobile', 'TEXT');
    await _addColumn(db, 'students', 'mother_occupation', 'TEXT');
    await _addColumn(db, 'students', 'guardian_relationship', 'TEXT');
    await _addColumn(db, 'students', 'emergency_contact', 'TEXT');
    await _addColumn(db, 'students', 'permanent_address', 'TEXT');
    await _addColumn(db, 'students', 'province', 'TEXT');
    await _addColumn(db, 'students', 'previous_school', 'TEXT');
    await _addColumn(db, 'students', 'previous_class', 'TEXT');
    await _addColumn(db, 'students', 'school_leaving_certificate', 'TEXT');
    await _addColumn(db, 'students', 'allergies', 'TEXT');
    await _addColumn(db, 'students', 'medical_conditions', 'TEXT');
    await _addColumn(
      db,
      'students',
      'allergies_present',
      'INTEGER NOT NULL DEFAULT 0',
    );
    await _addColumn(
      db,
      'students',
      'lifecycle_status',
      "TEXT NOT NULL DEFAULT 'Active'",
    );
    await db.execute(
      "UPDATE students SET lifecycle_status=CASE WHEN COALESCE(status,1)=1 THEN 'Active' ELSE 'Inactive' END",
    );

    await _addColumn(db, 'parents', 'family_id', 'INTEGER');
    await _addColumn(db, 'parents', 'father_cnic', 'TEXT');
    await _addColumn(db, 'parents', 'father_mobile', 'TEXT');
    await _addColumn(db, 'parents', 'mother_mobile', 'TEXT');
    await _addColumn(db, 'parents', 'mother_occupation', 'TEXT');
    await _addColumn(db, 'parents', 'guardian_name', 'TEXT');
    await _addColumn(db, 'parents', 'guardian_relationship', 'TEXT');
    await _addColumn(db, 'parents', 'emergency_contact', 'TEXT');

    await db.execute('''CREATE TABLE IF NOT EXISTS admission_history (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      student_id INTEGER NOT NULL,
      admission_no TEXT NOT NULL,
      session TEXT,
      class_id INTEGER,
      section_id INTEGER,
      admission_date TEXT NOT NULL,
      admission_type TEXT NOT NULL DEFAULT 'New',
      status TEXT NOT NULL DEFAULT 'Active',
      created_at TEXT NOT NULL,
      FOREIGN KEY(student_id) REFERENCES students(id) ON DELETE RESTRICT,
      FOREIGN KEY(class_id) REFERENCES classes(id) ON DELETE SET NULL
    )''');
    await migrateStudentRecords(db);
    await db.execute('''CREATE TABLE IF NOT EXISTS declarations (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      student_id INTEGER NOT NULL,
      text_version TEXT NOT NULL,
      accepted INTEGER NOT NULL DEFAULT 0,
      parent_name TEXT NOT NULL,
      accepted_date TEXT NOT NULL,
      created_at TEXT NOT NULL,
      FOREIGN KEY(student_id) REFERENCES students(id) ON DELETE RESTRICT
    )''');
    await db.execute('''CREATE TABLE IF NOT EXISTS student_documents (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      student_id INTEGER NOT NULL,
      document_type TEXT NOT NULL,
      status TEXT NOT NULL DEFAULT 'Pending' CHECK(status IN ('Uploaded','Pending','Not Required')),
      relative_path TEXT,
      original_name TEXT,
      mime_type TEXT,
      size_bytes INTEGER,
      updated_at TEXT NOT NULL,
      FOREIGN KEY(student_id) REFERENCES students(id) ON DELETE RESTRICT,
      UNIQUE(student_id, document_type)
    )''');

    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_students_family_id ON students(family_id)',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_parents_family_id ON parents(family_id)',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_admission_history_student ON admission_history(student_id, admission_date)',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_student_documents_status ON student_documents(status, document_type)',
    );
    await _uniqueIfClean(
      db,
      "SELECT REPLACE(REPLACE(student_form_b,'-',''),' ','') AS normalized, COUNT(*) AS n FROM students WHERE student_form_b IS NOT NULL AND TRIM(student_form_b)<>'' GROUP BY normalized HAVING COUNT(*)>1 LIMIT 1",
      "CREATE UNIQUE INDEX IF NOT EXISTS uq_students_form_b_v23 ON students(REPLACE(REPLACE(student_form_b,'-',''),' ','')) WHERE student_form_b IS NOT NULL AND TRIM(student_form_b)<>''",
      issueType: 'duplicate_b_form',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_family_students_student ON family_students(student_id)',
    );

    // Existing students sharing one parent row become siblings in the same
    // family. Separate legacy parent rows remain separate until Admin confirms
    // an identifier match during a later admission.
    final referencedParents = await db.rawQuery('''
      SELECT DISTINCT p.id,p.parent_id,p.father_name,
        COALESCE(p.father_cnic,(SELECT s.father_nic FROM students s WHERE s.parent_id=p.id AND s.father_nic IS NOT NULL LIMIT 1)) AS father_cnic,
        COALESCE(p.father_mobile,p.phone) AS father_mobile,p.status
      FROM parents p JOIN students s ON s.parent_id=p.id
      ORDER BY p.id
    ''');
    for (final parent in referencedParents) {
      final parentRowId = parent['id'] as int;
      final existingFamily = await db.rawQuery(
        'SELECT family_id FROM family_parents WHERE parent_id=? LIMIT 1',
        [parentRowId],
      );
      var familyDbId = existingFamily.isNotEmpty
          ? (existingFamily.first['family_id'] as int)
          : 0;
      if (familyDbId == 0) {
        familyDbId = await db.insert('families', {
          'family_id':
              'FAM-LEGACY-${(parent['parent_id'] ?? parentRowId).toString().replaceAll(RegExp(r'[^A-Za-z0-9-]'), '')}',
          'father_cnic': parent['father_cnic'],
          'father_mobile': parent['father_mobile'],
          'father_name': parent['father_name'],
          'created_at': DateTime.now().toIso8601String(),
        });
        await db.insert('family_parents', {
          'family_id': familyDbId,
          'parent_id': parentRowId,
        });
        await db.update(
          'parents',
          {'family_id': familyDbId},
          where: 'id=?',
          whereArgs: [parentRowId],
        );
      }
      final children = await db.query(
        'students',
        columns: ['id'],
        where: 'parent_id=?',
        whereArgs: [parentRowId],
      );
      for (final child in children) {
        final childId = child['id'] as int;
        await db.insert('family_students', {
          'family_id': familyDbId,
          'student_id': childId,
        }, conflictAlgorithm: ConflictAlgorithm.ignore);
        await db.update(
          'students',
          {'family_id': familyDbId},
          where: 'id=?',
          whereArgs: [childId],
        );
      }
    }

    // Preserve an auditable first admission row for all existing students.
    await db.execute('''INSERT INTO admission_history
      (student_id, admission_no, session, class_id, section_id, admission_date, admission_type, status, created_at)
      SELECT s.id, COALESCE(NULLIF(s.admission_no,''),'LEGACY-' || s.id),
        NULL, s.class_id, s.section_id,
        COALESCE(NULLIF(s.admission_date,''), date('now')), 'New',
        CASE WHEN COALESCE(s.status,1)=1 THEN 'Active' ELSE 'Inactive' END,
        COALESCE(NULLIF(s.created_at,''), datetime('now'))
      FROM students s WHERE NOT EXISTS (
        SELECT 1 FROM admission_history h WHERE h.student_id=s.id
      )''');
    final students = await db.query('students', columns: ['id']);
    for (final student in students) {
      for (final type in const [
        'B-Form/DOB copy',
        'Father CNIC',
        'Photo',
        'Previous Result Card',
        'School Leaving Certificate',
        'Signed Declaration',
      ]) {
        await db.insert('student_documents', {
          'student_id': student['id'],
          'document_type': type,
          'status': 'Pending',
          'updated_at': DateTime.now().toIso8601String(),
        }, conflictAlgorithm: ConflictAlgorithm.ignore);
      }
    }
  }

  static Future<void> _addColumn(
    DatabaseExecutor db,
    String table,
    String column,
    String type,
  ) async {
    final columns = await db.rawQuery('PRAGMA table_info($table)');
    if (columns.any((row) => row['name'] == column)) return;
    await db.execute('ALTER TABLE $table ADD COLUMN $column $type');
  }

  static Future<void> migrateStudentRecords(DatabaseExecutor db) async {
    await _addColumn(db, 'students', 'mother_nic', 'TEXT');
    await db.execute('''CREATE TABLE IF NOT EXISTS student_withdrawals (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      student_id INTEGER NOT NULL,
      withdrawal_date TEXT NOT NULL,
      reason TEXT NOT NULL,
      destination_school TEXT,
      created_at TEXT NOT NULL,
      FOREIGN KEY(student_id) REFERENCES students(id) ON DELETE RESTRICT
    )''');
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_student_withdrawals_student ON student_withdrawals(student_id, withdrawal_date)',
    );
  }

  static Future<void> migrateLifecycle(DatabaseExecutor db) async {
    await migrateStudentRecords(db);
    for (final column in const {
      'admission_no': 'TEXT',
      'student_serial': 'TEXT',
      'student_name': 'TEXT',
      'father_name': 'TEXT',
      'student_cnic': 'TEXT',
      'father_cnic': 'TEXT',
      'date_of_birth': 'TEXT',
      'current_class_name': 'TEXT',
      'admitted_class_id': 'INTEGER',
      'withdrawn_class_id': 'INTEGER',
      'address': 'TEXT',
      'arrears_due': 'REAL NOT NULL DEFAULT 0',
      'reason_other': 'TEXT',
      'status': "TEXT NOT NULL DEFAULT 'Completed'",
      'approved_by': 'TEXT',
      'approved_at': 'TEXT',
      'rejected_by': 'TEXT',
      'rejection_reason': 'TEXT',
      'updated_at': 'TEXT',
    }.entries) {
      await _addColumn(db, 'student_withdrawals', column.key, column.value);
    }

    await db.execute('''CREATE TABLE IF NOT EXISTS student_slcs (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      slc_number TEXT NOT NULL UNIQUE,
      student_id INTEGER NOT NULL,
      withdrawal_id INTEGER,
      duplicate_of_id INTEGER,
      student_serial TEXT,
      admission_no TEXT,
      school_registration_no TEXT,
      student_name TEXT NOT NULL,
      father_name TEXT,
      date_of_birth TEXT,
      date_of_admission TEXT,
      admitted_class_name TEXT,
      present_class_name TEXT,
      form_b TEXT,
      father_cnic TEXT,
      date_of_leaving TEXT NOT NULL,
      issue_date TEXT NOT NULL,
      reason_for_leaving TEXT NOT NULL,
      conduct TEXT NOT NULL,
      principal_name TEXT NOT NULL,
      issued_by TEXT NOT NULL,
      status TEXT NOT NULL DEFAULT 'Issued',
      created_at TEXT NOT NULL,
      FOREIGN KEY(student_id) REFERENCES students(id) ON DELETE RESTRICT,
      FOREIGN KEY(withdrawal_id) REFERENCES student_withdrawals(id) ON DELETE RESTRICT,
      FOREIGN KEY(duplicate_of_id) REFERENCES student_slcs(id) ON DELETE RESTRICT
    )''');
    await db.execute('''CREATE TABLE IF NOT EXISTS student_slc_history (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      slc_id INTEGER NOT NULL,
      action TEXT NOT NULL,
      action_by TEXT NOT NULL,
      action_at TEXT NOT NULL,
      notes TEXT,
      FOREIGN KEY(slc_id) REFERENCES student_slcs(id) ON DELETE RESTRICT
    )''');
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_student_slcs_student ON student_slcs(student_id, issue_date)',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_student_slcs_number ON student_slcs(slc_number)',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_student_slc_history_slc ON student_slc_history(slc_id, action_at)',
    );
  }

  static Future<void> _uniqueIfClean(
    DatabaseExecutor db,
    String probe,
    String create, {
    required String issueType,
  }) async {
    final duplicates = await db.rawQuery(probe);
    if (duplicates.isNotEmpty) {
      final details = await db.rawQuery(
        "SELECT REPLACE(REPLACE(student_form_b,'-',''),' ','') AS normalized, GROUP_CONCAT(id) AS student_ids FROM students "
        "WHERE student_form_b IS NOT NULL AND TRIM(student_form_b)<>'' "
        'GROUP BY normalized HAVING COUNT(*)>1',
      );
      for (final row in details) {
        await db.insert('migration_issues', {
          'migration_version': 23,
          'issue_type': issueType,
          'issue_detail':
              'B-Form ${row['normalized']}: student rows ${row['student_ids']}',
          'created_at': DateTime.now().toIso8601String(),
        });
      }
      return;
    }
    await db.execute(create);
  }
}
