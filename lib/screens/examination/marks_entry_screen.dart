import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/class_provider.dart';
import '../../providers/exam_provider.dart';
import '../../providers/student_provider.dart';
import '../../providers/subject_provider.dart';
import '../../utils/utils.dart';
import '../../widgets/widgets.dart';
import '../../themes/app_theme.dart';

class MarksEntryScreen extends StatefulWidget {
  const MarksEntryScreen({super.key});

  @override
  State<MarksEntryScreen> createState() => _MarksEntryScreenState();
}

class _MarksEntryScreenState extends State<MarksEntryScreen> {
  int? _examId;
  int? _subjectId;
  int? _classId;
  final Map<int, TextEditingController> _markControllers = {};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await Future.wait([
        context.read<ExamProvider>().fetchExams(),
        context.read<SubjectProvider>().fetchAllSubjects(),
        context.read<StudentProvider>().fetchStudents(),
      ]);
    });
  }

  @override
  void dispose() {
    for (final c in _markControllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  List get _classStudents {
    if (_classId == null) return [];
    return context.read<StudentProvider>().students
        .where((s) => s.classId == _classId)
        .toList();
  }

  void _syncControllers() {
    for (final c in _markControllers.values) {
      c.dispose();
    }
    _markControllers.clear();
    for (final student in _classStudents) {
      if (student.id != null) {
        _markControllers[student.id!] = TextEditingController();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final exams = context.watch<ExamProvider>().exams;
    final subjects = context.watch<SubjectProvider>().subjects;
    final classes = context.watch<ClassProvider>().classes;
    final studentProvider = context.watch<StudentProvider>();
    final students = _classStudents;
    final selectedExam = exams.where((e) => e.id == _examId).toList();
    final totalMarks = selectedExam.isEmpty ? 100 : (selectedExam.first.totalMarks ?? 100);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ModuleHeader(
            title: 'Marks Entry',
            subtitle: 'Enter and manage student examination marks',
          ),
          const SizedBox(height: AppSpacing.xl),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: AdaptiveFormGrid(
                children: [
                  CustomDropdown<int?>(
                    label: 'Exam',
                    value: _examId,
                    items: exams.map((e) => e.id).toList(),
                    itemLabelBuilder: (id) {
                      if (id == null) return 'Select exam';
                      final exam = exams.where((e) => e.id == id);
                      return exam.isEmpty ? '-' : exam.first.examName;
                    },
                    onChanged: (v) => setState(() => _examId = v),
                  ),
                  CustomDropdown<int?>(
                    label: 'Subject',
                    value: _subjectId,
                    items: subjects.map((s) => s.id).toList(),
                    itemLabelBuilder: (id) {
                      if (id == null) return 'Select subject';
                      final sub = subjects.where((s) => s.id == id);
                      return sub.isEmpty ? '-' : sub.first.subjectName;
                    },
                    onChanged: (v) => setState(() => _subjectId = v),
                  ),
                  CustomDropdown<int?>(
                    label: 'Class',
                    value: _classId,
                    items: classes.map((c) => c.id).toList(),
                    itemLabelBuilder: (id) {
                      if (id == null) return 'Select class';
                      final cls = classes.where((c) => c.id == id);
                      return cls.isEmpty ? '-' : context.read<ClassProvider>().classLabel(cls.first);
                    },
                    onChanged: (v) => setState(() {
                      _classId = v;
                      _syncControllers();
                    }),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          if (_classId == null || _examId == null || _subjectId == null)
            const EmptyState(
              icon: Icons.filter_alt,
              title: 'Select filters',
              message: 'Choose exam, subject, and class to load students',
            )
          else if (students.isEmpty)
            const EmptyState(
              icon: Icons.people_outline,
              title: 'No students',
              message: 'No students found for the selected class',
            )
          else
            _buildMarksTable(context, students, studentProvider, totalMarks),
        ],
      ),
    );
  }

  Widget _buildMarksTable(
    BuildContext context,
    List students,
    StudentProvider studentProvider,
    int totalMarks,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Text(
              'Student Marks List (Total: $totalMarks)',
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: students.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final student = students[index];
              final controller = _markControllers[student.id];
              final obtained = int.tryParse(controller?.text ?? '') ?? 0;
              return Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    SizedBox(width: 60, child: Text(student.rollNo ?? '-')),
                    Expanded(child: Text(studentProvider.fullName(student))),
                    SizedBox(
                      width: 90,
                      child: TextField(
                        controller: controller,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(isDense: true, hintText: '0'),
                        onChanged: (_) => setState(() {}),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(_calculateGrade(obtained, totalMarks)),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: AppSpacing.lg),
          Align(
            alignment: Alignment.centerRight,
            child: PrimaryButton(
              label: 'Save Marks',
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Marks saved locally — connect exam marks table for persistence')),
                );
              },
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
        ],
      ),
    );
  }

  String _calculateGrade(int marks, int total) {
    if (total == 0) return '-';
    final pct = (marks / total) * 100;
    if (pct >= 90) return 'A+';
    if (pct >= 80) return 'A';
    if (pct >= 70) return 'B';
    if (pct >= 60) return 'C';
    return 'F';
  }
}
