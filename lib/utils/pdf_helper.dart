import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class PdfHelper {
  static Future<Uint8List> generateFeeReceipt({
    required String studentName,
    required String className,
    required String fatherName,
    required String month,
    required double monthFee,
    required double previousDues,
    required double totalDues,
    required double received,
    required double remainingDues,
    required String date,
    String? schoolName,
    String? schoolAddress,
    String? schoolPhone,
    Uint8List? logoBytes,
  }) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Padding(
            padding: const pw.EdgeInsets.all(20),
            child: pw.Column(
              children: [
                _buildReceiptContent(
                  studentName: studentName,
                  className: className,
                  fatherName: fatherName,
                  month: month,
                  monthFee: monthFee,
                  previousDues: previousDues,
                  totalDues: totalDues,
                  received: received,
                  remainingDues: remainingDues,
                  date: date,
                  schoolName: schoolName,
                  schoolAddress: schoolAddress,
                  schoolPhone: schoolPhone,
                  logoBytes: logoBytes,
                ),
                pw.SizedBox(height: 40),
                pw.Divider(borderStyle: pw.BorderStyle.dashed),
                pw.SizedBox(height: 40),
                _buildReceiptContent(
                  studentName: studentName,
                  className: className,
                  fatherName: fatherName,
                  month: month,
                  monthFee: monthFee,
                  previousDues: previousDues,
                  totalDues: totalDues,
                  received: received,
                  remainingDues: remainingDues,
                  date: date,
                  schoolName: schoolName,
                  schoolAddress: schoolAddress,
                  schoolPhone: schoolPhone,
                  logoBytes: logoBytes,
                ),
              ],
            ),
          );
        },
      ),
    );

    return pdf.save();
  }

  static pw.Widget _buildReceiptContent({
    required String studentName,
    required String className,
    required String fatherName,
    required String month,
    required double monthFee,
    required double previousDues,
    required double totalDues,
    required double received,
    required double remainingDues,
    required String date,
    String? schoolName,
    String? schoolAddress,
    String? schoolPhone,
    Uint8List? logoBytes,
  }) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.center,
      children: [
        if (logoBytes != null)
          pw.Container(
            height: 50,
            margin: const pw.EdgeInsets.only(bottom: 10),
            child: pw.Image(pw.MemoryImage(logoBytes)),
          ),
        pw.Text(
          schoolName ?? "FEE RECEIPT",
          textAlign: pw.TextAlign.center,
          style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold),
        ),
        if (schoolName != null)
          pw.Text(
            "Fee Receipt",
            textAlign: pw.TextAlign.center,
            style: const pw.TextStyle(fontSize: 12),
          ),
        if (schoolAddress != null && schoolAddress.isNotEmpty)
          pw.Text(
            schoolAddress,
            textAlign: pw.TextAlign.center,
            style: const pw.TextStyle(fontSize: 10),
          ),
        if (schoolPhone != null && schoolPhone.isNotEmpty)
          pw.Text(
            "Contact: $schoolPhone",
            textAlign: pw.TextAlign.center,
            style: const pw.TextStyle(fontSize: 10),
          ),
        pw.SizedBox(height: 20),
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.end,
          children: [
            pw.Text(
              "DATE: ",
              style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
            ),
            pw.Text(date),
          ],
        ),
        pw.SizedBox(height: 10),
        pw.Row(
          children: [
            _buildInfoRow("STUDENT NAME", studentName),
            pw.SizedBox(width: 20),
            _buildInfoRow("CLASS", className),
          ],
        ),
        pw.SizedBox(height: 10),
        _buildInfoRow("FATHER NAME", fatherName),
        pw.SizedBox(height: 10),
        pw.Row(
          children: [
            _buildInfoRow("MONTH'S FEE", monthFee.toString()),
            pw.SizedBox(width: 20),
            _buildInfoRow("PREVIOUS DUES", previousDues.toString()),
          ],
        ),
        pw.SizedBox(height: 10),
        pw.Row(
          children: [
            _buildInfoRow("TOTAL DUES", totalDues.toString()),
            pw.SizedBox(width: 20),
            _buildInfoRow("RECEIVED", received.toString()),
          ],
        ),
        pw.SizedBox(height: 10),
        _buildInfoRow("REMAINING DUES", remainingDues.toString()),
        pw.SizedBox(height: 30),
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            _buildInfoRow("RECEIVED BY", ""),
            _buildInfoRow("SIGNATURE", ""),
          ],
        ),
      ],
    );
  }

  static pw.Widget _buildInfoRow(String label, String value) {
    return pw.Expanded(
      child: pw.Row(
        children: [
          pw.Text(
            "$label: ",
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10),
          ),
          pw.Expanded(
            child: pw.Container(
              decoration: const pw.BoxDecoration(
                border: pw.Border(bottom: pw.BorderSide(width: 0.5)),
              ),
              child: pw.Text(value, style: const pw.TextStyle(fontSize: 10)),
            ),
          ),
        ],
      ),
    );
  }

  static Future<void> printReceipt(Uint8List pdfData) async {
    await Printing.layoutPdf(onLayout: (PdfPageFormat format) async => pdfData);
  }

  static Future<Uint8List> generateExamReport({
    required String studentName,
    required String className,
    required String examName,
    required List<Map<String, dynamic>> subjects, // { 'name': 'Math', 'total': 100, 'obtained': 85 }
    String? schoolName,
    String? schoolAddress,
    String? schoolPhone,
    Uint8List? logoBytes,
  }) async {
    final pdf = pw.Document();

    double totalMax = 0;
    double totalObtained = 0;
    for (var s in subjects) {
      totalMax += (s['total'] as num).toDouble();
      totalObtained += (s['obtained'] as num).toDouble();
    }
    final percentage = (totalObtained / totalMax) * 100;

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Padding(
            padding: const pw.EdgeInsets.all(30),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Center(
                  child: pw.Column(
                    children: [
                      if (logoBytes != null)
                        pw.Container(
                          height: 60,
                          margin: const pw.EdgeInsets.only(bottom: 10),
                          child: pw.Image(pw.MemoryImage(logoBytes)),
                        ),
                      pw.Text(
                        schoolName ?? "STUDENT REPORT CARD",
                        textAlign: pw.TextAlign.center,
                        style: pw.TextStyle(
                          fontSize: 22,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                      if (schoolName != null)
                        pw.Text(
                          "STUDENT REPORT CARD",
                          textAlign: pw.TextAlign.center,
                          style: const pw.TextStyle(fontSize: 14),
                        ),
                      if (schoolAddress != null && schoolAddress.isNotEmpty)
                        pw.Text(
                          schoolAddress,
                          textAlign: pw.TextAlign.center,
                          style: const pw.TextStyle(fontSize: 10),
                        ),
                      if (schoolPhone != null && schoolPhone.isNotEmpty)
                        pw.Text(
                          "Contact: $schoolPhone",
                          textAlign: pw.TextAlign.center,
                          style: const pw.TextStyle(fontSize: 10),
                        ),
                    ],
                  ),
                ),
                pw.SizedBox(height: 30),
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text("Student: $studentName", style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                        pw.Text("Class: $className"),
                      ],
                    ),
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.end,
                      children: [
                        pw.Text("Examination: $examName", style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                        pw.Text("Date: ${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}"),
                      ],
                    ),
                  ],
                ),
                pw.SizedBox(height: 20),
                pw.TableHelper.fromTextArray(
                  context: context,
                  headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                  headers: ['Subject', 'Total Marks', 'Obtained Marks', 'Grade'],
                  data: subjects.map((s) {
                    final ob = (s['obtained'] as num).toDouble();
                    final tot = (s['total'] as num).toDouble();
                    String grade = 'F';
                    final p = (ob / tot) * 100;
                    if (p >= 90) {
                      grade = 'A+';
                    } else if (p >= 80) {
                      grade = 'A';
                    } else if (p >= 70) {
                      grade = 'B';
                    } else if (p >= 60) {
                      grade = 'C';
                    } else if (p >= 50) {
                      grade = 'D';
                    }
                    
                    return [s['name'], s['total'].toString(), s['obtained'].toString(), grade];
                  }).toList(),
                ),
                pw.SizedBox(height: 20),
                pw.Divider(),
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.end,
                  children: [
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.end,
                      children: [
                        pw.Text("Grand Total: $totalObtained / $totalMax", style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                        pw.Text("Percentage: ${percentage.toStringAsFixed(2)}%", style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                        pw.Text("Result: ${percentage >= 40 ? 'PASS' : 'FAIL'}", 
                          style: pw.TextStyle(
                            fontWeight: pw.FontWeight.bold,
                            color: percentage >= 40 ? PdfColors.green : PdfColors.red,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                pw.Spacer(),
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Column(
                      children: [
                        pw.SizedBox(width: 120, child: pw.Divider()),
                        pw.Text("Class Teacher", style: const pw.TextStyle(fontSize: 10)),
                      ],
                    ),
                    pw.Column(
                      children: [
                        pw.SizedBox(width: 120, child: pw.Divider()),
                        pw.Text("Principal", style: const pw.TextStyle(fontSize: 10)),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );

    return pdf.save();
  }

  static Future<Uint8List> generateWarningLetter({
    required String recipientName,
    required String subject,
    required String content,
    required String date,
    String? schoolName,
    String? schoolAddress,
    String? schoolPhone,
    Uint8List? logoBytes,
  }) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Padding(
            padding: const pw.EdgeInsets.all(40),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Center(
                  child: pw.Column(
                    children: [
                      if (logoBytes != null)
                        pw.Container(
                          height: 60,
                          margin: const pw.EdgeInsets.only(bottom: 10),
                          child: pw.Image(pw.MemoryImage(logoBytes)),
                        ),
                      pw.Text(
                        schoolName ?? "OFFICIAL WARNING LETTER",
                        textAlign: pw.TextAlign.center,
                        style: pw.TextStyle(
                          fontSize: 20,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                      if (schoolAddress != null && schoolAddress.isNotEmpty)
                        pw.Text(
                          schoolAddress,
                          textAlign: pw.TextAlign.center,
                          style: const pw.TextStyle(fontSize: 10),
                        ),
                      if (schoolPhone != null && schoolPhone.isNotEmpty)
                        pw.Text(
                          "Contact: $schoolPhone",
                          textAlign: pw.TextAlign.center,
                          style: const pw.TextStyle(fontSize: 10),
                        ),
                      pw.SizedBox(height: 10),
                      pw.Text(
                        "WARNING LETTER",
                        style: pw.TextStyle(
                          fontSize: 24,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                pw.SizedBox(height: 40),
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text("Date: $date"),
                    pw.Text(
                      "Ref No: WL-${DateTime.now().millisecondsSinceEpoch}",
                    ),
                  ],
                ),
                pw.SizedBox(height: 30),
                pw.Text(
                  "To,",
                  style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                ),
                pw.Text(recipientName),
                pw.SizedBox(height: 30),
                pw.Text(
                  "Subject: $subject",
                  style: pw.TextStyle(
                    fontWeight: pw.FontWeight.bold,
                    decoration: pw.TextDecoration.underline,
                  ),
                ),
                pw.SizedBox(height: 30),
                pw.Text(content, style: const pw.TextStyle(fontSize: 12)),
                pw.Spacer(),
                pw.Divider(),
                pw.SizedBox(height: 10),
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text("____________________"),
                        pw.Text(
                          "Administrator Signature",
                          style: const pw.TextStyle(fontSize: 10),
                        ),
                      ],
                    ),
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text("____________________"),
                        pw.Text(
                          "Recipient Acknowledgment",
                          style: const pw.TextStyle(fontSize: 10),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );

    return pdf.save();
  }
}
