import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../models/discipline_incident_model.dart';
import '../models/syllabus_topic_model.dart';
import 'dart:convert';

class StudentDevelopmentPdfService {
  static Future<Uint8List> warningLetter(DisciplineIncident i) async {
    final d = pw.Document();
    d.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (_) => pw.Padding(
          padding: const pw.EdgeInsets.all(38),
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Center(
                child: pw.Text(
                  'STUDENT WARNING LETTER',
                  style: pw.TextStyle(
                    fontSize: 22,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ),
              pw.SizedBox(height: 36),
              pw.Text(
                'Date: ${DateTime.now().toIso8601String().substring(0, 10)}',
              ),
              pw.SizedBox(height: 22),
              pw.Text('To: ${i.studentName}'),
              pw.Text('Class: ${i.className ?? '-'}'),
              pw.SizedBox(height: 18),
              pw.Text('Subject: ${i.type}'),
              pw.SizedBox(height: 12),
              pw.Text(
                'This letter is to formally notify you of the following incident recorded on ${i.date}:',
              ),
              pw.SizedBox(height: 8),
              pw.Text(i.description),
              pw.SizedBox(height: 12),
              pw.Text('Action taken: ${i.action}'),
              pw.SizedBox(height: 30),
              pw.Text(
                'Please discuss this matter with the school administration.',
              ),
              pw.Spacer(),
              pw.Text('Administrator Signature: __________________________'),
            ],
          ),
        ),
      ),
    );
    return d.save();
  }

  static Future<Uint8List> classReport(
    String title,
    List<DisciplineIncident> rows,
  ) async {
    final d = pw.Document();
    d.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4.landscape,
        build: (_) => [
          pw.Text(
            title,
            style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 12),
          pw.TableHelper.fromTextArray(
            headers: [
              'Date',
              'Student',
              'Type',
              'Severity',
              'Action',
              'Status',
              'Reported by',
            ],
            data: rows
                .map(
                  (i) => [
                    i.date,
                    i.studentName,
                    i.type,
                    i.severity,
                    i.action,
                    i.status,
                    i.reportedBy,
                  ],
                )
                .toList(),
          ),
        ],
      ),
    );
    return d.save();
  }

  static Future<Uint8List> syllabusReport(
    String title,
    List<SyllabusTopic> rows,
  ) async {
    final d = pw.Document();
    d.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4.landscape,
        build: (_) => [
          pw.Text(
            title,
            style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 12),
          pw.TableHelper.fromTextArray(
            headers: [
              'Session',
              'Class',
              'Subject',
              'Term',
              'Chapter',
              'Topic',
              'Teacher',
              'Planned',
              'Completed',
              'Status',
            ],
            data: rows
                .map(
                  (s) => [
                    s.session,
                    s.className ?? '',
                    s.subjectName ?? '',
                    s.term,
                    s.chapter,
                    s.topic,
                    s.teacherName ?? '',
                    s.plannedDate,
                    s.completionDate ?? '',
                    s.status,
                  ],
                )
                .toList(),
          ),
        ],
      ),
    );
    return d.save();
  }

  static Future<Uint8List> evaluationReport({
    required String teacherName,
    required Map<String, Object?> row,
  }) async {
    final data = jsonDecode(row['data_json'] as String) as Map<String, dynamic>;
    final scores = Map<String, dynamic>.from(data['scores'] as Map? ?? {});
    final d = pw.Document();
    d.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (_) => pw.Padding(
          padding: const pw.EdgeInsets.all(32),
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                'TEACHER PERFORMANCE EVALUATION',
                style: pw.TextStyle(
                  fontSize: 20,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 18),
              pw.Text('Teacher: $teacherName'),
              pw.Text('Period: ${row['period_type']} ${row['period']}'),
              pw.Text('Weighted score: ${row['score'] ?? 'No data'}'),
              pw.Divider(),
              ...scores.entries.map(
                (e) => pw.Text('${e.key}: ${e.value ?? 'No data'}'),
              ),
              pw.SizedBox(height: 18),
              pw.Text('Remarks: ${row['remarks'] ?? ''}'),
            ],
          ),
        ),
      ),
    );
    return d.save();
  }
}
