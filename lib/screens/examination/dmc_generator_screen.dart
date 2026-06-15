import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/student_model.dart';
import '../../models/exam_model.dart';
import '../../models/marks_model.dart';
import '../../models/result_model.dart';
import '../../providers/exam_provider.dart';
import '../../providers/student_provider.dart';
import '../../providers/subject_provider.dart';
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
  StudentModel? _selectedStudent;
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ExamProvider>().fetchExams();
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
                   final classLabel = context.read<StudentProvider>().classLabel(_selectedStudent!);
                   PdfService.generateDmc(
                     student: _selectedStudent!,
                     exam: exam,
                     marks: marks,
                     subjects: subjects,
                     result: result,
                     classLabel: classLabel,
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

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Wrap(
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
      ),
    );
  }

  Widget _buildPreviewSection(List<MarksModel> marks, ResultModel? result, ExamModel exam) {
    final bool isMobile = ResponsiveSize.isMobile(context);
    final subjects = context.watch<SubjectProvider>().subjects;

    return Column(
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Container(
            width: isMobile ? 900 : 1100, // Changed from minWidth to fixed width to bound FlexColumnWidth
            margin: const EdgeInsets.symmetric(vertical: 20),
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: Colors.grey.shade300),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 15,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: CustomPaint(
              painter: CertificateBorderPainter(),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 60, vertical: 40),
                child: Column(
                  children: [
                    _buildDmcHeader(exam.examName),
                    const SizedBox(height: 40),
                    _buildStudentInfo(result),
                    const SizedBox(height: 30),
                    _buildMarksGrid(marks, subjects, result),
                    const SizedBox(height: 30),
                    _buildDmcFooter(result),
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
                  PdfService.generateDmc(
                    student: _selectedStudent!,
                    exam: exam,
                    marks: marks,
                    subjects: subjects,
                    result: result,
                    classLabel: classLabel,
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
                    PdfService.generateDmc(
                      student: _selectedStudent!,
                      exam: exam,
                      marks: marks,
                      subjects: subjects,
                      result: result,
                      classLabel: classLabel,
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


  Widget _buildDmcHeader(String examName) {
    return Column(
      children: [
        const Text(
          '* * * * * * * * * * * * * * * * * * * * * * * * *',
          style: TextStyle(letterSpacing: 8, fontWeight: FontWeight.bold, fontSize: 12),
        ),
        const SizedBox(height: 30),
        Text(
          'SCHOOL NAME',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            fontFamily: 'Serif',
            letterSpacing: 1.5,
            color: Colors.black.withValues(alpha: 0.8),
          ),
        ),
        const SizedBox(height: 40),
        const Text(
          'SCHOOL NAME',
          style: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.w900,
            color: Color(0xFF2C3E50),
            letterSpacing: 1.5,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          examName,
          style: const TextStyle(
            fontSize: 26,
            fontStyle: FontStyle.italic,
            fontWeight: FontWeight.w400,
            color: Colors.black87,
          ),
        ),
      ],
    );
  }

  Widget _buildStudentInfo(ResultModel? result) {
    return Column(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildInfoItem('Name:', '${_selectedStudent?.firstName} ${_selectedStudent?.lastName ?? ""}', flex: 2),
            _buildInfoItem('Father name:', _selectedStudent?.fatherName ?? '-', flex: 2),
            _buildInfoItem('Percentage:', '${result?.percentage.toStringAsFixed(0) ?? "0"}', underline: true, flex: 1),
          ],
        ),
        const SizedBox(height: 20),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildInfoItem('Roll no:', _selectedStudent?.rollNo ?? '-', flex: 2),
            _buildInfoItem('Class:', Provider.of<StudentProvider>(context, listen: false).classLabel(_selectedStudent!), flex: 2),
            _buildInfoItem('Position:', result?.rank?.toString() ?? '-', underline: true, flex: 1),
          ],
        ),
      ],
    );
  }

  Widget _buildInfoItem(String label, String value, {bool underline = false, int flex = 1}) {
    return Expanded(
      flex: flex,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w400),
          ),
          const SizedBox(width: 4),
          Text(
            ' $value ',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              decoration: underline ? TextDecoration.underline : TextDecoration.none,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMarksGrid(List<MarksModel> marks, List subjects, ResultModel? result) {
    if (marks.isEmpty) return const SizedBox(height: 100, child: Center(child: Text('No marks recorded for this student')));

    return Table(
      columnWidths: const {
        0: FixedColumnWidth(60),
        1: FlexColumnWidth(3), // Giving explicit ratios
        2: FlexColumnWidth(1),
        3: FlexColumnWidth(1),
      },
      border: TableBorder.all(color: Colors.grey.shade200),
      children: [
        TableRow(
          decoration: const BoxDecoration(color: Color(0xFFF0F4F8)),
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
          decoration: const BoxDecoration(color: Color(0xFFF0F4F8)),
          children: [
            const SizedBox.shrink(),
            _buildCell('TOTAL', isHeader: true, align: TextAlign.left),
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

  Widget _buildDmcFooter(ResultModel? result) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildFooterInfo('Grade:', result?.grade ?? '-'),
            const SizedBox(width: 40),
            _buildFooterInfo('Session:', '2023-24'),
            const SizedBox(width: 40),
            _buildFooterInfo('Auto Save:', 'Load Failed'),
          ],
        ),
        const SizedBox(height: 50),
        Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            const Text(
              'Sign of principal: ',
              style: TextStyle(fontStyle: FontStyle.italic, fontWeight: FontWeight.w400, fontSize: 16),
            ),
            const SizedBox(width: 5),
            Expanded(
              child: Container(
                height: 1,
                color: Colors.black87,
                margin: const EdgeInsets.only(right: 60),
              ),
            ),
          ],
        ),
        const SizedBox(height: 60),
        const Text(
          '* * * * * * * * * * * * * * * * * * * * * * * * *',
          style: TextStyle(letterSpacing: 8, fontWeight: FontWeight.bold, fontSize: 12),
        ),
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
    final textStyle = TextStyle(
      color: Colors.black.withValues(alpha: 0.8),
      fontSize: 12,
      fontWeight: FontWeight.bold,
      fontFamily: 'monospace',
    );

    const pattern = 'x';
    final textPainter = TextPainter(
      text: TextSpan(text: pattern, style: textStyle),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();

    final double charWidth = textPainter.width;
    final double charHeight = textPainter.height;
    const double spacing = 15.0;

    // Top edge
    for (double x = 0; x < size.width; x += spacing) {
      textPainter.paint(canvas, Offset(x, 0));
    }
    // Bottom edge
    for (double x = 0; x < size.width; x += spacing) {
      textPainter.paint(canvas, Offset(x, size.height - charHeight));
    }
    // Left edge
    for (double y = spacing; y < size.height - spacing; y += spacing) {
      textPainter.paint(canvas, Offset(0, y));
    }
    // Right edge
    for (double y = spacing; y < size.height - spacing; y += spacing) {
      textPainter.paint(canvas, Offset(size.width - charWidth, y));
    }

    // Inner thin border
    final paint = Paint()
      ..color = Colors.black.withValues(alpha: 0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.5;

    canvas.drawRect(
      Rect.fromLTWH(charWidth + 5, charHeight + 5, size.width - (charWidth + 5) * 2, size.height - (charHeight + 5) * 2),
      paint,
    );
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}

