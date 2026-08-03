import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../services/pdf_output_service.dart';

class PdfHelper {
  static Future<Uint8List> generateFeeReceipt({
    required String receiptNumber,
    required String studentName,
    required String className,
    required String fatherName,
    String? parentContact,
    String? studentId,
    String? admissionNo,
    String? rollNo,
    String? section,
    required String month,
    String? feeType,
    required double monthFee,
    required double previousDues,
    required double totalDues,
    required double received,
    required double remainingDues,
    double discount = 0,
    double fine = 0,
    String? dueDate,
    String? paymentDate,
    String? paymentStatus,
    String? paymentMethod,
    required String date,
    String? receivedBy,
    String? schoolName,
    String? schoolAddress,
    String? schoolPhone,
    Uint8List? logoBytes,
  }) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(28),
        build: (pw.Context context) {
          return _buildReceiptContent(
            studentName: studentName,
            className: className,
            fatherName: fatherName,
            parentContact: parentContact,
            receiptNumber: receiptNumber,
            studentId: studentId,
            admissionNo: admissionNo,
            rollNo: rollNo,
            section: section,
            month: month,
            feeType: feeType,
            monthFee: monthFee,
            previousDues: previousDues,
            totalDues: totalDues,
            received: received,
            remainingDues: remainingDues,
            discount: discount,
            fine: fine,
            dueDate: dueDate,
            paymentDate: paymentDate,
            paymentStatus: paymentStatus,
            paymentMethod: paymentMethod,
            date: date,
            receivedBy: receivedBy,
            schoolName: schoolName,
            schoolAddress: schoolAddress,
            schoolPhone: schoolPhone,
            logoBytes: logoBytes,
          );
        },
      ),
    );

    return pdf.save();
  }

  static pw.Widget _buildReceiptContent({
    required String receiptNumber,
    required String studentName,
    required String className,
    required String fatherName,
    String? parentContact,
    String? studentId,
    String? admissionNo,
    String? rollNo,
    String? section,
    required String month,
    String? feeType,
    required double monthFee,
    required double previousDues,
    required double totalDues,
    required double received,
    required double remainingDues,
    double discount = 0,
    double fine = 0,
    String? dueDate,
    String? paymentDate,
    String? paymentStatus,
    String? paymentMethod,
    required String date,
    String? receivedBy,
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
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Row(
              children: [
                pw.Text(
                  "RECEIPT #: ",
                  style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                ),
                pw.Text(receiptNumber),
              ],
            ),
            pw.Row(
              children: [
                pw.Text(
                  "DATE: ",
                  style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                ),
                pw.Text(date),
              ],
            ),
          ],
        ),
        pw.SizedBox(height: 10),
        pw.Row(
          children: [
            _buildInfoRow("STUDENT NAME", studentName),
            pw.SizedBox(width: 20),
            _buildInfoRow("STUDENT ID", studentId ?? "Not Available"),
          ],
        ),
        pw.SizedBox(height: 10),
        pw.Row(
          children: [
            _buildInfoRow("ADMISSION NO", admissionNo ?? "Not Available"),
            pw.SizedBox(width: 20),
            _buildInfoRow("ROLL NO", rollNo ?? "Not Available"),
          ],
        ),
        pw.SizedBox(height: 10),
        pw.Row(
          children: [
            _buildInfoRow("CLASS", className),
            pw.SizedBox(width: 20),
            _buildInfoRow("SECTION", section ?? "Not Available"),
          ],
        ),
        pw.SizedBox(height: 10),
        pw.Row(
          children: [
            _buildInfoRow("FATHER/PARENT", fatherName),
            pw.SizedBox(width: 20),
            _buildInfoRow("PARENT CONTACT", parentContact ?? "Not Available"),
          ],
        ),
        pw.SizedBox(height: 10),
        pw.Row(
          children: [
            _buildInfoRow("FEE MONTH", month),
            pw.SizedBox(width: 20),
            _buildInfoRow("FEE TYPE", feeType ?? "Monthly Fee"),
          ],
        ),
        pw.SizedBox(height: 10),
        pw.Row(
          children: [
            _buildInfoRow("CURRENT FEE", _money(monthFee)),
            pw.SizedBox(width: 20),
            _buildInfoRow("PREVIOUS DUES", _money(previousDues)),
          ],
        ),
        pw.SizedBox(height: 10),
        pw.Row(
          children: [
            _buildInfoRow("TOTAL AMOUNT", _money(totalDues)),
            pw.SizedBox(width: 20),
            _buildInfoRow("PAID AMOUNT", _money(received)),
          ],
        ),
        pw.SizedBox(height: 10),
        pw.Row(
          children: [
            _buildInfoRow("REMAINING AMOUNT", _money(remainingDues)),
            pw.SizedBox(width: 20),
            _buildInfoRow("RECEIPT NO", receiptNumber),
          ],
        ),
        pw.SizedBox(height: 10),
        pw.Row(
          children: [
            _buildInfoRow("DISCOUNT", _money(discount)),
            pw.SizedBox(width: 20),
            _buildInfoRow("FINE", _money(fine)),
          ],
        ),
        pw.SizedBox(height: 10),
        pw.Row(
          children: [
            _buildInfoRow("DUE DATE", dueDate ?? "Not Available"),
            pw.SizedBox(width: 20),
            _buildInfoRow("PAYMENT DATE", paymentDate ?? "Not Available"),
          ],
        ),
        pw.SizedBox(height: 10),
        pw.Row(
          children: [
            _buildInfoRow("PAYMENT STATUS", paymentStatus ?? "Not Available"),
            pw.SizedBox(width: 20),
            _buildInfoRow("PAYMENT METHOD", paymentMethod ?? "Not Available"),
          ],
        ),
        pw.SizedBox(height: 30),
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            _buildInfoRow("RECEIVED BY", receivedBy ?? ""),
            _buildInfoRow("SIGNATURE", ""),
          ],
        ),
      ],
    );
  }

  static String _money(double value) => value.toStringAsFixed(0);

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
    await PdfOutputService.preview(pdfData, 'fee_receipt.pdf');
  }

  static Future<PdfSaveResult?> downloadPdf(
    Uint8List pdfData, {
    required String fileName,
  }) {
    return PdfOutputService.download(pdfData, fileName);
  }

  static Future<Uint8List> generateExamReport({
    required String studentName,
    required String className,
    required String examName,
    required List<Map<String, dynamic>>
    subjects, // { 'name': 'Math', 'total': 100, 'obtained': 85 }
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
                        pw.Text(
                          "Student: $studentName",
                          style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                        ),
                        pw.Text("Class: $className"),
                      ],
                    ),
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.end,
                      children: [
                        pw.Text(
                          "Examination: $examName",
                          style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                        ),
                        pw.Text(
                          "Date: ${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}",
                        ),
                      ],
                    ),
                  ],
                ),
                pw.SizedBox(height: 20),
                pw.TableHelper.fromTextArray(
                  context: context,
                  headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                  headers: [
                    'Subject',
                    'Total Marks',
                    'Obtained Marks',
                    'Grade',
                  ],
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

                    return [
                      s['name'],
                      s['total'].toString(),
                      s['obtained'].toString(),
                      grade,
                    ];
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
                        pw.Text(
                          "Grand Total: $totalObtained / $totalMax",
                          style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                        ),
                        pw.Text(
                          "Percentage: ${percentage.toStringAsFixed(2)}%",
                          style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                        ),
                        pw.Text(
                          "Result: ${percentage >= 40 ? 'PASS' : 'FAIL'}",
                          style: pw.TextStyle(
                            fontWeight: pw.FontWeight.bold,
                            color: percentage >= 40
                                ? PdfColors.green
                                : PdfColors.red,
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
                        pw.Text(
                          "Class Teacher",
                          style: const pw.TextStyle(fontSize: 10),
                        ),
                      ],
                    ),
                    pw.Column(
                      children: [
                        pw.SizedBox(width: 120, child: pw.Divider()),
                        pw.Text(
                          "Principal",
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
