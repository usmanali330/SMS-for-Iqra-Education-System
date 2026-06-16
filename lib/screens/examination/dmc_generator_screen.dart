import '../../repositories/student_repository.dart';
import '../../repositories/marks_repository.dart';
import 'dart:math' as math;
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/student_model.dart';
import '../../models/exam_model.dart';
import '../../models/marks_model.dart';
import '../../models/result_model.dart';
import '../../providers/exam_provider.dart';
import '../../providers/student_provider.dart';
import '../../providers/subject_provider.dart';
import '../../providers/providers.dart';
import '../../services/pdf_service.dart';
import '../../utils/utils.dart';
import '../../widgets/widgets.dart';
import '../../themes/app_colors.dart';
import '../../themes/app_theme.dart';

class DmcGeneratorScreen extends StatefulWidget {
  const DmcGeneratorScreen({super.key});

  @override
  State<DmcGeneratorScreen> createState() => _DmcGeneratorScreenState();
}

class _DmcGeneratorScreenState extends State<DmcGeneratorScreen> {
  final TextEditingController _studentSearchController = TextEditingController();
  int? _selectedExamId;
  int? _selectedClassId;
  StudentModel? _selectedStudent;
  bool _isSearching = false;
  bool _isGeneratingBulk = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ExamProvider>().fetchExams();
      context.read<SchoolSettingsProvider>().loadSettings();
      context.read<SubjectProvider>().fetchAllSubjects();
      context.read<StudentProvider>().fetchSummary(); // To load classes
    });
  }

  Future<void> _searchStudent() async {
    final query = _studentSearchController.text.trim();
    if (query.isEmpty) return;

    setState(() => _isSearching = true);
    try {
      final studentProvider = context.read<StudentProvider>();
      // Search in DB if not found in current list
      await studentProvider.fetchStudents(query: query, refresh: true);
      
      if (studentProvider.students.isNotEmpty) {
        setState(() => _selectedStudent = studentProvider.students.first);
        if (_selectedExamId != null) {
          await _loadData(_selectedStudent!.id!, _selectedExamId!);
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Student not found')),
        );
      }
    } finally {
      setState(() => _isSearching = false);
    }
  }

  Future<void> _loadData(int studentId, int examId) async {
    final examProvider = context.read<ExamProvider>();
    await examProvider.fetchMarks(examId, studentId);
    await examProvider.fetchResultsByExam(examId);
  }

  @override
  Widget build(BuildContext context) {
    final examProvider = context.watch<ExamProvider>();
    final marks = examProvider.marks;
    final exams = examProvider.exams;
    
    ResultModel? result;
    if (_selectedStudent != null && _selectedExamId != null) {
       result = examProvider.results.where((r) => 
        r.studentId == _selectedStudent!.id && r.examId == _selectedExamId
      ).firstOrNull;
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('DMC Generator'),
        actions: [
          if (_selectedStudent != null && _selectedExamId != null)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: IconButton.filled(
                icon: const Icon(Icons.download),
                onPressed: () {
                   final exam = exams.firstWhere((e) => e.id == _selectedExamId);
                   final subjects = context.read<SubjectProvider>().subjects;
                   final studentProvider = context.read<StudentProvider>();
                   final classLabel = studentProvider.classLabel(_selectedStudent!);
                   final settings = context.read<SchoolSettingsProvider>();
                   PdfService.generateDmc(
                     student: _selectedStudent!,
                     exam: exam,
                     marks: marks,
                     subjects: subjects,
                     result: result,
                     classLabel: classLabel,
                     schoolName: settings.schoolName,
                     logoBytes: settings.schoolLogoBytes,
                   );
                },
                tooltip: 'Download PDF',
              ),
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const ModuleHeader(
              title: 'DMC Generator',
              subtitle: 'Generate student result cards and DMCs',
            ),
            const SizedBox(height: AppSpacing.xl),
            _buildSearchSection(exams),
            const SizedBox(height: AppSpacing.lg),
            if (_selectedStudent != null && _selectedExamId != null)
              _buildPreviewSection(marks, result, exams.firstWhere((e) => e.id == _selectedExamId))
            else
              const EmptyState(
                icon: Icons.person_search,
                title: 'No Student Selected',
                message: 'Search for a student and select an exam to preview DMC',
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchSection(List<ExamModel> exams) {
    final bool isMobile = ResponsiveSize.isMobile(context);
    final studentProvider = context.watch<StudentProvider>();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          children: [
            Wrap(
              spacing: AppSpacing.md,
              runSpacing: AppSpacing.md,
              crossAxisAlignment: WrapCrossAlignment.end,
              children: [
                SizedBox(
                  width: isMobile ? double.infinity : 300,
                  child: CustomTextField(
                    controller: _studentSearchController,
                    label: 'Student Name or Roll No',
                    prefixIcon: Icons.person_search,
                    onSubmitted: (_) => _searchStudent(),
                  ),
                ),
                SizedBox(
                  width: isMobile ? double.infinity : 200,
                  child: CustomDropdown<int?>(
                    label: 'Exam',
                    value: _selectedExamId,
                    items: exams.map((e) => e.id).toList(),
                    itemLabelBuilder: (id) => exams.firstWhere((e) => e.id == id).examName,
                    onChanged: (v) {
                      setState(() => _selectedExamId = v);
                      if (_selectedStudent != null && v != null) {
                        _loadData(_selectedStudent!.id!, v);
                      }
                    },
                  ),
                ),
                PrimaryButton(
                  label: 'Search',
                  onPressed: _isSearching ? () {} : () => _searchStudent(),
                  icon: _isSearching ? null : Icons.search,
                  isLoading: _isSearching,
                  width: isMobile ? double.infinity : null,
                ),
              ],
            ),
            const Divider(height: 32),
            Row(
              children: [
                Expanded(
                  child: CustomDropdown<int?>(
                    label: 'Select Class for Bulk DMC',
                    value: _selectedClassId,
                    items: studentProvider.classes.map((c) => c.id).toList(),
                    itemLabelBuilder: (id) {
                      final c = studentProvider.classes.firstWhere((c) => c.id == id);
                      return c.section != null && c.section!.isNotEmpty 
                          ? '${c.className} (${c.section})' 
                          : c.className;
                    },
                    onChanged: (v) => setState(() => _selectedClassId = v),
                  ),
                ),
                const SizedBox(width: 16),
                Padding(
                  padding: const EdgeInsets.only(top: 24),
                  child: PrimaryButton(
                    label: 'Generate Bulk DMC',
                    onPressed: (_selectedClassId != null && _selectedExamId != null && !_isGeneratingBulk)
                        ? _generateBulkDmc
                        : null,
                    icon: Icons.copy_all,
                    isLoading: _isGeneratingBulk,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _generateBulkDmc() async {
    if (_selectedClassId == null || _selectedExamId == null) return;

    setState(() => _isGeneratingBulk = true);
    try {
      final examProvider = context.read<ExamProvider>();
      final studentProvider = context.read<StudentProvider>();
      final subjectProvider = context.read<SubjectProvider>();
      final settingsProvider = context.read<SchoolSettingsProvider>();

      // 1. Fetch all students of the class
      final students = await StudentRepository().getStudentsByClass(_selectedClassId!, limit: 1000);
      if (students.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('No students found in this class')),
          );
        }
        return;
      }

      // 2. Fetch all marks for this class and exam
      final allMarks = await MarksRepository().getMarksByExamAndClass(_selectedExamId!, _selectedClassId!);
      
      // 3. Fetch results for this exam
      await examProvider.fetchResultsByExam(_selectedExamId!);
      final results = examProvider.results;

      // 4. Get subjects
      if (subjectProvider.subjects.isEmpty) {
        await subjectProvider.fetchAllSubjects();
      }

      // 5. Build class labels map
      Map<int, String> classLabels = {};
      for (var s in students) {
        if (s.id != null) {
          classLabels[s.id!] = studentProvider.classLabel(s);
        }
      }

      final exam = examProvider.exams.firstWhere((e) => e.id == _selectedExamId);

      await PdfService.generateBulkDmc(
        students: students,
        exam: exam,
        allMarks: allMarks,
        subjects: subjectProvider.subjects,
        results: results,
        classLabels: classLabels,
        schoolName: settingsProvider.schoolName,
        logoBytes: settingsProvider.schoolLogoBytes,
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error generating bulk DMCs: $e')),
        );
      }
    } finally {
      setState(() => _isGeneratingBulk = false);
    }
  }

  Widget _buildPreviewSection(List<MarksModel> marks, ResultModel? result, ExamModel exam) {
    final bool isMobile = ResponsiveSize.isMobile(context);
    final subjects = context.watch<SubjectProvider>().subjects;
    final settings = context.watch<SchoolSettingsProvider>();

    // A4 Landscape aspect ratio is 1.414.
    // Width 1100 => Height ~778
    const double a4Width = 1122; // 297mm at 96dpi approx
    const double a4Height = 794; // 210mm at 96dpi approx

    return Column(
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Container(
            width: a4Width,
            height: a4Height,
            margin: const EdgeInsets.symmetric(vertical: 20),
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: Colors.grey.shade300),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 15,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: CustomPaint(
              painter: CertificateBorderPainter(),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 30),
                child: Column(
                  children: [
                    _buildDmcHeader(exam.examName, settings.schoolName, settings.schoolLogoBytes),
                    const SizedBox(height: 30),
                    _buildStudentInfo(result),
                    const SizedBox(height: 30),
                    _buildMarksGrid(marks, subjects, result),
                    const Spacer(),
                    _buildDmcFooter(result, settings.academicSession),
                  ],
                ),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.md,
            alignment: WrapAlignment.center,
            children: [
            PrimaryButton(
                label: 'Print DMC',
                onPressed: () {
                  final classLabel = context.read<StudentProvider>().classLabel(_selectedStudent!);
                  final settings = context.read<SchoolSettingsProvider>();
                  PdfService.generateDmc(
                    student: _selectedStudent!,
                    exam: exam,
                    marks: marks,
                    subjects: subjects,
                    result: result,
                    classLabel: classLabel,
                    schoolName: settings.schoolName,
                    logoBytes: settings.schoolLogoBytes,
                  );
                },
                icon: Icons.print,
                width: isMobile ? double.infinity : null,
              ),
              SizedBox(
                width: isMobile ? double.infinity : null,
                child: OutlinedButton.icon(
                  onPressed: () {
                    final classLabel = context.read<StudentProvider>().classLabel(_selectedStudent!);
                    final settings = context.read<SchoolSettingsProvider>();
                    PdfService.generateDmc(
                      student: _selectedStudent!,
                      exam: exam,
                      marks: marks,
                      subjects: subjects,
                      result: result,
                      classLabel: classLabel,
                      schoolName: settings.schoolName,
                      logoBytes: settings.schoolLogoBytes,
                    );
                  },
                  icon: const Icon(Icons.download),
                  label: const Text('Save PDF'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }


  Widget _buildDmcHeader(String examName, String schoolName, Uint8List? logoBytes) {
    return Column(
      children: [
        if (logoBytes != null)
           Padding(
             padding: const EdgeInsets.only(bottom: 10),
             child: Image.memory(logoBytes, height: 80),
           ),
        SizedBox(
          height: 100,
          width: double.infinity,
          child: CustomPaint(
            painter: ArchedTextPainter(
              text: schoolName.toUpperCase(),
              radius: 400,
              textStyle: const TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.w900,
                color: Color(0xFF1E293B),
                letterSpacing: 8,
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          examName,
          style: TextStyle(
            fontSize: 24,
            fontStyle: FontStyle.italic,
            fontWeight: FontWeight.w500,
            color: Colors.black.withValues(alpha: 0.8),
          ),
        ),
        const SizedBox(height: 5),
        Container(
          height: 2,
          width: 200,
          color: Colors.indigo.shade900,
        ),
      ],
    );
  }

  Widget _buildStudentInfo(ResultModel? result) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                children: [
                  _buildInfoItem('Name:', '${_selectedStudent?.firstName} ${_selectedStudent?.lastName ?? ""}', underline: true),
                  const SizedBox(height: 15),
                  _buildInfoItem('Roll no:', _selectedStudent?.rollNo ?? '-', underline: true),
                ],
              ),
            ),
            const SizedBox(width: 40),
            Expanded(
              child: Column(
                children: [
                  _buildInfoItem('Father name:', _selectedStudent?.fatherName ?? '-', underline: true),
                  const SizedBox(height: 15),
                  _buildInfoItem('Class:', Provider.of<StudentProvider>(context, listen: false).classLabel(_selectedStudent!), underline: true),
                ],
              ),
            ),
            const SizedBox(width: 40),
            Expanded(
              child: Column(
                children: [
                  _buildInfoItem('Percentage:', '${result?.percentage.toStringAsFixed(0) ?? "0"}', underline: true),
                  const SizedBox(height: 15),
                  _buildInfoItem('Position:', result?.rank?.toString() ?? '-', underline: true),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildInfoItem(String label, String value, {bool underline = false}) {
    return Row(
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
        ),
        const SizedBox(width: 4),
        Expanded(
          child: Container(
            decoration: underline ? const BoxDecoration(
              border: Border(bottom: BorderSide(color: Colors.black87, width: 0.5)),
            ) : null,
            child: Row(
              children: [
                const Text(' ', style: TextStyle(fontSize: 14)),
                Expanded(
                  child: Text(
                    value,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMarksGrid(List<MarksModel> marks, List subjects, ResultModel? result) {
    return Table(
      columnWidths: const {
        0: FixedColumnWidth(80),
        1: FlexColumnWidth(4),
        2: FlexColumnWidth(2),
        3: FlexColumnWidth(2),
      },
      border: TableBorder.all(color: Colors.grey.shade300, width: 0.5),
      children: [
        TableRow(
          decoration: BoxDecoration(color: Colors.indigo.withValues(alpha: 0.05)),
          children: [
            _buildCell('S.NO', isHeader: true),
            _buildCell('SUBJECTS', isHeader: true, align: TextAlign.left),
            _buildCell('TOTAL MARKS', isHeader: true),
            _buildCell('OBTAINED MARKS', isHeader: true),
          ],
        ),
        ...List.generate(marks.length, (index) {
          final m = marks[index];
          final subject = subjects.where((s) => s.id == m.subjectId).firstOrNull;
          return TableRow(
            children: [
              _buildCell('${index + 1}'),
              _buildCell(subject?.subjectName.toUpperCase() ?? 'UNKNOWN', align: TextAlign.left),
              _buildCell(m.totalMarks.toStringAsFixed(0)),
              _buildCell(m.obtainedMarks.toStringAsFixed(0)),
            ],
          );
        }),
        TableRow(
          decoration: BoxDecoration(color: Colors.indigo.withValues(alpha: 0.05)),
          children: [
            const SizedBox.shrink(),
            _buildCell('TOTAL', isHeader: true, align: TextAlign.center),
            _buildCell(result?.totalMarks.toStringAsFixed(0) ?? '0', isHeader: true),
            _buildCell(result?.totalObtained.toStringAsFixed(0) ?? '0', isHeader: true),
          ],
        ),
      ],
    );
  }

  Widget _buildCell(String text, {bool isHeader = false, TextAlign align = TextAlign.center}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
      child: Text(
        text,
        textAlign: align,
        style: TextStyle(
          fontSize: 13,
          fontWeight: isHeader ? FontWeight.bold : FontWeight.w500,
          color: const Color(0xFF334155),
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _buildDmcFooter(ResultModel? result, String session) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildFooterInfo('Grade:', result?.grade ?? '-'),
            const SizedBox(width: 40),
            _buildFooterInfo('Session:', session),
            const SizedBox(width: 40),
            _buildFooterInfo('Result Status:', result?.resultStatus ?? 'N/A'),
          ],
        ),
        const SizedBox(height: 30),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              children: [
                Container(width: 150, height: 1, color: Colors.black),
                const Text('Class Teacher Signature', style: TextStyle(fontSize: 12, fontStyle: FontStyle.italic)),
              ],
            ),
            Column(
              children: [
                Container(width: 150, height: 1, color: Colors.black),
                const Text('Controller of Examination', style: TextStyle(fontSize: 12, fontStyle: FontStyle.italic)),
              ],
            ),
            Column(
              children: [
                Container(width: 150, height: 1, color: Colors.black),
                const Text('Principal Signature', style: TextStyle(fontSize: 12, fontStyle: FontStyle.italic)),
              ],
            ),
          ],
        ),
        const SizedBox(height: 10),
      ],
    );
  }

  Widget _buildFooterInfo(String label, String value) {
    return Row(
      children: [
        Text('$label ', style: const TextStyle(fontSize: 13)),
        Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
      ],
    );
  }
}

class CertificateBorderPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final dotPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.8)
      ..strokeWidth = 2
      ..style = PaintingStyle.fill;

    const double spacing = 18.0;
    const double dotRadius = 1.8;

    // Outer dots frame
    for (double x = 10; x <= size.width - 10; x += spacing) {
      canvas.drawCircle(Offset(x, 10), dotRadius, dotPaint);
      canvas.drawCircle(Offset(x, size.height - 10), dotRadius, dotPaint);
    }
    for (double y = 10; y <= size.height - 10; y += spacing) {
      canvas.drawCircle(Offset(10, y), dotRadius, dotPaint);
      canvas.drawCircle(Offset(size.width - 10, y), dotRadius, dotPaint);
    }

    // Inner thin border
    final linePaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.5;

    canvas.drawRect(
      Rect.fromLTWH(25, 25, size.width - 50, size.height - 50),
      linePaint,
    );

    // Centered extra dots at top and bottom
    for (double x = size.width / 2 - 100; x <= size.width / 2 + 100; x += spacing) {
      canvas.drawCircle(Offset(x, 35), dotRadius * 0.8, dotPaint);
      canvas.drawCircle(Offset(x, size.height - 35), dotRadius * 0.8, dotPaint);
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}

class ArchedTextPainter extends CustomPainter {
  final String text;
  final double radius;
  final TextStyle textStyle;

  ArchedTextPainter({
    required this.text,
    this.radius = 400,
    this.textStyle = const TextStyle(
      color: Colors.black,
      fontSize: 24,
      fontWeight: FontWeight.bold,
    ),
  });

  @override
  void paint(Canvas canvas, Size size) {
    canvas.translate(size.width / 2, radius + 20);
    
    // Calculate arc length to fit text
    const double totalAngle = 1.0; // radians (~57 degrees)
    double startAngle = -3.14159 / 2 - totalAngle / 2;
    double stepAngle = totalAngle / (text.length - 1);

    for (int i = 0; i < text.length; i++) {
      double angle = startAngle + (i * stepAngle);
      double x = radius * math.cos(angle);
      double y = radius * math.sin(angle);

      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(angle + 3.14159 / 2);
      
      final textPainter = TextPainter(
        text: TextSpan(text: text[i], style: textStyle),
        textDirection: TextDirection.ltr,
      )..layout();
      
      textPainter.paint(canvas, Offset(-textPainter.width / 2, -textPainter.height / 2));
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}

