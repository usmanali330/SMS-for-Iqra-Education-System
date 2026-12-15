import 'dart:convert';
import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

class AdmissionInquiryReportService {
  static String csv(List<Map<String, Object?>> rows) {
    String quote(Object? v) =>
        '"${(v?.toString() ?? '').replaceAll('"', '""')}"';
    const columns = [
      'student_name',
      'father_name',
      'phone',
      'whatsapp',
      'class_wanted',
      'previous_school',
      'source',
      'inquiry_date',
      'status',
      'next_follow_up_date',
      'notes',
    ];
    return [
      columns.join(','),
      ...rows.map((r) => columns.map((c) => quote(r[c])).join(',')),
    ].join('\r\n');
  }

  static Uint8List csvBytes(List<Map<String, Object?>> rows) =>
      Uint8List.fromList(utf8.encode(csv(rows)));

  static Future<Uint8List> pdf(List<Map<String, Object?>> rows) async {
    final doc = pw.Document();
    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4.landscape,
        build: (_) => [
          pw.Text(
            'Admission Inquiry Report',
            style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 12),
          pw.TableHelper.fromTextArray(
            headers: const [
              'Student',
              'Father',
              'Phone',
              'Class',
              'Source',
              'Date',
              'Status',
              'Next follow-up',
            ],
            data: rows
                .map(
                  (r) => [
                    r['student_name'] ?? '',
                    r['father_name'] ?? '',
                    r['phone'] ?? '',
                    r['class_wanted'] ?? '',
                    r['source'] ?? '',
                    r['inquiry_date'] ?? '',
                    r['status'] ?? '',
                    r['next_follow_up_date'] ?? '',
                  ],
                )
                .toList(),
            headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
            cellStyle: const pw.TextStyle(fontSize: 8),
          ),
        ],
      ),
    );
    return doc.save();
  }
}
