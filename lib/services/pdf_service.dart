import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../models/student_model.dart';
import '../models/exam_model.dart';
import '../models/marks_model.dart';
import '../models/result_model.dart';
import '../models/subject_model.dart';

class PdfService {
  static Future<void> generateDmc({
    required StudentModel student,
    required ExamModel exam,
    required List<MarksModel> marks,
    required List<SubjectModel> subjects,
    required String classLabel,
    ResultModel? result,
  }) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(30),
        build: (pw.Context context) {
          return pw.Container(
            padding: const pw.EdgeInsets.all(20),
            decoration: pw.BoxDecoration(
              border: pw.Border.all(width: 1),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.center,
              children: [
                _buildDmcHeader(exam.examName),
                pw.SizedBox(height: 20),
                _buildStudentInfo(student, classLabel),
                pw.SizedBox(height: 20),
                _buildMarksTable(marks, subjects),
                pw.SizedBox(height: 20),
                _buildFooter(result),
              ],
            ),
          );
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
      name: 'DMC_${student.rollNo}_${student.firstName}.pdf',
    );
  }

  static Future<void> generateRollNoSlips({
    required String examName,
    required String className,
    required List<StudentModel> students,
  }) async {
    final pdf = pw.Document();

    // Group students 4 per page
    for (var i = 0; i < students.length; i += 4) {
      final chunk = students.sublist(i, i + 4 > students.length ? students.length : i + 4);
      pdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          build: (pw.Context context) {
            return pw.Column(
              children: chunk.map((student) {
                return pw.Container(
                  margin: const pw.EdgeInsets.only(bottom: 10),
                  padding: const pw.EdgeInsets.all(15),
                  decoration: pw.BoxDecoration(
                    border: pw.Border.all(width: 1),
                  ),
                  child: pw.Column(
                    children: [
                      pw.Text('SCHOOL MANAGEMENT SYSTEM',
                          style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 14)),
                      pw.Text('EXAMINATION ENTRY SLIP - $examName',
                          style: const pw.TextStyle(fontSize: 10)),
                      pw.Divider(),
                      pw.Row(
                        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                        children: [
                          pw.Column(
                            crossAxisAlignment: pw.CrossAxisAlignment.start,
                            children: [
                              _infoRow('Student Name:', student.firstName + (student.lastName != null ? ' ${student.lastName}' : '')),
                              _infoRow('Father Name:', student.fatherName ?? '-'),
                            ],
                          ),
                          pw.Column(
                            crossAxisAlignment: pw.CrossAxisAlignment.start,
                            children: [
                              _infoRow('Roll Number:', student.rollNo ?? '-'),
                              _infoRow('Class:', className),
                            ],
                          ),
                        ],
                      ),
                      pw.SizedBox(height: 10),
                      pw.Row(
                        mainAxisAlignment: pw.MainAxisAlignment.end,
                        children: [
                          pw.Text('Authorized Signature: _________________',
                              style: const pw.TextStyle(fontSize: 8)),
                        ],
                      ),
                    ],
                  ),
                );
              }).toList(),
            );
          },
        ),
      );
    }

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
      name: 'RollNoSlips_$className.pdf',
    );
  }

  static Future<void> generateDateSheet({
    required String examName,
    required String className,
    required List<Map<String, dynamic>> schedule,
  }) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              _buildHeader('EXAMINATION DATE SHEET'),
              pw.Divider(thickness: 2),
              pw.SizedBox(height: 10),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  _infoRow('Examination:', examName),
                  _infoRow('Class:', className),
                ],
              ),
              pw.SizedBox(height: 20),
              pw.TableHelper.fromTextArray(
                context: null,
                headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                headers: ['Date', 'Day', 'Subject', 'Time Slot'],
                data: schedule.map((item) {
                  return [
                    item['date']?.toString() ?? '',
                    item['day']?.toString() ?? '',
                    item['subject']?.toString() ?? '',
                    item['time']?.toString() ?? '',
                  ];
                }).toList(),
              ),
              pw.SizedBox(height: 40),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Column(
                    children: [
                      pw.Container(
                        width: 120,
                        decoration: const pw.BoxDecoration(
                          border: pw.Border(top: pw.BorderSide()),
                        ),
                      ),
                      pw.Text('Exam Controller', style: const pw.TextStyle(fontSize: 10)),
                    ],
                  ),
                  pw.Column(
                    children: [
                      pw.Container(
                        width: 120,
                        decoration: const pw.BoxDecoration(
                          border: pw.Border(top: pw.BorderSide()),
                        ),
                      ),
                      pw.Text('Principal Signature', style: const pw.TextStyle(fontSize: 10)),
                    ],
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
      name: 'DateSheet_${className}_$examName.pdf',
    );
  }

  static Future<void> generateAttendanceSheet({
    required String examName,
    required String subjectName,
    required String className,
    required List<StudentModel> students,
  }) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return [
            _buildHeader('EXAM ATTENDANCE SHEET'),
            pw.Divider(thickness: 2),
            pw.SizedBox(height: 10),
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    _infoRow('Examination:', examName),
                    _infoRow('Subject:', subjectName),
                  ],
                ),
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    _infoRow('Class:', className),
                    _infoRow('Date:', DateTime.now().toString().split(' ')[0]),
                  ],
                ),
              ],
            ),
            pw.SizedBox(height: 20),
            pw.TableHelper.fromTextArray(
              context: null,
              headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
              headers: ['Roll No', 'Student Name', 'Father Name', 'Student Signature', 'Status'],
              data: students.map((s) {
                return [
                  s.rollNo ?? '-',
                  '${s.firstName} ${s.lastName ?? ""}',
                  s.fatherName ?? '-',
                  '',
                  '',
                ];
              }).toList(),
            ),
          ];
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
      name: 'AttendanceSheet_${className}_$subjectName.pdf',
    );
  }

  static Future<void> generateBlankAwardList({
    required String examName,
    required String subjectName,
    required String className,
    required List<StudentModel> students,
  }) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return [
            _buildHeader('BLANK AWARD LIST'),
            pw.Divider(thickness: 2),
            pw.SizedBox(height: 10),
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    _infoRow('Examination:', examName),
                    _infoRow('Subject:', subjectName),
                  ],
                ),
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    _infoRow('Class:', className),
                    _infoRow('Date:', DateTime.now().toString().split(' ')[0]),
                  ],
                ),
              ],
            ),
            pw.SizedBox(height: 20),
            pw.TableHelper.fromTextArray(
              context: null,
              headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
              headers: ['Roll No', 'Student Name', 'Marks Obtained', 'Marks in Words', 'Remarks'],
              data: students.map((s) {
                return [
                  s.rollNo ?? '-',
                  '${s.firstName} ${s.lastName ?? ""}',
                  '',
                  '',
                  '',
                ];
              }).toList(),
            ),
            pw.SizedBox(height: 50),
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Column(
                  children: [
                    pw.Container(
                      width: 150,
                      decoration: const pw.BoxDecoration(
                        border: pw.Border(top: pw.BorderSide()),
                      ),
                    ),
                    pw.SizedBox(height: 5),
                    pw.Text('Teacher Signature', style: const pw.TextStyle(fontSize: 10)),
                  ],
                ),
                pw.Column(
                  children: [
                    pw.Container(
                      width: 150,
                      decoration: const pw.BoxDecoration(
                        border: pw.Border(top: pw.BorderSide()),
                      ),
                    ),
                    pw.SizedBox(height: 5),
                    pw.Text('Controller Signature', style: const pw.TextStyle(fontSize: 10)),
                  ],
                ),
              ],
            ),
          ];
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
      name: 'BlankAwardList_${className}_$subjectName.pdf',
    );
  }

  static pw.Widget _buildHeader(String title) {
    return pw.Center(
      child: pw.Column(
        children: [
          pw.Text('EXAMINATION DEPARTMENT',
              style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold)),
          pw.Text(title.toUpperCase(),
              style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold)),
        ],
      ),
    );
  }

  static pw.Widget _buildDmcHeader(String examName) {
    return pw.Center(
      child: pw.Column(
        children: [
          pw.Text('EXAMINATION DEPARTMENT',
              style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold)),
          pw.Text('DETAILED MARKS CERTIFICATE',
              style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold)),
          pw.Text(examName.toUpperCase(),
              style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
        ],
      ),
    );
  }

  static pw.Widget _buildStudentInfo(StudentModel student, String classLabel) {
    return pw.Column(
      children: [
        pw.Row(
          children: [
            pw.Expanded(child: _infoRow('Student Name:', student.firstName + (student.lastName != null ? ' ${student.lastName}' : ''))),
            pw.Expanded(child: _infoRow('Roll Number:', student.rollNo ?? '-')),
          ],
        ),
        pw.Row(
          children: [
            pw.Expanded(child: _infoRow('Father Name:', student.fatherName ?? '-')),
            pw.Expanded(child: _infoRow('Class:', classLabel)),
          ],
        ),
      ],
    );
  }

  static pw.Widget _infoRow(String label, String value) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 4),
      child: pw.Row(
        mainAxisSize: pw.MainAxisSize.min,
        children: [
          pw.Text(label, style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10)),
          pw.SizedBox(width: 5),
          pw.Text(value, style: const pw.TextStyle(fontSize: 10)),
          pw.SizedBox(width: 10),
          pw.Expanded(
            child: pw.Container(
              height: 0.5,
              color: PdfColors.grey,
            ),
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildMarksTable(List<MarksModel> marks, List<SubjectModel> subjects) {
    return pw.TableHelper.fromTextArray(
      context: null,
      headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
      headers: ['Subject', 'Total Marks', 'Obtained', 'Grade', 'Remarks'],
      data: marks.map((m) {
        final subject = subjects.where((s) => s.id == m.subjectId).firstOrNull;
        return [
          subject?.subjectName ?? 'Unknown',
          m.totalMarks.toString(),
          m.obtainedMarks.toString(),
          m.grade ?? '-',
          m.remarks ?? '-',
        ];
      }).toList(),
    );
  }

  static pw.Widget _buildFooter(ResultModel? result) {
    if (result == null) return pw.SizedBox();
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      crossAxisAlignment: pw.CrossAxisAlignment.end,
      children: [
        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text('Total: ${result.totalObtained}/${result.totalMarks}',
                style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
            pw.Text('Percentage: ${result.percentage.toStringAsFixed(1)}%'),
            pw.Text('Grade: ${result.grade}'),
            pw.Text('Position: ${result.rank ?? "-"}'),
          ],
        ),
        pw.Column(
          children: [
            pw.Container(
              width: 120,
              decoration: const pw.BoxDecoration(
                border: pw.Border(top: pw.BorderSide()),
              ),
            ),
            pw.Text('Principal Signature', style: const pw.TextStyle(fontSize: 10)),
          ],
        ),
      ],
    );
  }
}
