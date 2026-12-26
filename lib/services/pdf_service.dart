import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'pdf_output_service.dart';
import '../models/student_model.dart';
import '../models/promotion_model.dart';
import '../models/exam_model.dart';
import '../models/marks_model.dart';
import '../models/result_model.dart';
import '../models/subject_model.dart';

class PdfService {
  static Future<PdfSaveResult?> generateStudentProfile({
    required StudentModel student,
    required String classLabel,
    required String schoolName,
    required List<Map<String, Object?>> admissionHistory,
    required List<PromotionModel> promotionHistory,
    required List<Map<String, Object?>> withdrawalHistory,
    required List<Map<String, Object?>> familyMembers,
    bool download = false,
  }) async {
    final pdf = pw.Document();
    String value(Object? item) => item?.toString().trim().isNotEmpty == true
        ? item.toString()
        : '-';
    final details = <List<String>>[
      ['Student ID', value(student.studentId)],
      ['Admission Number', value(student.admissionNo)],
      ['Name', '${student.firstName} ${student.lastName ?? ''}'.trim()],
      ['Father', value(student.fatherName)],
      ['Mother', value(student.motherName)],
      ['Mother SNIC', value(student.motherNic)],
      ['Date of Birth', value(student.dateOfBirth)],
      ['Gender', value(student.gender)],
      ['Class', classLabel],
      ['Previous School', value(student.previousSchool)],
      ['Previous Class', value(student.previousClass)],
      ['Admission Date', value(student.admissionDate)],
      ['Session', value(student.session)],
      ['Status', student.status == 1 ? 'Active' : 'Inactive'],
    ];
    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(28),
        build: (_) => [
          _buildHeader('STUDENT PROFILE', schoolName: schoolName),
          pw.SizedBox(height: 18),
          pw.TableHelper.fromTextArray(
            headers: const ['Field', 'Record'],
            data: details,
          ),
          pw.SizedBox(height: 18),
          _profileHistoryTable(
            'Admission History',
            const ['Admission No', 'Session', 'Date', 'Type', 'Status'],
            admissionHistory
                .map(
                  (row) => [
                    value(row['admission_no']),
                    value(row['session']),
                    value(row['admission_date']),
                    value(row['admission_type']),
                    value(row['status']),
                  ],
                )
                .toList(),
          ),
          _profileHistoryTable(
            'Promotion History',
            const ['From Class', 'To Class', 'Date', 'Recorded By'],
            promotionHistory
                .map(
                  (item) => [
                    item.oldClass,
                    item.newClass,
                    item.promotedDate,
                    item.promotedBy,
                  ],
                )
                .toList(),
          ),
          _profileHistoryTable(
            'Family Links',
            const ['Student ID', 'Name', 'Class', 'Status'],
            familyMembers
                .map(
                  (row) => [
                    value(row['student_id'] ?? row['admission_no']),
                    '${value(row['first_name'])} ${value(row['last_name'])}',
                    '${value(row['class_name'])} ${value(row['section'])}',
                    (row['status'] as int? ?? 1) == 1 ? 'Active' : 'Inactive',
                  ],
                )
                .toList(),
          ),
          _profileHistoryTable(
            'Withdrawal History',
            const ['Date', 'Reason', 'Destination School'],
            withdrawalHistory
                .map(
                  (row) => [
                    value(row['withdrawal_date']),
                    value(row['reason']),
                    value(row['destination_school']),
                  ],
                )
                .toList(),
          ),
        ],
      ),
    );
    return _outputPdf(
      pdf,
      _safePdfName('Student_Profile_${student.studentId ?? student.id}'),
      download,
    );
  }

  static pw.Widget _profileHistoryTable(
    String title,
    List<String> headers,
    List<List<String>> rows,
  ) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.SizedBox(height: 14),
        pw.Text(title, style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
        pw.SizedBox(height: 6),
        pw.TableHelper.fromTextArray(
          headers: headers,
          data: rows.isEmpty ? [headers.map((_) => '-').toList()] : rows,
        ),
      ],
    );
  }

  static Future<PdfSaveResult?> generateDmc({
    required StudentModel student,
    required ExamModel exam,
    required List<MarksModel> marks,
    required List<SubjectModel> subjects,
    required String classLabel,
    required String schoolName,
    String? schoolAddress,
    String? schoolPhone,
    String? schoolEmail,
    String? academicSession,
    Uint8List? logoBytes,
    bool download = false,
    ResultModel? result,
  }) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(28),
        build: (pw.Context context) {
          return [
            _buildDmcPage(
              student: student,
              exam: exam,
              marks: marks,
              subjects: subjects,
              classLabel: classLabel,
              schoolName: schoolName,
              schoolAddress: schoolAddress,
              schoolPhone: schoolPhone,
              schoolEmail: schoolEmail,
              academicSession: academicSession,
              logoBytes: logoBytes,
              result: result,
            ),
          ];
        },
      ),
    );

    return _outputPdf(
      pdf,
      _safePdfName(
        'DMC_${student.rollNo}_${student.firstName}_${classLabel}_${exam.examName}',
      ),
      download,
    );
  }

  static Future<PdfSaveResult?> generateBulkDmc({
    required List<StudentModel> students,
    required ExamModel exam,
    required List<MarksModel> allMarks,
    required List<SubjectModel> subjects,
    required List<ResultModel> results,
    required Map<int, String> classLabels,
    required String schoolName,
    String? schoolAddress,
    String? schoolPhone,
    String? schoolEmail,
    String? academicSession,
    Uint8List? logoBytes,
    String? fileNameStem,
    bool download = false,
  }) async {
    final pdf = pw.Document();

    for (var student in students) {
      final studentMarks = allMarks
          .where((m) => m.studentId == student.id)
          .toList();
      final result = results
          .where((r) => r.studentId == student.id)
          .firstOrNull;
      final classLabel = classLabels[student.id] ?? '-';

      pdf.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(28),
          build: (pw.Context context) {
            return [
              _buildDmcPage(
                student: student,
                exam: exam,
                marks: studentMarks,
                subjects: subjects,
                classLabel: classLabel,
                schoolName: schoolName,
                schoolAddress: schoolAddress,
                schoolPhone: schoolPhone,
                schoolEmail: schoolEmail,
                academicSession: academicSession,
                logoBytes: logoBytes,
                result: result,
              ),
            ];
          },
        ),
      );
    }

    return _outputPdf(
      pdf,
      _safePdfName(fileNameStem ?? 'Bulk_DMCs_${exam.examName}'),
      download,
    );
  }

  static pw.Widget _buildDmcPage({
    required StudentModel student,
    required ExamModel exam,
    required List<MarksModel> marks,
    required List<SubjectModel> subjects,
    required String classLabel,
    required String schoolName,
    String? schoolAddress,
    String? schoolPhone,
    String? schoolEmail,
    String? academicSession,
    Uint8List? logoBytes,
    ResultModel? result,
  }) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(14),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(width: 1.2, color: PdfColors.black),
      ),
      child: pw.Padding(
        padding: const pw.EdgeInsets.all(10),
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.stretch,
          children: [
            _buildDmcHeaderImproved(
              schoolName,
              exam.examName,
              logoBytes,
              schoolAddress: schoolAddress,
              schoolPhone: schoolPhone,
              schoolEmail: schoolEmail,
              academicSession: academicSession,
            ),
            pw.SizedBox(height: 14),
            _buildStudentInfoImproved(student, classLabel, result),
            pw.SizedBox(height: 14),
            _buildMarksTableImproved(marks, subjects, result),
            pw.SizedBox(height: 14),
            _buildDmcFooterImproved(result),
          ],
        ),
      ),
    );
  }

  static Future<PdfSaveResult?> generateRollNoSlips({
    required String examName,
    required String className,
    required List<StudentModel> students,
    String? schoolName,
    String? schoolAddress,
    String? schoolPhone,
    Uint8List? logoBytes,
    bool download = false,
  }) async {
    final pdf = pw.Document();

    // Group students 4 per page
    for (var i = 0; i < students.length; i += 4) {
      final chunk = students.sublist(
        i,
        i + 4 > students.length ? students.length : i + 4,
      );
      pdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          build: (pw.Context context) {
            return pw.Column(
              children: chunk.map((student) {
                return pw.Container(
                  margin: const pw.EdgeInsets.only(bottom: 10),
                  padding: const pw.EdgeInsets.all(15),
                  decoration: pw.BoxDecoration(border: pw.Border.all(width: 1)),
                  child: pw.Column(
                    children: [
                      if (logoBytes != null)
                        pw.Container(
                          height: 40,
                          margin: const pw.EdgeInsets.only(bottom: 5),
                          child: pw.Image(pw.MemoryImage(logoBytes)),
                        ),
                      pw.Text(
                        schoolName ?? 'EXAMINATION SLIP',
                        style: pw.TextStyle(
                          fontWeight: pw.FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      if (schoolAddress != null && schoolAddress.isNotEmpty)
                        pw.Text(
                          schoolAddress,
                          style: const pw.TextStyle(fontSize: 8),
                        ),
                      if (schoolPhone != null && schoolPhone.isNotEmpty)
                        pw.Text(
                          "Contact: $schoolPhone",
                          style: const pw.TextStyle(fontSize: 8),
                        ),
                      pw.Text(
                        'EXAMINATION ENTRY SLIP - $examName',
                        style: const pw.TextStyle(fontSize: 10),
                      ),
                      pw.Divider(),
                      pw.Row(
                        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                        children: [
                          pw.Column(
                            crossAxisAlignment: pw.CrossAxisAlignment.start,
                            children: [
                              _infoRow(
                                'Student Name:',
                                student.firstName +
                                    (student.lastName != null
                                        ? ' ${student.lastName}'
                                        : ''),
                              ),
                              _infoRow(
                                'Father Name:',
                                student.fatherName ?? '-',
                              ),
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
                          pw.Text(
                            'Authorized Signature: _________________',
                            style: const pw.TextStyle(fontSize: 8),
                          ),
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

    return _outputPdf(pdf, _safePdfName('RollNoSlips_$className'), download);
  }

  static Future<PdfSaveResult?> generateDateSheet({
    required String examName,
    required String className,
    required List<Map<String, dynamic>> schedule,
    String? schoolName,
    String? schoolAddress,
    String? schoolPhone,
    Uint8List? logoBytes,
    bool download = false,
  }) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              _buildHeader(
                'EXAMINATION DATE SHEET',
                schoolName: schoolName,
                schoolAddress: schoolAddress,
                schoolPhone: schoolPhone,
                logoBytes: logoBytes,
              ),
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
                      pw.Text(
                        'Exam Controller',
                        style: const pw.TextStyle(fontSize: 10),
                      ),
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
                      pw.Text(
                        'Principal Signature',
                        style: const pw.TextStyle(fontSize: 10),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );

    return _outputPdf(
      pdf,
      _safePdfName('DateSheet_${className}_$examName'),
      download,
    );
  }

  static Future<PdfSaveResult?> generateAttendanceSheet({
    required String examName,
    required String subjectName,
    required String className,
    required List<StudentModel> students,
    String? schoolName,
    String? schoolAddress,
    String? schoolPhone,
    Uint8List? logoBytes,
    bool download = false,
  }) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return [
            _buildHeader(
              'EXAM ATTENDANCE SHEET',
              schoolName: schoolName,
              schoolAddress: schoolAddress,
              schoolPhone: schoolPhone,
              logoBytes: logoBytes,
            ),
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
              headers: [
                'Roll No',
                'Student Name',
                'Father Name',
                'Student Signature',
                'Status',
              ],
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

    return _outputPdf(
      pdf,
      _safePdfName('AttendanceSheet_${className}_$subjectName'),
      download,
    );
  }

  static Future<PdfSaveResult?> generateBlankAwardList({
    required String examName,
    required String subjectName,
    required String className,
    required List<StudentModel> students,
    String? schoolName,
    String? schoolAddress,
    String? schoolPhone,
    Uint8List? logoBytes,
    bool download = false,
  }) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return [
            _buildHeader(
              'BLANK AWARD LIST',
              schoolName: schoolName,
              schoolAddress: schoolAddress,
              schoolPhone: schoolPhone,
              logoBytes: logoBytes,
            ),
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
              headers: [
                'Roll No',
                'Student Name',
                'Marks Obtained',
                'Marks in Words',
                'Remarks',
              ],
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
                    pw.Text(
                      'Teacher Signature',
                      style: const pw.TextStyle(fontSize: 10),
                    ),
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
                    pw.Text(
                      'Controller Signature',
                      style: const pw.TextStyle(fontSize: 10),
                    ),
                  ],
                ),
              ],
            ),
          ];
        },
      ),
    );

    return _outputPdf(
      pdf,
      _safePdfName('BlankAwardList_${className}_$subjectName'),
      download,
    );
  }

  static Future<PdfSaveResult?> generateTimetable({
    required String className,
    required List<Map<String, String>> entries,
    String? schoolName,
    String? schoolAddress,
    String? schoolPhone,
    Uint8List? logoBytes,
    bool download = false,
  }) async {
    final pdf = pw.Document();
    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (_) => [
          _buildHeader(
            'CLASS TIMETABLE',
            schoolName: schoolName,
            schoolAddress: schoolAddress,
            schoolPhone: schoolPhone,
            logoBytes: logoBytes,
          ),
          pw.SizedBox(height: 12),
          pw.Text('Class: $className'),
          pw.SizedBox(height: 12),
          pw.TableHelper.fromTextArray(
            headers: const ['Day', 'Time', 'Subject', 'Teacher', 'Room'],
            data: entries
                .map(
                  (entry) => [
                    entry['day'],
                    entry['time'],
                    entry['subject'],
                    entry['teacher'],
                    entry['room'],
                  ],
                )
                .toList(),
          ),
        ],
      ),
    );
    return _outputPdf(pdf, _safePdfName('Timetable_$className'), download);
  }

  static Future<PdfSaveResult?> generateDashboardSummary({
    required Map<String, String> statistics,
    String? schoolName,
    String? schoolAddress,
    String? schoolPhone,
    Uint8List? logoBytes,
    bool download = true,
  }) async {
    final pdf = pw.Document();
    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (_) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            _buildHeader(
              'DASHBOARD SUMMARY',
              schoolName: schoolName,
              schoolAddress: schoolAddress,
              schoolPhone: schoolPhone,
              logoBytes: logoBytes,
            ),
            pw.SizedBox(height: 24),
            pw.TableHelper.fromTextArray(
              headers: const ['Metric', 'Value'],
              data: statistics.entries
                  .map((entry) => [entry.key, entry.value])
                  .toList(),
            ),
          ],
        ),
      ),
    );
    return _outputPdf(
      pdf,
      _safePdfName('Dashboard_Summary_${_timestamp()}'),
      download,
    );
  }

  static Future<PdfSaveResult?> _outputPdf(
    pw.Document pdf,
    String fileName,
    bool download,
  ) async {
    final bytes = await pdf.save();
    if (download) {
      return PdfOutputService.previewThenDownload(bytes, fileName);
    }
    await PdfOutputService.preview(bytes, fileName);
    return null;
  }

  static String _timestamp() {
    final now = DateTime.now();
    String two(int value) => value.toString().padLeft(2, '0');
    return '${now.year}${two(now.month)}${two(now.day)}_${two(now.hour)}${two(now.minute)}';
  }

  static String _safePdfName(String rawName) {
    final safe = rawName
        .replaceAll(RegExp(r'[\\/:*?"<>|]+'), '_')
        .replaceAll(RegExp(r'\s+'), '_')
        .replaceAll(RegExp(r'_+'), '_')
        .trim();
    return safe.endsWith('.pdf') ? safe : '$safe.pdf';
  }

  static pw.Widget _buildHeader(
    String title, {
    String? schoolName,
    String? schoolAddress,
    String? schoolPhone,
    Uint8List? logoBytes,
  }) {
    return pw.Center(
      child: pw.Column(
        children: [
          if (logoBytes != null)
            pw.Container(
              height: 50,
              margin: const pw.EdgeInsets.only(bottom: 10),
              child: pw.Image(pw.MemoryImage(logoBytes)),
            ),
          pw.Text(
            schoolName ?? 'EXAMINATION DEPARTMENT',
            textAlign: pw.TextAlign.center,
            style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold),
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
          pw.Text(
            title.toUpperCase(),
            textAlign: pw.TextAlign.center,
            style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold),
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildDmcHeaderImproved(
    String schoolName,
    String examName,
    Uint8List? logoBytes, {
    String? schoolAddress,
    String? schoolPhone,
    String? schoolEmail,
    String? academicSession,
  }) {
    return pw.Column(
      children: [
        if (logoBytes != null)
          pw.Container(height: 48, child: pw.Image(pw.MemoryImage(logoBytes))),
        pw.SizedBox(height: 6),
        pw.Text(
          schoolName.toUpperCase(),
          textAlign: pw.TextAlign.center,
          style: pw.TextStyle(
            fontSize: 19,
            fontWeight: pw.FontWeight.bold,
            color: PdfColors.indigo900,
          ),
        ),
        if (schoolAddress != null && schoolAddress.isNotEmpty)
          pw.Text(
            schoolAddress,
            textAlign: pw.TextAlign.center,
            style: const pw.TextStyle(fontSize: 10),
          ),
        if ((schoolPhone != null && schoolPhone.isNotEmpty) ||
            (schoolEmail != null && schoolEmail.isNotEmpty))
          pw.Text(
            [
              if (schoolPhone != null && schoolPhone.isNotEmpty)
                'Phone: $schoolPhone',
              if (schoolEmail != null && schoolEmail.isNotEmpty)
                'Email: $schoolEmail',
            ].join('  |  '),
            textAlign: pw.TextAlign.center,
            style: const pw.TextStyle(fontSize: 10),
          ),
        if (academicSession != null && academicSession.isNotEmpty)
          pw.Text(
            'Academic Session: $academicSession',
            textAlign: pw.TextAlign.center,
            style: const pw.TextStyle(fontSize: 10),
          ),
        pw.SizedBox(height: 6),
        pw.Text(
          'DETAILED MARKS CERTIFICATE',
          style: pw.TextStyle(
            fontSize: 13,
            fontWeight: pw.FontWeight.bold,
            letterSpacing: 2,
          ),
        ),
        pw.Text(
          examName,
          style: pw.TextStyle(fontSize: 12, fontStyle: pw.FontStyle.italic),
        ),
        pw.Container(
          height: 1,
          width: 200,
          color: PdfColors.indigo900,
          margin: const pw.EdgeInsets.only(top: 5),
        ),
      ],
    );
  }

  static pw.Widget _buildStudentInfoImproved(
    StudentModel student,
    String classLabel,
    ResultModel? result,
  ) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(8),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey500, width: 0.5),
      ),
      child: pw.Column(
        children: [
          pw.Row(
            children: [
              pw.Expanded(
                child: _infoText(
                  'Student Name',
                  '${student.firstName} ${student.lastName ?? ""}'.trim(),
                ),
              ),
              pw.Expanded(
                child: _infoText('Father Name', student.fatherName ?? '-'),
              ),
            ],
          ),
          pw.SizedBox(height: 6),
          pw.Row(
            children: [
              pw.Expanded(
                child: _infoText('Roll Number', student.rollNo ?? '-'),
              ),
              pw.Expanded(
                child: _infoText('Admission No', student.admissionNo ?? '-'),
              ),
              pw.Expanded(child: _infoText('Class / Section', classLabel)),
            ],
          ),
        ],
      ),
    );
  }

  static pw.Widget _infoText(String label, String value) {
    return pw.RichText(
      text: pw.TextSpan(
        children: [
          pw.TextSpan(
            text: '$label: ',
            style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold),
          ),
          pw.TextSpan(text: value, style: const pw.TextStyle(fontSize: 9)),
        ],
      ),
    );
  }

  static pw.Widget _infoRow(String label, String value) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 4),
      child: pw.Row(
        mainAxisSize: pw.MainAxisSize.min,
        children: [
          pw.Text(
            label,
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10),
          ),
          pw.SizedBox(width: 5),
          pw.Text(value, style: const pw.TextStyle(fontSize: 10)),
          pw.SizedBox(width: 10),
          pw.Expanded(child: pw.Container(height: 0.5, color: PdfColors.grey)),
        ],
      ),
    );
  }

  static pw.Widget _buildMarksTableImproved(
    List<MarksModel> marks,
    List<SubjectModel> subjects,
    ResultModel? result,
  ) {
    final relevantSubjects = subjects.where((subject) {
      if (subject.id == null) return false;
      return marks.any((mark) => mark.subjectId == subject.id) ||
          subject.classId == result?.classId;
    }).toList()..sort((a, b) => a.subjectName.compareTo(b.subjectName));

    final subjectsForRows = relevantSubjects.isNotEmpty
        ? relevantSubjects
        : subjects.where((subject) => subject.id != null).toList();

    return pw.TableHelper.fromTextArray(
      context: null,
      headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 8),
      cellStyle: const pw.TextStyle(fontSize: 8),
      headerDecoration: const pw.BoxDecoration(color: PdfColors.grey100),
      headers: [
        'S.No',
        'Subject',
        'Obtained',
        'Total',
        '%',
        'Grade',
        'Status',
        'Remarks',
      ],
      data: [
        ...List.generate(subjectsForRows.length, (index) {
          final subject = subjectsForRows[index];
          final m = marks
              .where((mark) => mark.subjectId == subject.id)
              .firstOrNull;
          final total = m?.totalMarks ?? subject.totalMarks?.toDouble() ?? 0;
          final obtained = m?.obtainedMarks;
          final percentage = m != null && total > 0
              ? (m.obtainedMarks / total) * 100
              : null;
          final status = _subjectStatus(m);
          return [
            '${index + 1}',
            subject.subjectName.toUpperCase(),
            obtained == null ? '-' : obtained.toStringAsFixed(1),
            total <= 0 ? '-' : total.toStringAsFixed(1),
            percentage == null ? '-' : percentage.toStringAsFixed(1),
            m?.grade ?? '-',
            status,
            m?.remarks ?? 'Missing marks',
          ];
        }),
        [
          '',
          'TOTAL',
          result?.totalObtained.toStringAsFixed(1) ?? '0',
          result?.totalMarks.toStringAsFixed(1) ?? '0',
          result?.percentage.toStringAsFixed(1) ?? '0',
          result?.grade ?? '-',
          result?.resultStatus ?? '-',
          '',
        ],
      ],
      columnWidths: {
        0: const pw.FixedColumnWidth(28),
        1: const pw.FlexColumnWidth(2.4),
        2: const pw.FlexColumnWidth(1),
        3: const pw.FlexColumnWidth(1),
        4: const pw.FlexColumnWidth(0.8),
        5: const pw.FlexColumnWidth(0.9),
        6: const pw.FlexColumnWidth(1),
        7: const pw.FlexColumnWidth(1.7),
      },
    );
  }

  static String _subjectStatus(MarksModel? mark) {
    if (mark == null) return 'Missing';
    final remarks = (mark.remarks ?? '').toLowerCase();
    if (remarks == 'absent') return 'Absent';
    if (remarks.contains('fail')) return 'Fail';
    return 'Pass';
  }

  static pw.Widget _buildDmcFooterImproved(ResultModel? result) {
    return pw.Column(
      children: [
        pw.Container(
          padding: const pw.EdgeInsets.all(8),
          decoration: pw.BoxDecoration(
            color: PdfColors.grey100,
            border: pw.Border.all(color: PdfColors.grey500, width: 0.5),
          ),
          child: pw.Column(
            children: [
              pw.Row(
                children: [
                  pw.Expanded(
                    child: _infoText(
                      'Total Obtained',
                      result?.totalObtained.toStringAsFixed(1) ?? '0',
                    ),
                  ),
                  pw.Expanded(
                    child: _infoText(
                      'Total Maximum',
                      result?.totalMarks.toStringAsFixed(1) ?? '0',
                    ),
                  ),
                  pw.Expanded(
                    child: _infoText(
                      'Overall %',
                      '${result?.percentage.toStringAsFixed(1) ?? "0"}%',
                    ),
                  ),
                ],
              ),
              pw.SizedBox(height: 6),
              pw.Row(
                children: [
                  pw.Expanded(
                    child: _infoText(
                      'GPA',
                      result?.gpa?.toStringAsFixed(2) ?? '-',
                    ),
                  ),
                  pw.Expanded(child: _infoText('Grade', result?.grade ?? '-')),
                  pw.Expanded(
                    child: _infoText(
                      'Class Rank',
                      result?.rank?.toString() ?? '-',
                    ),
                  ),
                ],
              ),
              pw.SizedBox(height: 6),
              pw.Row(
                children: [
                  pw.Expanded(
                    child: _infoText(
                      'Section Rank',
                      result?.position?.toString() ??
                          result?.rank?.toString() ??
                          '-',
                    ),
                  ),
                  pw.Expanded(
                    child: _infoText(
                      'Position',
                      result?.position?.toString() ??
                          result?.rank?.toString() ??
                          '-',
                    ),
                  ),
                  pw.Expanded(
                    child: _infoText(
                      'Result Status',
                      result?.resultStatus ?? '-',
                    ),
                  ),
                ],
              ),
              pw.SizedBox(height: 6),
              pw.Row(
                children: [
                  pw.Expanded(
                    child: _infoText('Teacher Remarks', result?.remarks ?? '-'),
                  ),
                  pw.Expanded(
                    child: _infoText(
                      'Principal Remarks',
                      result?.resultStatus == 'Pass'
                          ? 'Promoted / Passed'
                          : 'Needs improvement',
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        pw.SizedBox(height: 34),
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            _signatureLine('Class Teacher'),
            _signatureLine('Controller of Exams'),
            _signatureLine('Principal'),
          ],
        ),
      ],
    );
  }

  static pw.Widget _signatureLine(String label) {
    return pw.Column(
      children: [
        pw.Container(width: 120, height: 0.5, color: PdfColors.black),
        pw.SizedBox(height: 5),
        pw.Text(
          label,
          style: pw.TextStyle(fontSize: 10, fontStyle: pw.FontStyle.italic),
        ),
      ],
    );
  }
}
