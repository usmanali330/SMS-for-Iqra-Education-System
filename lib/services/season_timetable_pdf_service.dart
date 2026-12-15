import 'dart:io';
import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../models/season_timetable_model.dart';

class SeasonTimetablePdfService {
  static const _blue = PdfColor.fromInt(0xFF12388E);
  static const _orange = PdfColor.fromInt(0xFFFFE6D1);
  static const _alternate = PdfColor.fromInt(0xFFF4F7FC);

  static Future<Uint8List> build({
    required String season,
    required List<SeasonTimetablePeriod> periods,
    required String schoolName,
    required String schoolAddress,
    required String schoolPhone,
    Uint8List? logoBytes,
  }) async {
    final pdf = pw.Document();
    pw.Font? regular;
    pw.Font? bold;
    final regularFile = File(r'C:\Windows\Fonts\arial.ttf');
    final boldFile = File(r'C:\Windows\Fonts\arialbd.ttf');
    if (await regularFile.exists()) {
      regular = pw.Font.ttf(
        ByteData.sublistView(await regularFile.readAsBytes()),
      );
    }
    if (await boldFile.exists()) {
      bold = pw.Font.ttf(ByteData.sublistView(await boldFile.readAsBytes()));
    }
    final logo = logoBytes == null ? null : pw.MemoryImage(logoBytes);
    final rowFontSize = (430 / (periods.length + 1) * 0.42)
        .clamp(4.0, 8.0)
        .toDouble();
    final rowPadding = (rowFontSize / 2).clamp(1.0, 4.0).toDouble();
    final theme = pw.ThemeData.withFont(
      base: regular ?? pw.Font.helvetica(),
      bold: bold ?? pw.Font.helveticaBold(),
    );
    final resolvedName = schoolName.trim().isEmpty
        ? 'School Management System'
        : schoolName.trim();
    final resolvedAddress = schoolAddress.trim().isEmpty
        ? 'Adina, Mardan Swabi Road, Near Razzar Shadi Hall, Adina Pul'
        : schoolAddress.trim();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4.landscape,
        margin: const pw.EdgeInsets.fromLTRB(24, 14, 24, 16),
        theme: theme,
        build: (_) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.stretch,
          children: [
            pw.SizedBox(
              height: 64,
              child: pw.Row(
                children: [
                  if (logo != null)
                    pw.Container(
                      width: 58,
                      height: 58,
                      margin: const pw.EdgeInsets.only(right: 12),
                      child: pw.Image(logo, fit: pw.BoxFit.contain),
                    ),
                  pw.Expanded(
                    child: pw.Column(
                      mainAxisAlignment: pw.MainAxisAlignment.center,
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(
                          resolvedName.toUpperCase(),
                          textDirection: _direction(resolvedName),
                          style: pw.TextStyle(
                            color: _blue,
                            fontSize: 17,
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),
                        pw.Text(
                          'Adina Campus',
                          style: const pw.TextStyle(fontSize: 9),
                        ),
                        pw.Text(
                          resolvedAddress,
                          textDirection: _direction(resolvedAddress),
                          style: const pw.TextStyle(fontSize: 8),
                        ),
                        if (schoolPhone.trim().isNotEmpty)
                          pw.Text(
                            'Phone: ${schoolPhone.trim()}',
                            style: const pw.TextStyle(fontSize: 8),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            pw.SizedBox(height: 7),
            pw.Container(
              height: 27,
              alignment: pw.Alignment.center,
              color: _blue,
              child: pw.Text(
                '${season.toUpperCase()} TIME TABLE',
                style: pw.TextStyle(
                  color: PdfColors.white,
                  fontSize: 14,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
            ),
            pw.SizedBox(height: 6),
            pw.Expanded(
              child: pw.Column(
                children: [
                  pw.SizedBox(height: 25, child: _headerRow()),
                  for (var index = 0; index < periods.length; index++)
                    pw.Expanded(
                      child: _periodRow(
                        periods[index],
                        index,
                        rowFontSize,
                        rowPadding,
                      ),
                    ),
                ],
              ),
            ),
            pw.SizedBox(height: 12),
            pw.Align(
              alignment: pw.Alignment.centerRight,
              child: pw.Container(
                width: 150,
                padding: const pw.EdgeInsets.only(top: 4),
                decoration: const pw.BoxDecoration(
                  border: pw.Border(
                    top: pw.BorderSide(color: PdfColors.black, width: 0.7),
                  ),
                ),
                child: pw.Text('Principal', textAlign: pw.TextAlign.center),
              ),
            ),
          ],
        ),
      ),
    );
    return pdf.save();
  }

  static pw.Widget _headerRow() => pw.Row(
    children: [
      _cell('Time', flex: 2, header: true),
      for (final day in const [
        'Monday',
        'Tuesday',
        'Wednesday',
        'Thursday',
        'Friday',
        'Saturday',
      ])
        _cell(day, flex: 3, header: true),
    ],
  );

  static pw.Widget _periodRow(
    SeasonTimetablePeriod period,
    int index,
    double fontSize,
    double padding,
  ) {
    final background = period.isBreak
        ? _orange
        : index.isEven
        ? PdfColors.white
        : _alternate;
    return pw.Row(
      children: [
        _cell(
          '${_displayTime(period.startTime)} - ${_displayTime(period.endTime)}',
          flex: 2,
          background: background,
          fontSize: fontSize,
          padding: padding,
        ),
        if (period.isBreak)
          pw.Expanded(
            flex: 18,
            child: pw.Container(
              alignment: pw.Alignment.center,
              padding: pw.EdgeInsets.all(padding),
              decoration: pw.BoxDecoration(
                color: background,
                border: pw.Border.all(color: PdfColors.grey500, width: 0.4),
              ),
              child: pw.Text(
                period.label,
                textDirection: _direction(period.label),
                textAlign: pw.TextAlign.center,
                maxLines: 1,
                style: pw.TextStyle(fontSize: fontSize),
              ),
            ),
          )
        else
          for (var day = 1; day <= 6; day++)
            _cell(
              period.cells[day] ?? '',
              flex: 3,
              background: background,
              fontSize: fontSize,
              padding: padding,
            ),
      ],
    );
  }

  static pw.Widget _cell(
    String value, {
    required int flex,
    bool header = false,
    PdfColor? background,
    double fontSize = 8,
    double padding = 3,
  }) => pw.Expanded(
    flex: flex,
    child: pw.Container(
      alignment: pw.Alignment.center,
      padding: pw.EdgeInsets.all(padding),
      decoration: pw.BoxDecoration(
        color: header ? _blue : background ?? PdfColors.white,
        border: pw.Border.all(color: PdfColors.grey500, width: 0.4),
      ),
      child: pw.Text(
        value,
        textDirection: _direction(value),
        textAlign: pw.TextAlign.center,
        maxLines: 2,
        style: pw.TextStyle(
          color: header ? PdfColors.white : PdfColors.black,
          fontSize: header ? 9 : fontSize,
          fontWeight: header ? pw.FontWeight.bold : pw.FontWeight.normal,
        ),
      ),
    ),
  );

  static pw.TextDirection _direction(String value) =>
      RegExp(r'[\u0600-\u06FF]').hasMatch(value)
      ? pw.TextDirection.rtl
      : pw.TextDirection.ltr;

  static String _displayTime(String time) {
    final parts = time.split(':');
    if (parts.length != 2) return time;
    final hour = int.tryParse(parts[0]);
    if (hour == null) return time;
    final displayHour = hour % 12 == 0 ? 12 : hour % 12;
    return '${displayHour.toString().padLeft(2, '0')}:${parts[1]}';
  }
}
