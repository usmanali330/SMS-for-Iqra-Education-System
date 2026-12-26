import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import '../database/database_helper.dart';

class StudentDocumentService {
  static const maxBytes = 10 * 1024 * 1024;
  final DatabaseHelper _helper = DatabaseHelper();

  Future<String> upload({
    required int studentId,
    required String documentType,
    required PlatformFile file,
  }) async {
    final ext = p.extension(file.name).toLowerCase();
    if (!const ['.jpg', '.jpeg', '.png', '.pdf'].contains(ext)) {
      throw const FormatException('Choose a JPG, PNG or PDF file');
    }
    if (file.size > maxBytes)
      throw const FormatException('File must be 10 MB or smaller');
    final sourcePath = file.path;
    if (sourcePath == null)
      throw const FormatException('The selected file is not available');
    final db = await _helper.database;
    if (db == null) throw StateError('Database is unavailable');
    final root = await _helper.getStudentDocumentsDirectory();
    final safeName =
        '${DateTime.now().millisecondsSinceEpoch}_${p.basename(file.name).replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '_')}';
    final relativePath = p
        .join('student_$studentId', safeName)
        .replaceAll('\\', '/');
    final destination = File(p.join(root.path, relativePath));
    await destination.parent.create(recursive: true);
    await File(sourcePath).copy(destination.path);
    try {
      await db.insert('student_documents', {
        'student_id': studentId,
        'document_type': documentType,
        'status': 'Uploaded',
        'relative_path': relativePath,
        'original_name': file.name,
        'mime_type': ext == '.pdf'
            ? 'application/pdf'
            : ext == '.png'
            ? 'image/png'
            : 'image/jpeg',
        'size_bytes': file.size,
        'updated_at': DateTime.now().toIso8601String(),
      }, conflictAlgorithm: ConflictAlgorithm.replace);
      if (documentType == 'Photo') {
        await db.update(
          'students',
          {'photo_path': relativePath},
          where: 'id=?',
          whereArgs: [studentId],
        );
      }
      return relativePath;
    } catch (_) {
      if (await destination.exists()) await destination.delete();
      rethrow;
    }
  }

  Future<int> setStatus({
    required int studentId,
    required String documentType,
    required String status,
  }) async {
    if (!const ['Pending', 'Not Required'].contains(status))
      throw ArgumentError.value(status);
    final db = await _helper.database;
    if (db == null) return 0;
    final data = {
      'status': status,
      'updated_at': DateTime.now().toIso8601String(),
    };
    final changed = await db.update(
      'student_documents',
      data,
      where: 'student_id=? AND document_type=?',
      whereArgs: [studentId, documentType],
    );
    if (changed > 0) return changed;
    return db.insert('student_documents', {
      'student_id': studentId,
      'document_type': documentType,
      ...data,
    });
  }

  Future<List<Map<String, Object?>>> pendingReport() async {
    final db = await _helper.database;
    if (db == null) return [];
    return pendingReportFrom(db);
  }

  static Future<List<Map<String, Object?>>> pendingReportFrom(
    DatabaseExecutor db,
  ) {
    return db.rawQuery('''
      SELECT * FROM (
        SELECT s.id,s.student_id AS public_student_id,s.admission_no,
          TRIM(COALESCE(s.first_name,'') || ' ' || COALESCE(s.last_name,'')) AS student_name,
          c.class_name,
          CASE
            WHEN TRIM(COALESCE(s.student_form_b,''))<>'' OR d.form_b='Uploaded' THEN 'Complete'
            WHEN d.form_b='Not Required' THEN 'Not Required'
            ELSE 'Pending'
          END AS form_b_status,
          CASE
            WHEN COALESCE(NULLIF(TRIM(s.father_nic),''),NULLIF(TRIM(p.father_cnic),''),'')<>'' OR d.father_cnic='Uploaded' THEN 'Complete'
            WHEN d.father_cnic='Not Required' THEN 'Not Required'
            ELSE 'Pending'
          END AS cnic_status,
          CASE
            WHEN TRIM(COALESCE(s.school_leaving_certificate,''))<>'' OR d.slc='Uploaded' THEN 'Complete'
            WHEN d.slc='Not Required' THEN 'Not Required'
            ELSE 'Pending'
          END AS slc_status
        FROM students s
        LEFT JOIN classes c ON c.id=s.class_id
        LEFT JOIN parents p ON p.id=s.parent_id
        LEFT JOIN (
          SELECT student_id,
            MAX(CASE WHEN document_type='B-Form/DOB copy' THEN status END) AS form_b,
            MAX(CASE WHEN document_type='Father CNIC' THEN status END) AS father_cnic,
            MAX(CASE WHEN document_type='School Leaving Certificate' THEN status END) AS slc
          FROM student_documents
          WHERE document_type IN ('B-Form/DOB copy','Father CNIC','School Leaving Certificate')
          GROUP BY student_id
        ) d ON d.student_id=s.id
        WHERE COALESCE(s.status,1)=1
      ) report
      WHERE form_b_status='Pending' OR cnic_status='Pending' OR slc_status='Pending'
      ORDER BY class_name,student_name,public_student_id
      ''');
  }

  static const documentReportHeaders = [
    'Student ID',
    'Admission Number',
    'Student Name',
    'Class',
    'Form-B',
    'Father CNIC',
    'SLC',
  ];

  static Uint8List documentReportCsvBytes(
    List<Map<String, Object?>> rows,
  ) {
    String cell(Object? value) {
      var text = value?.toString() ?? '';
      if (RegExp(r'^[=+\-@]').hasMatch(text)) text = "'$text";
      return '"${text.replaceAll('"', '""')}"';
    }

    final lines = <String>[
      documentReportHeaders.map(cell).join(','),
      for (final row in rows)
        [
          row['public_student_id'],
          row['admission_no'],
          row['student_name'],
          row['class_name'],
          row['form_b_status'],
          row['cnic_status'],
          row['slc_status'],
        ].map(cell).join(','),
    ];
    return Uint8List.fromList(utf8.encode('\uFEFF${lines.join('\r\n')}'));
  }

  Future<File?> resolve(String relativePath) async {
    final root = await _helper.getStudentDocumentsDirectory();
    final normalized = p.normalize(relativePath);
    if (p.isAbsolute(normalized) ||
        normalized.split(p.separator).contains('..'))
      return null;
    final file = File(p.join(root.path, normalized));
    return await file.exists() ? file : null;
  }
}
