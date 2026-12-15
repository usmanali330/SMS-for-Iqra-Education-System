import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/class_provider.dart';
import '../../providers/exam_provider.dart';
import '../../providers/providers.dart' show SchoolSettingsProvider;
import '../../providers/student_provider.dart';
import '../../providers/subject_provider.dart';
import '../../services/pdf_service.dart';
import '../../utils/utils.dart';
import '../../widgets/widgets.dart';

class BlankAwardListScreen extends StatefulWidget {
  const BlankAwardListScreen({super.key});

  @override
  State<BlankAwardListScreen> createState() => _BlankAwardListScreenState();
}

class _BlankAwardListScreenState extends State<BlankAwardListScreen> {
  int? _examId;
  int? _classId;
  int? _subjectId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await Future.wait([
        context.read<ExamProvider>().fetchExams(),
        context.read<ClassProvider>().fetchClasses(),
        context.read<SubjectProvider>().fetchAllSubjects(),
        context.read<StudentProvider>().fetchStudents(),
      ]);
      if (!mounted) return;
      setState(() {
        _examId = context.read<ExamProvider>().exams.firstOrNull?.id;
        _classId = context.read<ClassProvider>().classes.firstOrNull?.id;
        _subjectId = context.read<SubjectProvider>().subjects.firstOrNull?.id;
      });
    });
  }

  Future<void> _print() async {
    final exam = context
        .read<ExamProvider>()
        .exams
        .where((item) => item.id == _examId)
        .firstOrNull;
    final schoolClass = context
        .read<ClassProvider>()
        .classes
        .where((item) => item.id == _classId)
        .firstOrNull;
    final subject = context
        .read<SubjectProvider>()
        .subjects
        .where((item) => item.id == _subjectId)
        .firstOrNull;
    final students = context
        .read<StudentProvider>()
        .students
        .where((student) => student.classId == _classId)
        .toList();
    if (exam == null ||
        schoolClass == null ||
        subject == null ||
        students.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Select valid fields with enrolled students'),
        ),
      );
      return;
    }
    final settings = context.read<SchoolSettingsProvider>();
    await PdfService.generateBlankAwardList(
      examName: exam.examName,
      subjectName: subject.subjectName,
      className: context.read<ClassProvider>().classLabel(schoolClass),
      students: students,
      schoolName: settings.documentSchoolName,
      schoolAddress: settings.schoolAddress,
      schoolPhone: settings.schoolPhone,
      logoBytes: settings.schoolLogoBytes,
    );
  }

  @override
  Widget build(BuildContext context) {
    final exams = context.watch<ExamProvider>().exams;
    final classes = context.watch<ClassProvider>().classes;
    final subjects = context
        .watch<SubjectProvider>()
        .subjects
        .where((subject) => _classId == null || subject.classId == _classId)
        .toList();
    final students = context
        .watch<StudentProvider>()
        .students
        .where((student) => student.classId == _classId)
        .toList();
    return Scaffold(
      appBar: const CustomAppBar(title: 'Blank Award List'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const ModuleHeader(
              title: 'Blank Award List',
              subtitle:
                  'Generate A4 manual marks-entry sheets from SQLite data',
              showBackButton: false,
            ),
            const SizedBox(height: AppSpacing.xl),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: AdaptiveFormGrid(
                  children: [
                    CustomDropdown<int>(
                      label: 'Exam',
                      value: _examId,
                      items: exams
                          .map((item) => item.id)
                          .whereType<int>()
                          .toList(),
                      itemLabelBuilder: (id) =>
                          exams.firstWhere((e) => e.id == id).examName,
                      onChanged: (value) => setState(() => _examId = value),
                    ),
                    CustomDropdown<int>(
                      label: 'Class',
                      value: _classId,
                      items: classes
                          .map((item) => item.id)
                          .whereType<int>()
                          .toList(),
                      itemLabelBuilder: (id) =>
                          context.read<ClassProvider>().classLabel(
                            classes.firstWhere((item) => item.id == id),
                          ),
                      onChanged: (value) => setState(() {
                        _classId = value;
                        _subjectId = null;
                      }),
                    ),
                    CustomDropdown<int>(
                      label: 'Subject',
                      value: _subjectId,
                      items: subjects
                          .map((item) => item.id)
                          .whereType<int>()
                          .toList(),
                      itemLabelBuilder: (id) =>
                          subjects.firstWhere((s) => s.id == id).subjectName,
                      onChanged: (value) => setState(() => _subjectId = value),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  children: [
                    const DataTableHeader(
                      columns: ['Roll No', 'Student', 'Marks', 'Remarks'],
                    ),
                    ...students.asMap().entries.map(
                      (entry) => DataTableRow(
                        isEven: entry.key.isEven,
                        values: [
                          entry.value.rollNo ?? '-',
                          context.read<StudentProvider>().fullName(entry.value),
                          '________',
                          '____________',
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            Center(
              child: PrimaryButton(
                label: 'Generate & Print A4 PDF',
                onPressed: _print,
                icon: Icons.print,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
