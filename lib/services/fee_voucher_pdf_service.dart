import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

class FeeVoucherPdfRecord {
  final String studentName;
  final String admissionNo;
  final String className;
  final String mobileNo;
  final String voucherMonth;
  final String dueDate;
  final String amount;
  final String voucherNumber;

  const FeeVoucherPdfRecord({
    required this.studentName,
    required this.admissionNo,
    required this.className,
    required this.mobileNo,
    required this.voucherMonth,
    required this.dueDate,
    required this.amount,
    required this.voucherNumber,
  });
}

class FeeVoucherPdfService {
  static Future<Uint8List> build({
    required String schoolName,
    required List<FeeVoucherPdfRecord> vouchers,
    Uint8List? logoBytes,
  }) async {
    final document = pw.Document();
    final logo = logoBytes == null ? null : pw.MemoryImage(logoBytes);
    for (var start = 0; start < vouchers.length; start += 4) {
      final pageItems = vouchers.skip(start).take(4).toList();
      final cells = <pw.Widget>[];
      for (var index = 0; index < 4; index++) {
        cells.add(
          index < pageItems.length
              ? _voucher(schoolName, pageItems[index], logo)
              : pw.SizedBox(),
        );
      }
      document.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(20),
          build: (_) => pw.Column(
            children: [
              pw.Expanded(
                child: pw.Row(
                  crossAxisAlignment: pw.CrossAxisAlignment.stretch,
                  children: [
                    pw.Expanded(child: cells[0]),
                    pw.SizedBox(width: 12),
                    pw.Expanded(child: cells[1]),
                  ],
                ),
              ),
              pw.SizedBox(height: 12),
              pw.Expanded(
                child: pw.Row(
                  crossAxisAlignment: pw.CrossAxisAlignment.stretch,
                  children: [
                    pw.Expanded(child: cells[2]),
                    pw.SizedBox(width: 12),
                    pw.Expanded(child: cells[3]),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }
    return document.save();
  }

  static pw.Widget _voucher(
    String schoolName,
    FeeVoucherPdfRecord voucher,
    pw.MemoryImage? logo,
  ) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(12),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.blue900, width: 1),
        borderRadius: const pw.BorderRadius.all(pw.Radius.circular(6)),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Row(
            children: [
              if (logo != null)
                pw.Container(
                  width: 32,
                  height: 32,
                  margin: const pw.EdgeInsets.only(right: 8),
                  child: pw.Image(logo),
                ),
              pw.Expanded(
                child: pw.Text(
                  schoolName,
                  maxLines: 2,
                  style: pw.TextStyle(
                    fontSize: 12,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          pw.Divider(color: PdfColors.blue900),
          pw.Text('MONTHLY FEE VOUCHER',
              style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10)),
          pw.SizedBox(height: 6),
          _line('Voucher No.', voucher.voucherNumber),
          _line('Month', voucher.voucherMonth),
          _line('Student', voucher.studentName),
          _line('Admission No.', voucher.admissionNo),
          _line('Class', voucher.className),
          _line('Mobile No.', voucher.mobileNo),
          _line('Due Date', voucher.dueDate),
          pw.Spacer(),
          pw.Container(
            padding: const pw.EdgeInsets.symmetric(vertical: 8),
            alignment: pw.Alignment.center,
            color: PdfColors.blue50,
            child: pw.Text(
              'AMOUNT DUE: ${voucher.amount}',
              style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold),
            ),
          ),
          pw.SizedBox(height: 10),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text('Cashier: __________________', style: const pw.TextStyle(fontSize: 8)),
              pw.Text('Parent Signature: __________', style: const pw.TextStyle(fontSize: 8)),
            ],
          ),
        ],
      ),
    );
  }

  static pw.Widget _line(String label, String value) => pw.Padding(
    padding: const pw.EdgeInsets.only(top: 5),
    child: pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.SizedBox(
          width: 72,
          child: pw.Text('$label:', style: const pw.TextStyle(fontSize: 8)),
        ),
        pw.Expanded(
          child: pw.Text(value, style: const pw.TextStyle(fontSize: 8)),
        ),
      ],
    ),
  );
}
