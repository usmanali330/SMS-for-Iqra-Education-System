import 'package:sqflite/sqflite.dart';

import '../database/database_constants.dart';
import '../database/database_helper.dart';

class DatabaseIntegrityIssue {
  final String relationship;
  final int count;
  final String severity;
  final String message;

  const DatabaseIntegrityIssue({
    required this.relationship,
    required this.count,
    required this.severity,
    required this.message,
  });

  Map<String, dynamic> toMap() => {
        'relationship': relationship,
        'count': count,
        'severity': severity,
        'message': message,
      };
}

class DatabaseIntegrityReport {
  final bool foreignKeysEnabled;
  final List<DatabaseIntegrityIssue> issues;

  const DatabaseIntegrityReport({
    required this.foreignKeysEnabled,
    required this.issues,
  });

  bool get hasIssues => issues.any((issue) => issue.count > 0);
}

class DatabaseIntegrityRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  Future<DatabaseIntegrityReport> auditRelationships() async {
    final db = await _dbHelper.database;
    if (db == null) {
      return const DatabaseIntegrityReport(
        foreignKeysEnabled: false,
        issues: [],
      );
    }

    await db.execute('PRAGMA foreign_keys = ON');
    final foreignKeysEnabled = await _foreignKeysEnabled(db);
    final issues = <DatabaseIntegrityIssue>[];

    issues.addAll(await _foreignKeyCheckIssues(db));
    issues.add(await _countIssue(
      db,
      relationship: 'Student → Parent',
      message: 'Students reference missing parent records.',
      sql:
          'SELECT COUNT(*) FROM ${DatabaseConstants.tableStudents} s '
          'LEFT JOIN ${DatabaseConstants.tableParents} p '
          'ON s.${DatabaseConstants.colStudentParentId} = p.${DatabaseConstants.colId} '
          'WHERE s.${DatabaseConstants.colStudentParentId} IS NOT NULL '
          'AND p.${DatabaseConstants.colId} IS NULL',
    ));
    issues.add(await _countIssue(
      db,
      relationship: 'Student → Class',
      message: 'Students reference missing class records.',
      sql:
          'SELECT COUNT(*) FROM ${DatabaseConstants.tableStudents} s '
          'LEFT JOIN ${DatabaseConstants.tableClasses} c '
          'ON s.${DatabaseConstants.colStudentClassId} = c.${DatabaseConstants.colId} '
          'WHERE s.${DatabaseConstants.colStudentClassId} IS NOT NULL '
          'AND c.${DatabaseConstants.colId} IS NULL',
    ));
    issues.add(await _countIssue(
      db,
      relationship: 'Student → Section',
      message: 'Students reference missing section/class records.',
      sql:
          'SELECT COUNT(*) FROM ${DatabaseConstants.tableStudents} s '
          'LEFT JOIN ${DatabaseConstants.tableClasses} c '
          'ON s.${DatabaseConstants.colStudentSectionId} = c.${DatabaseConstants.colId} '
          'WHERE s.${DatabaseConstants.colStudentSectionId} IS NOT NULL '
          'AND c.${DatabaseConstants.colId} IS NULL',
    ));
    issues.add(await _countIssue(
      db,
      relationship: 'Student → Vehicle',
      message: 'Student transport rows reference missing vehicles.',
      sql:
          'SELECT COUNT(*) FROM ${DatabaseConstants.tableStudentTransport} st '
          'LEFT JOIN ${DatabaseConstants.tableStudents} s '
          'ON st.${DatabaseConstants.colStudentTransportStudentId} = s.${DatabaseConstants.colId} '
          'LEFT JOIN ${DatabaseConstants.tableTransportVehicles} v '
          'ON st.${DatabaseConstants.colStudentTransportVehicleId} = v.${DatabaseConstants.colId} '
          'WHERE s.${DatabaseConstants.colId} IS NULL '
          'OR v.${DatabaseConstants.colId} IS NULL',
    ));
    issues.add(await _countIssue(
      db,
      relationship: 'Marks → Student/Exam/Subject',
      message: 'Marks reference missing student, examination, or subject records.',
      sql:
          'SELECT COUNT(*) FROM ${DatabaseConstants.tableMarks} m '
          'LEFT JOIN ${DatabaseConstants.tableStudents} s '
          'ON m.${DatabaseConstants.colMarksStudentId} = s.${DatabaseConstants.colId} '
          'LEFT JOIN ${DatabaseConstants.tableExams} e '
          'ON m.${DatabaseConstants.colMarksExamId} = e.${DatabaseConstants.colId} '
          'LEFT JOIN ${DatabaseConstants.tableSubjects} sub '
          'ON m.${DatabaseConstants.colMarksSubjectId} = sub.${DatabaseConstants.colId} '
          'WHERE s.${DatabaseConstants.colId} IS NULL '
          'OR e.${DatabaseConstants.colId} IS NULL '
          'OR sub.${DatabaseConstants.colId} IS NULL',
    ));
    issues.add(await _countIssue(
      db,
      relationship: 'Results → Student/Exam',
      message: 'Results reference missing student or examination records.',
      sql:
          'SELECT COUNT(*) FROM ${DatabaseConstants.tableResults} r '
          'LEFT JOIN ${DatabaseConstants.tableStudents} s '
          'ON r.${DatabaseConstants.colResultStudentId} = s.${DatabaseConstants.colId} '
          'LEFT JOIN ${DatabaseConstants.tableExams} e '
          'ON r.${DatabaseConstants.colResultExamId} = e.${DatabaseConstants.colId} '
          'WHERE s.${DatabaseConstants.colId} IS NULL '
          'OR e.${DatabaseConstants.colId} IS NULL',
    ));
    issues.add(await _countIssue(
      db,
      relationship: 'Fee Record → Student',
      message: 'Fee records reference missing students.',
      sql:
          'SELECT COUNT(*) FROM ${DatabaseConstants.tableFees} f '
          'LEFT JOIN ${DatabaseConstants.tableStudents} s '
          'ON f.${DatabaseConstants.colFeeStudentId} = s.${DatabaseConstants.colId} '
          'WHERE f.${DatabaseConstants.colFeeStudentId} IS NOT NULL '
          'AND s.${DatabaseConstants.colId} IS NULL',
    ));
    issues.add(await _countIssue(
      db,
      relationship: 'Fee Payment → Fee/Student',
      message: 'Payments reference missing fee or student records.',
      sql:
          'SELECT COUNT(*) FROM ${DatabaseConstants.tablePayments} p '
          'LEFT JOIN ${DatabaseConstants.tableFees} f '
          'ON p.${DatabaseConstants.colPaymentFeeId} = f.${DatabaseConstants.colId} '
          'LEFT JOIN ${DatabaseConstants.tableStudents} s '
          'ON p.${DatabaseConstants.colPaymentStudentId} = s.${DatabaseConstants.colId} '
          'WHERE (p.${DatabaseConstants.colPaymentFeeId} IS NOT NULL AND f.${DatabaseConstants.colId} IS NULL) '
          'OR s.${DatabaseConstants.colId} IS NULL',
    ));
    issues.add(await _countIssue(
      db,
      relationship: 'Duplicate Marks',
      message: 'Duplicate marks exist for the same student, exam, and subject.',
      sql:
          'SELECT COUNT(*) FROM ('
          'SELECT ${DatabaseConstants.colMarksStudentId}, ${DatabaseConstants.colMarksExamId}, ${DatabaseConstants.colMarksSubjectId} '
          'FROM ${DatabaseConstants.tableMarks} '
          'GROUP BY ${DatabaseConstants.colMarksStudentId}, ${DatabaseConstants.colMarksExamId}, ${DatabaseConstants.colMarksSubjectId} '
          'HAVING COUNT(*) > 1)',
      severity: 'warning',
    ));
    issues.add(await _countIssue(
      db,
      relationship: 'Duplicate Results',
      message: 'Duplicate results exist for the same student and exam.',
      sql:
          'SELECT COUNT(*) FROM ('
          'SELECT ${DatabaseConstants.colResultStudentId}, ${DatabaseConstants.colResultExamId} '
          'FROM ${DatabaseConstants.tableResults} '
          'GROUP BY ${DatabaseConstants.colResultStudentId}, ${DatabaseConstants.colResultExamId} '
          'HAVING COUNT(*) > 1)',
      severity: 'warning',
    ));

    return DatabaseIntegrityReport(
      foreignKeysEnabled: foreignKeysEnabled,
      issues: issues,
    );
  }

  Future<bool> _foreignKeysEnabled(Database db) async {
    final rows = await db.rawQuery('PRAGMA foreign_keys');
    return Sqflite.firstIntValue(rows) == 1;
  }

  Future<List<DatabaseIntegrityIssue>> _foreignKeyCheckIssues(
    Database db,
  ) async {
    final rows = await db.rawQuery('PRAGMA foreign_key_check');
    return rows
        .map(
          (row) => DatabaseIntegrityIssue(
            relationship: 'SQLite foreign_key_check',
            count: 1,
            severity: 'error',
            message:
                'Foreign key violation in table ${row['table']} at row ${row['rowid']} referencing ${row['parent']}.',
          ),
        )
        .toList();
  }

  Future<DatabaseIntegrityIssue> _countIssue(
    Database db, {
    required String relationship,
    required String message,
    required String sql,
    String severity = 'error',
  }) async {
    final count = Sqflite.firstIntValue(await db.rawQuery(sql)) ?? 0;
    return DatabaseIntegrityIssue(
      relationship: relationship,
      count: count,
      severity: severity,
      message: message,
    );
  }
}
