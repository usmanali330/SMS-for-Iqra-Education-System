import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

class SchoolLeavingCertificatePdfService {
  static Future<Uint8List> build({
    required Map<String, Object?> record,
    required String schoolName,
    required String schoolAddress,
    required String principalName,
    required Uint8List stampBytes,
    Uint8List? logoBytes,
  }) async {
    final pdf = pw.Document();
    final logo = logoBytes == null ? null : pw.MemoryImage(logoBytes);
    final stamp = pw.MemoryImage(stampBytes);

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(38),
        build: (context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.stretch,
          children: [
            if (logo != null)
              pw.SizedBox(
                height: 58,
                child: pw.Image(logo, fit: pw.BoxFit.contain),
              ),
            pw.Text(
              schoolName.toUpperCase(),
              textAlign: pw.TextAlign.center,
              style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold),
            ),
            if (schoolAddress.isNotEmpty)
              pw.Text(schoolAddress, textAlign: pw.TextAlign.center),
            pw.SizedBox(height: 6),
            pw.Text(
              'Registration No: ${_value(record, 'school_registration_no')}',
              textAlign: pw.TextAlign.center,
            ),
            pw.Divider(),
            pw.SizedBox(height: 14),
            pw.Text(
              'SCHOOL LEAVING CERTIFICATE',
              textAlign: pw.TextAlign.center,
              style: pw.TextStyle(fontSize: 19, fontWeight: pw.FontWeight.bold),
            ),
            pw.SizedBox(height: 6),
            pw.Text(
              'SLC No: ${_value(record, 'slc_number')}',
              textAlign: pw.TextAlign.center,
              style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold),
            ),
            pw.SizedBox(height: 22),
            pw.Text(
              'This is to certify that the particulars below are recorded in the official school register.',
              textAlign: pw.TextAlign.justify,
            ),
            pw.SizedBox(height: 14),
            _field('Student Name', record['student_name']),
            _field("Father's Name", record['father_name']),
            _field('Student ID', record['student_serial']),
            _field('Admission Number', record['admission_no']),
            _field('Date of Birth', record['date_of_birth']),
            _field('B-Form / Birth Certificate No.', record['form_b']),
            _field("Father's CNIC", record['father_cnic']),
            _field('Date of Admission', record['date_of_admission']),
            _field('Class Admitted To', record['admitted_class_name']),
            _field('Present Class', record['present_class_name']),
            _field('Date of Leaving', record['date_of_leaving']),
            _field('Date of Issue', record['issue_date']),
            _field('Reason for Leaving', record['reason_for_leaving']),
            _field('Conduct', record['conduct']),
            pw.Spacer(),
            pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.end,
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Column(
                  children: [
                    pw.Container(
                      width: 190,
                      height: 48,
                      decoration: const pw.BoxDecoration(
                        border: pw.Border(bottom: pw.BorderSide()),
                      ),
                      alignment: pw.Alignment.bottomCenter,
                      child: pw.Text(
                        _value(record, 'principal_name').isEmpty
                            ? principalName
                            : _value(record, 'principal_name'),
                        style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                      ),
                    ),
                    pw.SizedBox(height: 4),
                    pw.Text("Principal's Signature"),
                  ],
                ),
                pw.Column(
                  children: [
                    pw.SizedBox(
                      width: 100,
                      height: 75,
                      child: pw.Image(stamp, fit: pw.BoxFit.contain),
                    ),
                    pw.Text('Official School Stamp'),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
    return pdf.save();
  }

  static pw.Widget _field(String label, Object? value) {
    final text = value?.toString().trim() ?? '';
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 5),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.end,
        children: [
          pw.SizedBox(
            width: 180,
            child: pw.Text(
              '$label:',
              style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
            ),
          ),
          pw.Expanded(
            child: pw.Container(
              padding: const pw.EdgeInsets.only(bottom: 2),
              decoration: const pw.BoxDecoration(
                border: pw.Border(bottom: pw.BorderSide(width: 0.5)),
              ),
              child: pw.Text(text.isEmpty ? ' ' : text),
            ),
          ),
        ],
      ),
    );
  }

  static String _value(Map<String, Object?> record, String key) =>
      record[key]?.toString() ?? '';
}
