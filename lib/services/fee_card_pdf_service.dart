import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../repositories/fee_register_repository.dart';
import 'fee_register_math.dart';

class FeeCardData {
  final FeeStudent student;
  final FeeCardFigures figures;
  final String billDate;

  const FeeCardData({
    required this.student,
    required this.figures,
    required this.billDate,
  });
}

/// Prints the workbook's Print Cards and Student Statement sheets.
class FeeCardPdfService {
  const FeeCardPdfService._();

  static const logoAsset = 'assets/images/iqra_fee_card_logo.jpg';

  static const _navy = PdfColor.fromInt(0xFF1F2A5A);
  static const _gold = PdfColor.fromInt(0xFFC9A227);
  static const _cream = PdfColor.fromInt(0xFFFFF2CC);
  static const _grey = PdfColor.fromInt(0xFFEDEDED);
  static const _line = PdfColor.fromInt(0xFF808080);
  static const _red = PdfColor.fromInt(0xFFC00000);
  static const _rowHeight = 15.5;

  static Future<Uint8List> defaultLogo() async =>
      (await rootBundle.load(logoAsset)).buffer.asUint8List();

  /// One A4 page per student: Parent Copy on top, School Copy below.
  static Future<Uint8List> cards({
    required List<FeeCardData> cards,
    required FeeRegisterSettings settings,
    Uint8List? logo,
  }) {
    final document = pw.Document();
    final image = logo == null ? null : pw.MemoryImage(logo);
    for (final card in cards) {
      document.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.symmetric(horizontal: 30, vertical: 16),
          build: (_) => pw.Column(
            children: [
              _card(card, settings, image, 'PARENT COPY'),
              pw.Padding(
                padding: const pw.EdgeInsets.symmetric(vertical: 6),
                child: pw.Text(
                  '- - - - - - - - - - - - - - - - - - - - - - - -  cut here  '
                  '- - - - - - - - - - - - - - - - - - - - - - - -',
                  style: const pw.TextStyle(fontSize: 7, color: _line),
                ),
              ),
              _card(card, settings, image, 'SCHOOL COPY'),
            ],
          ),
        ),
      );
    }
    return document.save();
  }

  static pw.Widget _card(
    FeeCardData data,
    FeeRegisterSettings settings,
    pw.ImageProvider? logo,
    String copy,
  ) {
    final student = data.student;
    final figures = data.figures;
    final serial =
        '${figures.month.substring(2, 4)}${figures.month.substring(5)}'
        '-${student.admissionNo}';
    return pw.Container(
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: _navy, width: 2),
      ),
      padding: const pw.EdgeInsets.only(bottom: 3),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.stretch,
        children: [
          _header(settings, logo, copy),
          _info('S. No:', serial, 'Date:', dayLabel(data.billDate)),
          _info(
            'For Month:',
            monthLabel(figures.month),
            'Admission No:',
            student.admissionNo,
          ),
          _info(
            'Student Name:',
            student.name,
            "Father's Name:",
            student.fatherName,
          ),
          _info(
            'Class / Section:',
            student.classLabel,
            'Due Date:',
            settings.dueNote,
          ),
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Expanded(flex: 39, child: _charges(figures)),
              pw.SizedBox(width: 8),
              pw.Expanded(flex: 61, child: _months(figures)),
            ],
          ),
          pw.Padding(
            padding: const pw.EdgeInsets.fromLTRB(8, 3, 8, 0),
            child: pw.Text(
              'Previous Arrears = all unpaid fee since admission. Session '
              '${sessionLabel(figures.sessionYear)} record shown on right. '
              'Keep this card safe.',
              style: pw.TextStyle(
                fontSize: 6.5,
                color: _line,
                fontStyle: pw.FontStyle.italic,
              ),
            ),
          ),
          pw.Padding(
            padding: const pw.EdgeInsets.fromLTRB(4, 13, 40, 0),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                for (final role in ['Fees Clerk', 'Principal', 'Parent'])
                  pw.Text(
                    '$role: ______________',
                    style: pw.TextStyle(
                      fontSize: 8,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static pw.Widget _header(
    FeeRegisterSettings settings,
    pw.ImageProvider? logo,
    String copy,
  ) {
    return pw.SizedBox(
      height: 56,
      child: pw.Stack(
        children: [
          if (logo != null)
            pw.Positioned(
              left: 4,
              top: 2,
              child: pw.SizedBox(
                width: 46,
                height: 52,
                child: pw.Image(logo, fit: pw.BoxFit.contain),
              ),
            ),
          pw.Positioned(
            left: 54,
            right: 54,
            top: 2,
            child: pw.Column(
              children: [
                pw.Text(
                  settings.schoolName,
                  maxLines: 1,
                  style: pw.TextStyle(
                    fontSize: 18,
                    fontWeight: pw.FontWeight.bold,
                    color: _navy,
                  ),
                ),
                pw.SizedBox(height: 2),
                pw.Text(
                  '${settings.address}    Mob: ${settings.mobile}',
                  style: pw.TextStyle(
                    fontSize: 8.5,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.SizedBox(height: 4),
                pw.Text(
                  'MONTHLY FEE CARD',
                  style: pw.TextStyle(
                    fontSize: 10,
                    fontWeight: pw.FontWeight.bold,
                    color: _gold,
                  ),
                ),
              ],
            ),
          ),
          pw.Positioned(
            right: 0,
            bottom: 0,
            child: pw.Container(
              width: 130,
              color: _navy,
              padding: const pw.EdgeInsets.symmetric(vertical: 4),
              alignment: pw.Alignment.center,
              child: pw.Text(
                copy,
                style: pw.TextStyle(
                  fontSize: 9,
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  static pw.Widget _cell(
    String text, {
    pw.Alignment align = pw.Alignment.centerLeft,
    bool bold = false,
    double size = 8,
    PdfColor? color,
    PdfColor? fill,
  }) {
    return pw.Container(
      height: _rowHeight,
      alignment: align,
      padding: const pw.EdgeInsets.symmetric(horizontal: 5),
      color: fill,
      // FittedBox cannot scale an empty string.
      child: text.isEmpty
          ? null
          : pw.FittedBox(
              fit: pw.BoxFit.scaleDown,
              child: pw.Text(
                text,
                style: pw.TextStyle(
                  fontSize: size,
                  fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
                  color: color,
                ),
              ),
            ),
    );
  }

  static pw.Widget _info(
    String label1,
    String value1,
    String label2,
    String value2,
  ) {
    pw.Widget pair(String label, String value) => pw.Table(
      border: pw.TableBorder.all(color: _line, width: .5),
      columnWidths: const {
        0: pw.FlexColumnWidth(1),
        1: pw.FlexColumnWidth(1.4),
      },
      children: [
        pw.TableRow(
          children: [_cell(label, bold: true), _cell(value, bold: true)],
        ),
      ],
    );
    return pw.Row(
      children: [
        pw.Expanded(flex: 39, child: pair(label1, value1)),
        pw.SizedBox(width: 8),
        pw.Expanded(flex: 61, child: pair(label2, value2)),
      ],
    );
  }

  static pw.Widget _charges(FeeCardFigures figures) {
    pw.TableRow row(
      String label,
      int value, {
      bool bold = false,
      PdfColor? fill,
    }) => pw.TableRow(
      children: [
        _cell(label, bold: bold, fill: fill),
        _cell(
          rupees(value),
          align: pw.Alignment.centerRight,
          bold: bold,
          size: bold ? 9 : 8,
          fill: fill,
        ),
      ],
    );
    final heads = figures.current;
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.stretch,
      children: [
        _cell(
          'CURRENT MONTH CHARGES',
          align: pw.Alignment.center,
          bold: true,
          color: PdfColors.white,
          fill: _navy,
        ),
        pw.Table(
          border: pw.TableBorder.all(color: _line, width: .5),
          columnWidths: const {
            0: pw.FlexColumnWidth(1),
            1: pw.FlexColumnWidth(1),
          },
          children: [
            row('Monthly Fee', heads.monthly),
            row('Admission Fee', heads.admission),
            row('Exam Fee', heads.exam),
            row('Transport Charges', heads.transport),
            row('Copies', heads.copies),
            row('Others', heads.others),
            row('Less: Discount', heads.discount),
            row('Current Month Total', figures.currentTotal, bold: true),
            row('Previous Arrears', figures.previousArrears, bold: true),
            row('TOTAL DUES', figures.totalDues, bold: true, fill: _cream),
            row('Total Paid', figures.totalPaid, bold: true),
            row(
              'Remaining Balance',
              figures.remaining,
              bold: true,
              fill: _cream,
            ),
          ],
        ),
        _cell(
          'STATUS:  ${figures.status}',
          align: pw.Alignment.center,
          bold: true,
          size: 10,
          color: _red,
        ),
      ],
    );
  }

  static pw.Widget _months(FeeCardFigures figures) {
    pw.Widget center(
      String text, {
      bool bold = false,
      PdfColor? color,
      PdfColor? fill,
    }) => _cell(
      text,
      align: pw.Alignment.center,
      bold: bold,
      size: 7.5,
      color: color,
      fill: fill,
    );
    return pw.Table(
      border: pw.TableBorder.all(color: _line, width: .5),
      columnWidths: {
        for (var i = 0; i < 5; i++) i: const pw.FlexColumnWidth(1),
      },
      children: [
        pw.TableRow(
          children: [
            for (final title in ['Month', 'Dues', 'Paid', 'Balance', 'Status'])
              center(title, bold: true, color: PdfColors.white, fill: _navy),
          ],
        ),
        for (var i = 0; i < 12; i++)
          pw.TableRow(
            children: [
              center(monthLabel(figures.months[i], short: true)),
              center(_blankOr(figures.rows[i]?.dues)),
              center(_blankOr(figures.rows[i]?.paid)),
              center(_blankOr(figures.rows[i]?.balance)),
              center(figures.rows[i]?.status ?? ''),
            ],
          ),
        pw.TableRow(
          children: [
            center('Session Total', bold: true, fill: _grey),
            center(rupees(figures.sessionDues), bold: true, fill: _grey),
            center(rupees(figures.sessionPaid), bold: true, fill: _grey),
            center(rupees(figures.sessionBalance), bold: true, fill: _grey),
            center('', fill: _grey),
          ],
        ),
      ],
    );
  }

  static String _blankOr(int? value) => value == null ? '' : rupees(value);

  static final statementFormat = PdfPageFormat.a4.landscape;

  static const statementColumns = [
    'Month',
    'Monthly Fee',
    'Admission',
    'Exam',
    'Transport',
    'Copies',
    'Others',
    'Discount',
    'Total Dues',
    'Paid',
    'Balance',
    'Status',
  ];

  static List<String> statementCells(MonthRow row) => [
    monthLabel(row.month, short: true),
    rupees(row.heads.monthly),
    rupees(row.heads.admission),
    rupees(row.heads.exam),
    rupees(row.heads.transport),
    rupees(row.heads.copies),
    rupees(row.heads.others),
    rupees(row.heads.discount),
    rupees(row.dues),
    rupees(row.paid),
    rupees(row.balance),
    row.status,
  ];

  static Future<Uint8List> statement({
    required FeeRegisterSettings settings,
    required FeeStudent student,
    required int year,
    required int openingBeforeSession,
    required List<MonthRow> months,
    required List<SessionSummary> lifetime,
  }) {
    final document = pw.Document();
    final headerStyle = pw.TextStyle(
      fontSize: 8,
      fontWeight: pw.FontWeight.bold,
      color: PdfColors.white,
    );
    pw.Widget table(List<String> headers, List<List<String>> data) =>
        pw.TableHelper.fromTextArray(
          headers: headers,
          data: data,
          headerStyle: headerStyle,
          headerDecoration: const pw.BoxDecoration(color: _navy),
          cellStyle: const pw.TextStyle(fontSize: 8),
          cellAlignment: pw.Alignment.center,
          border: pw.TableBorder.all(color: _line, width: .5),
        );
    document.addPage(
      pw.MultiPage(
        pageFormat: statementFormat,
        margin: const pw.EdgeInsets.all(28),
        build: (_) => [
          pw.Center(
            child: pw.Text(
              settings.schoolName,
              style: pw.TextStyle(
                fontSize: 17,
                fontWeight: pw.FontWeight.bold,
                color: _navy,
              ),
            ),
          ),
          pw.Center(
            child: pw.Text(
              '${settings.address}    Mob: ${settings.mobile}',
              style: const pw.TextStyle(fontSize: 9),
            ),
          ),
          pw.SizedBox(height: 6),
          pw.Center(
            child: pw.Text(
              'STUDENT FEE STATEMENT',
              style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold),
            ),
          ),
          pw.SizedBox(height: 8),
          pw.Text(
            'Admission No: ${student.admissionNo}    Name: ${student.name}    '
            "Father: ${student.fatherName}\n"
            'Current Class: ${student.classLabel}    '
            'Status: ${student.active ? 'Active' : 'Left'}    '
            'Admission Date: ${dayLabel(student.admissionDate)}\n'
            'Opening Balance: ${rupees(student.openingBalance)}    '
            'BALANCE TODAY: ${rupees(student.balance)}',
            style: const pw.TextStyle(fontSize: 9, lineSpacing: 3),
          ),
          pw.SizedBox(height: 10),
          pw.Text(
            'MONTH-WISE RECORD - SESSION ${sessionLabel(year)}',
            style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 4),
          table(statementColumns, months.map(statementCells).toList()),
          pw.Text(
            'Opening (before session): ${rupees(openingBeforeSession)}',
            style: const pw.TextStyle(fontSize: 8),
          ),
          pw.SizedBox(height: 12),
          pw.Text(
            'LIFETIME SUMMARY (every session since admission)',
            style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 4),
          table(
            [
              'Session',
              'Class',
              'Total Charged',
              'Total Paid',
              'Closing Balance',
            ],
            [
              for (final s in lifetime)
                [
                  sessionLabel(s.year),
                  s.className ?? '',
                  rupees(s.charged),
                  rupees(s.paid),
                  rupees(s.closingBalance),
                ],
            ],
          ),
        ],
      ),
    );
    return document.save();
  }
}
