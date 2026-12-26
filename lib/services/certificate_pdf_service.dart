import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

enum CertificateType { birth, character, experience }

class CertificatePdfService {
  static const _blue = PdfColor.fromInt(0xFF163AA8);
  static const _ink = PdfColor.fromInt(0xFF202033);

  static Future<Uint8List> generate({
    required CertificateType type,
    required Map<String, String> values,
    required String schoolName,
    required String schoolAddress,
    Uint8List? logoBytes,
  }) async {
    final pdf = pw.Document();
    final logo = logoBytes == null ? null : pw.MemoryImage(logoBytes);

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4.landscape,
        margin: const pw.EdgeInsets.fromLTRB(38, 18, 38, 28),
        build: (context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.stretch,
          children: [
            _header(schoolName, schoolAddress, logo),
            pw.Container(
              height: 1,
              color: PdfColors.orange,
              margin: const pw.EdgeInsets.only(top: 7),
            ),
            pw.SizedBox(height: 7),
            pw.Container(
              color: _blue,
              padding: const pw.EdgeInsets.symmetric(vertical: 3),
              child: pw.Text(
                switch (type) {
                  CertificateType.birth => 'B I R T H   C E R T I F I C A T E',
                  CertificateType.character =>
                    'C H A R A C T E R   C E R T I F I C A T E',
                  CertificateType.experience =>
                    'E X P E R I E N C E   C E R T I F I C A T E',
                },
                textAlign: pw.TextAlign.center,
                style: pw.TextStyle(
                  color: PdfColors.white,
                  fontSize: 20,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
            ),
            pw.SizedBox(height: 7),
            switch (type) {
              CertificateType.birth => _birthCertificate(values),
              CertificateType.character => _characterCertificate(values),
              CertificateType.experience => _experienceCertificate(values),
            },
          ],
        ),
      ),
    );

    return pdf.save();
  }

  static pw.Widget _header(
    String schoolName,
    String schoolAddress,
    pw.ImageProvider? logo,
  ) {
    return pw.Column(
      children: [
        if (logo != null)
          pw.Container(
            height: 54,
            margin: const pw.EdgeInsets.only(bottom: 3),
            child: pw.Image(logo, fit: pw.BoxFit.contain),
          ),
        pw.Text(
          schoolName.isEmpty ? 'SCHOOL NAME' : schoolName.toUpperCase(),
          textAlign: pw.TextAlign.center,
          style: pw.TextStyle(
            color: _blue,
            fontSize: 22,
            fontWeight: pw.FontWeight.bold,
            letterSpacing: 2,
          ),
        ),
        pw.Text(
          'SCHOOL & COLLEGE',
          textAlign: pw.TextAlign.center,
          style: pw.TextStyle(
            color: _blue,
            fontSize: 14,
            fontWeight: pw.FontWeight.bold,
            letterSpacing: 2,
          ),
        ),
        if (schoolAddress.isNotEmpty)
          pw.Text(
            schoolAddress,
            textAlign: pw.TextAlign.center,
            style: pw.TextStyle(
              color: _ink,
              fontSize: 10,
              fontStyle: pw.FontStyle.italic,
            ),
          ),
      ],
    );
  }

  static pw.Widget _birthCertificate(Map<String, String> values) {
    return pw.Column(
      children: [
        pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Expanded(
              child: pw.Text(
                'To whom it may concern',
                textAlign: pw.TextAlign.center,
                style: pw.TextStyle(
                  color: _ink,
                  fontSize: 17,
                  fontWeight: pw.FontWeight.bold,
                  decoration: pw.TextDecoration.underline,
                ),
              ),
            ),
            pw.Text(
              'Date: ${_value(values, 'dateOfIssue')}',
              style: const pw.TextStyle(color: _ink, fontSize: 11),
            ),
          ],
        ),
        pw.SizedBox(height: 18),
        pw.RichText(
          textAlign: pw.TextAlign.left,
          text: pw.TextSpan(
            style: const pw.TextStyle(color: _ink, fontSize: 13),
            children: [
              const pw.TextSpan(text: 'It is certified that '),
              pw.TextSpan(
                text:
                    '${_studentTitle(values)} ${_value(values, 'studentName')}',
                style: pw.TextStyle(
                  fontWeight: pw.FontWeight.bold,
                  decoration: pw.TextDecoration.underline,
                ),
              ),
              pw.TextSpan(
                text:
                    ' ${_parentRelation(values)} ${_value(values, 'fatherName')}',
                style: pw.TextStyle(
                  fontWeight: pw.FontWeight.bold,
                  decoration: pw.TextDecoration.underline,
                ),
              ),
              pw.TextSpan(
                text:
                    ' is a regular student of our institution and that ${_pronoun(values)} Date of Birth according to our School record is in figures ',
              ),
              pw.TextSpan(
                text: _value(values, 'dobFigures'),
                style: pw.TextStyle(
                  fontWeight: pw.FontWeight.bold,
                  decoration: pw.TextDecoration.underline,
                ),
              ),
              const pw.TextSpan(text: ' in words '),
              pw.TextSpan(
                text: _value(values, 'dobWords'),
                style: pw.TextStyle(
                  fontWeight: pw.FontWeight.bold,
                  decoration: pw.TextDecoration.underline,
                ),
              ),
              const pw.TextSpan(text: '.'),
            ],
          ),
        ),
        pw.SizedBox(height: 14),
        pw.Text(
          'It is further certified that ${_pronoun(values)} bears good moral character.',
          textAlign: pw.TextAlign.left,
          style: const pw.TextStyle(color: _ink, fontSize: 13),
        ),
        pw.SizedBox(height: 54),
        pw.Align(
          alignment: pw.Alignment.centerRight,
          child: _signature('Principal'),
        ),
      ],
    );
  }

  static pw.Widget _characterCertificate(Map<String, String> values) {
    return pw.Column(
      children: [
        pw.SizedBox(height: 20),
        pw.Text(
          'This is to certify that ${_studentTitle(values)} ${_value(values, 'studentName')} ${_parentRelation(values)} ${_value(values, 'fatherName')}, was a student of this school and bears good moral character. We wish ${_pronoun(values)} every success and a bright future.',
          textAlign: pw.TextAlign.center,
          style: const pw.TextStyle(color: _ink, fontSize: 14),
        ),
        pw.SizedBox(height: 42),
        pw.Align(
          alignment: pw.Alignment.centerRight,
          child: _signature('Principal'),
        ),
      ],
    );
  }

  static String _value(Map<String, String> values, String key) =>
      values[key]?.trim() ?? '';

  static String _studentTitle(Map<String, String> values) =>
      switch (_value(values, 'gender').toLowerCase()) {
        'female' => 'Ms.',
        'male' => 'Mr.',
        _ => 'Mr./Ms.',
      };

  static String _parentRelation(Map<String, String> values) =>
      _value(values, 'gender').toLowerCase() == 'female' ? 'D/o' : 'S/o';

  static String _pronoun(Map<String, String> values) =>
      _value(values, 'gender').toLowerCase() == 'female' ? 'her' : 'his / her';

  static pw.Widget _experienceCertificate(Map<String, String> values) {
    final leftFields = [
      ('Certificate No:', values['certificateNo']),
      ('Name:', values['name']),
      ('CNIC No:', values['cnic']),
      ('Date of Joining:', values['joiningDate']),
      ('Total Experience:', values['totalExperience']),
    ];
    final rightFields = [
      ('Date of Issue:', values['dateOfIssue']),
      ('S/o, D/o, W/o:', values['parentName']),
      ('Designation / Subject:', values['designation']),
      ('Last Working Date:', values['lastWorkingDate']),
      ('Reason of Leaving:', values['reasonLeaving']),
    ];

    return pw.Column(
      children: [
        pw.Text(
          '(Issued from School Service Record)',
          style: pw.TextStyle(
            color: PdfColors.grey700,
            fontSize: 9,
            fontStyle: pw.FontStyle.italic,
          ),
        ),
        pw.SizedBox(height: 7),
        pw.Text(
          'T O   W H O M   I T   M A Y   C O N C E R N',
          style: pw.TextStyle(
            color: _blue,
            fontSize: 14,
            fontWeight: pw.FontWeight.bold,
          ),
        ),
        pw.SizedBox(height: 5),
        pw.Text(
          'This is to certify that the following person has served at ${_schoolNameForText(values)}, with the particulars given below:',
          textAlign: pw.TextAlign.center,
          style: const pw.TextStyle(color: _ink, fontSize: 11),
        ),
        pw.SizedBox(height: 12),
        pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Expanded(child: _fieldColumn(leftFields)),
            pw.SizedBox(width: 28),
            pw.Expanded(child: _fieldColumn(rightFields)),
          ],
        ),
        pw.SizedBox(height: 12),
        pw.Text(
          'During this period, his / her conduct and performance were found satisfactory. We wish him / her every success in all future endeavors.',
          textAlign: pw.TextAlign.center,
          style: const pw.TextStyle(color: _ink, fontSize: 11),
        ),
        pw.SizedBox(height: 24),
        _signatures('Administrator'),
      ],
    );
  }

  static String _schoolNameForText(Map<String, String> values) =>
      values['schoolName']?.isNotEmpty == true
      ? values['schoolName']!
      : 'the school';

  static pw.Widget _fieldColumn(List<(String, String?)> fields) {
    return pw.Column(
      children: fields
          .map(
            (field) => pw.Padding(
              padding: const pw.EdgeInsets.only(bottom: 8),
              child: _field(field.$1, field.$2),
            ),
          )
          .toList(),
    );
  }

  static pw.Widget _field(String label, String? value) {
    return pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.end,
      children: [
        pw.SizedBox(
          width: 122,
          child: pw.Text(
            label,
            style: pw.TextStyle(
              color: _blue,
              fontSize: 10,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
        ),
        pw.Expanded(
          child: pw.Container(
            padding: const pw.EdgeInsets.only(bottom: 2),
            decoration: const pw.BoxDecoration(
              border: pw.Border(bottom: pw.BorderSide(color: _ink, width: 0.6)),
            ),
            child: pw.Text(
              value?.isNotEmpty == true ? value! : ' ',
              style: const pw.TextStyle(fontSize: 10),
            ),
          ),
        ),
      ],
    );
  }

  static pw.Widget _signatures(String leftLabel) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      crossAxisAlignment: pw.CrossAxisAlignment.end,
      children: [
        _signature(leftLabel),
        pw.Text(
          '(Official Stamp)',
          style: pw.TextStyle(
            color: PdfColors.grey700,
            fontSize: 9,
            fontStyle: pw.FontStyle.italic,
          ),
        ),
        _signature('Principal'),
      ],
    );
  }

  static pw.Widget _signature(String label) {
    return pw.Container(
      width: 230,
      padding: const pw.EdgeInsets.only(top: 4),
      decoration: const pw.BoxDecoration(
        border: pw.Border(top: pw.BorderSide(color: _ink, width: 0.6)),
      ),
      child: pw.Text(
        label,
        textAlign: pw.TextAlign.center,
        style: pw.TextStyle(
          color: _blue,
          fontSize: 10,
          fontWeight: pw.FontWeight.bold,
        ),
      ),
    );
  }
}
