import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../repositories/admission_repository.dart';

class AdmissionFormPdfService {
  static Future<Uint8List> generate({
    required Map<String, String> values,
    Map<String, List<String>>? sections,
    Uint8List? logoBytes,
    Uint8List? studentPhotoBytes,
    String schoolName = '',
    String schoolAddress = '',
  }) async {
    final pdf = pw.Document();
    final logo = logoBytes == null ? null : pw.MemoryImage(logoBytes);
    final studentPhoto = studentPhotoBytes == null
        ? null
        : pw.MemoryImage(studentPhotoBytes);
    final groupedSections =
        sections ?? {'Admission Details': values.keys.toList()};
    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.fromLTRB(30, 24, 30, 26),
        build: (_) => [
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.center,
            children: [
              if (logo != null)
                pw.SizedBox(
                  width: 48,
                  height: 48,
                  child: pw.Image(logo, fit: pw.BoxFit.contain),
                )
              else
                pw.SizedBox(width: 48),
              pw.Expanded(
                child: pw.Column(
                  children: [
                    pw.Text(
                      schoolName.isEmpty ? 'School' : schoolName,
                      textAlign: pw.TextAlign.center,
                      style: pw.TextStyle(
                        fontSize: 18,
                        fontWeight: pw.FontWeight.bold,
                        color: PdfColors.blueGrey900,
                      ),
                    ),
                    if (schoolAddress.isNotEmpty)
                      pw.Text(
                        schoolAddress,
                        textAlign: pw.TextAlign.center,
                        style: const pw.TextStyle(fontSize: 9),
                      ),
                  ],
                ),
              ),
              if (studentPhoto != null)
                pw.Container(
                  width: 52,
                  height: 62,
                  padding: const pw.EdgeInsets.all(2),
                  decoration: pw.BoxDecoration(
                    border: pw.Border.all(color: PdfColors.blueGrey300),
                  ),
                  child: pw.Image(studentPhoto, fit: pw.BoxFit.cover),
                )
              else
                pw.SizedBox(width: 52),
            ],
          ),
          pw.SizedBox(height: 8),
          pw.Center(
            child: pw.Container(
              padding: const pw.EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 5,
              ),
              decoration: pw.BoxDecoration(
                color: PdfColors.blueGrey800,
                borderRadius: pw.BorderRadius.circular(3),
              ),
              child: pw.Text(
                'STUDENT ADMISSION FORM',
                style: pw.TextStyle(
                  fontSize: 12,
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColors.white,
                ),
              ),
            ),
          ),
          pw.SizedBox(height: 6),
          for (final section in groupedSections.entries)
            if (section.value.any(
              (key) => (values[key] ?? '').trim().isNotEmpty,
            )) ...[
              pw.Container(
                width: double.infinity,
                padding: const pw.EdgeInsets.symmetric(
                  horizontal: 7,
                  vertical: 4,
                ),
                decoration: const pw.BoxDecoration(
                  color: PdfColors.blueGrey100,
                  border: pw.Border(
                    left: pw.BorderSide(color: PdfColors.teal700, width: 3),
                  ),
                ),
                child: pw.Text(
                  section.key,
                  style: pw.TextStyle(
                    fontSize: 9,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColors.blueGrey900,
                  ),
                ),
              ),
              pw.SizedBox(height: 4),
              pw.Wrap(
                spacing: 12,
                runSpacing: 4,
                children: section.value
                    .where((key) => (values[key] ?? '').trim().isNotEmpty)
                    .map(
                      (key) => pw.SizedBox(
                        width: 250,
                        child: pw.RichText(
                          text: pw.TextSpan(
                            children: [
                              pw.TextSpan(
                                text: '$key: ',
                                style: pw.TextStyle(
                                  fontSize: 8,
                                  fontWeight: pw.FontWeight.bold,
                                ),
                              ),
                              pw.TextSpan(
                                text: values[key]!,
                                style: const pw.TextStyle(fontSize: 8),
                              ),
                            ],
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
              pw.SizedBox(height: 7),
            ],
          pw.Divider(color: PdfColors.blueGrey300),
          pw.SizedBox(height: 3),
          pw.Text(
            'Declaration',
            style: pw.TextStyle(
              fontSize: 11,
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.blueGrey900,
            ),
          ),
          pw.Text(
            AdmissionRepository.declarationText,
            style: const pw.TextStyle(fontSize: 7.5),
          ),
          pw.SizedBox(height: 22),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text(
                'Parent / Guardian Signature: __________________',
                style: const pw.TextStyle(fontSize: 9),
              ),
              pw.Text(
                'Administrator: __________________',
                style: const pw.TextStyle(fontSize: 9),
              ),
            ],
          ),
        ],
      ),
    );
    return pdf.save();
  }

  static Future<void> print({
    required Map<String, String> values,
    Map<String, List<String>>? sections,
    Uint8List? logoBytes,
    Uint8List? studentPhotoBytes,
    String schoolName = '',
    String schoolAddress = '',
  }) async {
    final bytes = await generate(
      values: values,
      sections: sections,
      logoBytes: logoBytes,
      studentPhotoBytes: studentPhotoBytes,
      schoolName: schoolName,
      schoolAddress: schoolAddress,
    );
    await Printing.layoutPdf(
      onLayout: (_) async => bytes,
      name: 'Admission_Form.pdf',
    );
  }
}
