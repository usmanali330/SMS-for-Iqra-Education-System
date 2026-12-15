import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../models/payroll_model.dart';

class PayrollPdfService {
  static String _money(int value) =>
      '${value ~/ 100}.${(value % 100).abs().toString().padLeft(2, '0')}';

  static Future<Uint8List> salarySlip(PayrollRecord payroll) async {
    final doc = pw.Document();
    doc.addPage(pw.Page(
      pageFormat: PdfPageFormat.a4,
      build: (_) => pw.Padding(
        padding: const pw.EdgeInsets.all(28),
        child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
          pw.Text('SALARY SLIP', style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold)),
          pw.SizedBox(height: 18),
          pw.Text('Staff: ${payroll.staffName}'),
          pw.Text('Payroll month: ${payroll.month}'),
          pw.Text('Status: ${payroll.status}'),
          pw.Divider(),
          pw.Text('Basic pay: ${_money(payroll.basicPay)}'),
          pw.Text('Allowances: ${_money(payroll.allowances)}'),
          pw.Text('Deductions and adjustments: ${_money(payroll.grossPay - payroll.netPay)}'),
          pw.Divider(),
          pw.Text('Net pay: ${_money(payroll.netPay)}', style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
          pw.Text('Paid: ${_money(payroll.paidAmount)}'),
          pw.Text('Balance: ${_money(payroll.due)}'),
        ]),
      ),
    ));
    return doc.save();
  }

  static Future<Uint8List> monthlySheet(String month, List<PayrollRecord> rows) async {
    final doc = pw.Document();
    doc.addPage(pw.MultiPage(
      pageFormat: PdfPageFormat.a4.landscape,
      build: (_) => [
        pw.Text('Monthly Payroll · $month', style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold)),
        pw.SizedBox(height: 12),
        pw.TableHelper.fromTextArray(
          headers: ['Staff', 'Basic', 'Allowances', 'Deductions', 'Net pay', 'Paid', 'Balance', 'Status'],
          data: rows.map((p) => [p.staffName, _money(p.basicPay), _money(p.allowances), _money(p.deductions), _money(p.netPay), _money(p.paidAmount), _money(p.due), p.status]).toList(),
        ),
      ],
    ));
    return doc.save();
  }
}
