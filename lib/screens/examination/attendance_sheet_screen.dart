import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/class_provider.dart';
import '../../providers/exam_provider.dart';
import '../../providers/student_provider.dart';
import '../../providers/subject_provider.dart';
import '../../providers/providers.dart' show SchoolSettingsProvider;
import '../../services/pdf_service.dart';
import '../../utils/utils.dart';
import '../../widgets/widgets.dart';

class ExamAttendanceSheetScreen extends StatefulWidget {
  const ExamAttendanceSheetScreen({super.key});

  @override
  State<ExamAttendanceSheetScreen> createState() =>
      _ExamAttendanceSheetScreenState();
}

class _ExamAttendanceSheetScreenState extends State<ExamAttendanceSheetScreen> {
  int? _examId;
  int? _subjectId;
  int? _classId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ExamProvider>().fetchExams();
      context.read<SubjectProvider>().fetchAllSubjects();
      context.read<StudentProvider>().fetchStudents();
    });
  }

  List<dynamic> get _students {
    if (_classId == null) return [];
    return context
        .read<StudentProvider>()
        .students
        .where((s) => s.classId == _classId)
        .toList();
  }

  void _printAttendanceSheet() {
    final examProvider = context.read<ExamProvider>();
    final subjectProvider = context.read<SubjectProvider>();
    final classProvider = context.read<ClassProvider>();
    final settings = context.read<SchoolSettingsProvider>();

    final exam = examProvider.exams.where((e) => e.id == _examId).firstOrNull;
    final subject = subjectProvider.subjects
        .where((s) => s.id == _subjectId)
        .firstOrNull;
    final cls = classProvider.classes
        .where((c) => c.id == _classId)
        .firstOrNull;

    if (exam == null || subject == null || cls == null || _students.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please select all fields and ensure students are available',
          ),
        ),
      );
      return;
    }

    PdfService.generateAttendanceSheet(
      examName: exam.examName,
      subjectName: subject.subjectName,
      className: classProvider.classLabel(cls),
      students: _students.cast(),
      schoolName: settings.documentSchoolName,
      schoolAddress: settings.schoolAddress,
      schoolPhone: settings.schoolPhone,
      logoBytes: settings.schoolLogoBytes,
    );
  }

  @override
  Widget build(BuildContext context) {
    final exams = context.watch<ExamProvider>().exams;
    final subjects = context.watch<SubjectProvider>().subjects;
    final classes = context.watch<ClassProvider>().classes;
    final studentProvider = context.watch<StudentProvider>();
    final students = _students;
    final subjectName = _subjectId == null
        ? 'Subject'
        : subjects
                  .where((s) => s.id == _subjectId)
                  .map((s) => s.subjectName)
                  .firstOrNull ??
              'Subject';

    return Scaffold(
      appBar: const CustomAppBar(title: 'Exam Attendance Sheet'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ModuleHeader(
              title: 'Exam Attendance',
              subtitle: 'Generate and mark student presence during exams',
              showBackButton: false,
              actions: [
                if (students.isNotEmpty)
                  PrimaryButton(
                    label: 'Print Sheet',
                    onPressed: _printAttendanceSheet,
                    icon: Icons.print,
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: AdaptiveFormGrid(
                  children: [
                    CustomDropdown<int?>(
                      label: 'Exam',
                      value: _examId,
                      items: exams.map((e) => e.id).toList(),
                      itemLabelBuilder: (id) {
                        if (id == null) return 'Select';
                        final m = exams.where((e) => e.id == id);
                        return m.isEmpty ? '-' : m.first.examName;
                      },
                      onChanged: (v) => setState(() => _examId = v),
                    ),
                    CustomDropdown<int?>(
                      label: 'Subject',
                      value: _subjectId,
                      items: subjects.map((s) => s.id).toList(),
                      itemLabelBuilder: (id) {
                        if (id == null) return 'Select';
                        final m = subjects.where((s) => s.id == id);
                        return m.isEmpty ? '-' : m.first.subjectName;
                      },
                      onChanged: (v) => setState(() => _subjectId = v),
                    ),
                    CustomDropdown<int?>(
                      label: 'Class',
                      value: _classId,
                      items: classes
                          .where((c) => c.id != null)
                          .map((c) => c.id!)
                          .toList(),
                      itemLabelBuilder: (id) {
                        if (id == null) return 'Select';
                        final m = classes.where((c) => c.id == id);
                        return m.isEmpty
                            ? '-'
                            : context.read<ClassProvider>().classLabel(m.first);
                      },
                      onChanged: (v) => setState(() => _classId = v),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            if (students.isEmpty)
              const EmptyState(
                icon: Icons.fact_check_outlined,
                title: 'No students',
                message:
                    'Select exam, subject, and class to load the attendance sheet',
              )
            else
              Card(
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: Text(
                        'Attendance Sheet - $subjectName',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: DataTable(
                        columns: const [
                          DataColumn(label: Text('Roll No')),
                          DataColumn(label: Text('Student Name')),
                          DataColumn(label: Text('Status')),
                        ],
                        rows: students.map((s) {
                          return DataRow(
                            cells: [
                              DataCell(Text(s.rollNo ?? '-')),
                              DataCell(Text(studentProvider.fullName(s))),
                              const DataCell(Text('Present')),
                            ],
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

extension _FirstOrNull<E> on Iterable<E> {
  E? get firstOrNull {
    final it = iterator;
    return it.moveNext() ? it.current : null;
  }
}
