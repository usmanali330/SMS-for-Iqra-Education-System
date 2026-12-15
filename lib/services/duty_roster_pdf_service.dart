import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

class DutyRosterPdfService {
  static Future<List<int>> build(
    DateTime weekStart,
    List<Map<String, Object?>> duties,
  ) async {
    final pdf = pw.Document();
    final monday = DateTime(
      weekStart.year,
      weekStart.month,
      weekStart.day,
    ).subtract(Duration(days: weekStart.weekday - 1));
    final weekEnd = monday.add(const Duration(days: 6));
    const days = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (_) => [
          pw.Text(
            'Weekly Duty Roster',
            style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 5),
          pw.Text(
            '${monday.toIso8601String().substring(0, 10)} to ${weekEnd.toIso8601String().substring(0, 10)}',
          ),
          pw.SizedBox(height: 16),
          pw.TableHelper.fromTextArray(
            headers: const ['Day', 'Time', 'Duty', 'Staff', 'Remarks'],
            data: [
              for (var day = 1; day <= 7; day++)
                for (final duty in duties.where(
                  (d) => d['recurrence'] == 'Daily' || d['weekday'] == day,
                ))
                  [
                    days[day - 1],
                    '${duty['start_time']}–${duty['end_time']}',
                    duty['title'],
                    duty['staff_name'],
                    duty['remarks'] ?? '',
                  ],
            ],
            headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
            cellStyle: const pw.TextStyle(fontSize: 9),
            headerDecoration: const pw.BoxDecoration(color: PdfColors.grey300),
            cellAlignment: pw.Alignment.centerLeft,
          ),
        ],
      ),
    );
    return pdf.save();
  }
}
