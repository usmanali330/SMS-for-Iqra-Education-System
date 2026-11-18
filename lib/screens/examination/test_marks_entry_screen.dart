import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/exam_provider.dart';
import '../../providers/class_provider.dart';
import '../../providers/subject_provider.dart';
import '../../providers/student_provider.dart';
import '../../models/marks_model.dart';
import '../../utils/utils.dart';
import '../../widgets/widgets.dart';
import '../../themes/app_tokens.dart';

class TestMarksEntryScreen extends StatefulWidget {
  const TestMarksEntryScreen({super.key});

  @override
  State<TestMarksEntryScreen> createState() => _TestMarksEntryScreenState();
}

class _TestMarksEntryScreenState extends State<TestMarksEntryScreen> {
  int? _selectedExamId;
  int? _selectedClassId;
  int? _selectedSubjectId;
  final Map<int, TextEditingController> _marksControllers = {};
  final Map<int, TextEditingController> _remarksControllers = {};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ExamProvider>().fetchExams(refresh: true, query: '');
      context.read<ClassProvider>().fetchClasses(refresh: true);
    });
  }

  @override
  void dispose() {
    for (var controller in _marksControllers.values) {
      controller.dispose();
    }
    for (var controller in _remarksControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  void _loadStudents() async {
    if (_selectedExamId != null && _selectedClassId != null && _selectedSubjectId != null) {
      final studentProvider = context.read<StudentProvider>();
      final examProvider = context.read<ExamProvider>();
      await studentProvider.fetchStudents(
            refresh: true,
            classId: _selectedClassId,
            applyFilters: true,
          );
      if (!mounted) return;
      await examProvider.fetchMarksByExamAndSubject(_selectedExamId!, _selectedSubjectId!);
      if (!mounted) return;
      
      // Initialize controllers with existing marks
      final students = studentProvider.students;
      final existingMarks = examProvider.marks;
      
      for (var student in students) {
        if (student.id == null) continue;
        final mark = existingMarks.where((m) => m.studentId == student.id).firstOrNull;
        _marksControllers[student.id!] = TextEditingController(text: mark?.obtainedMarks.toString() ?? '');
        _remarksControllers[student.id!] = TextEditingController(text: mark?.remarks ?? '');
      }
      setState(() {});
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select Test, Class and Subject')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(title: 'Test Marks Entry'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const ModuleHeader(
              title: 'Test Marks Entry',
              subtitle: 'Quick entry for monthly test marks',
              showBackButton: false,
            ),
            const SizedBox(height: AppSpacing.xl),
            _buildFilters(),
            const SizedBox(height: AppSpacing.lg),
            _buildMarksGrid(),
            const SizedBox(height: AppSpacing.xl),
            _buildSubmitAction(),
          ],
        ),
      ),
    );
  }

  Widget _buildFilters() {
    final bool isMobile = ResponsiveSize.isMobile(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.md,
          crossAxisAlignment: WrapCrossAlignment.end,
          children: [
            Consumer<ExamProvider>(
              builder: (context, provider, _) {
                final testsById = {
                  for (final e in provider.exams.where((e) => e.examType == 'Monthly Test'))
                    if (e.id != null) e.id!: e,
                };
                final tests = testsById.values.toList();
                final safeExamId = testsById.containsKey(_selectedExamId)
                    ? _selectedExamId
                    : null;
                return SizedBox(
                  width: isMobile ? double.infinity : 200,
                  child: DropdownButtonFormField<int>(
                    key: ValueKey('monthly-test-$safeExamId-${testsById.keys.join(",")}'),
                    decoration: const InputDecoration(labelText: 'Monthly Test', border: OutlineInputBorder()),
                    initialValue: safeExamId,
                    isExpanded: true,
                    items: tests.map((e) => DropdownMenuItem<int>(
                      value: e.id,
                      child: Text(e.examName, overflow: TextOverflow.ellipsis),
                    )).toList(),
                    onChanged: tests.isEmpty ? null : (v) => setState(() => _selectedExamId = v),
                  ),
                );
              },
            ),
            Consumer<ClassProvider>(
              builder: (context, provider, _) {
                final classesById = {
                  for (final c in provider.classes)
                    if (c.id != null) c.id!: c,
                };
                final classes = classesById.values.toList();
                final safeClassId = classesById.containsKey(_selectedClassId)
                    ? _selectedClassId
                    : null;
                return SizedBox(
                  width: isMobile ? (MediaQuery.of(context).size.width - 48 - AppSpacing.md) / 2 : 150,
                  child: DropdownButtonFormField<int>(
                    key: ValueKey('test-class-$safeClassId-${classesById.keys.join(",")}'),
                    decoration: const InputDecoration(labelText: 'Class', border: OutlineInputBorder()),
                    initialValue: safeClassId,
                    isExpanded: true,
                    items: classes.map((e) => DropdownMenuItem<int>(
                      value: e.id,
                      child: Text(e.className, overflow: TextOverflow.ellipsis),
                    )).toList(),
                    onChanged: classes.isEmpty ? null : (v) {
                      setState(() {
                        _selectedClassId = v;
                        _selectedSubjectId = null;
                      });
                      if (v != null) {
                        context.read<SubjectProvider>().fetchSubjectsByClass(v);
                      }
                    },
                  ),
                );
              },
            ),
            Consumer<SubjectProvider>(
              builder: (context, provider, _) {
                final subjectsById = {
                  for (final s in provider.subjects)
                    if (s.id != null) s.id!: s,
                };
                final subjects = subjectsById.values.toList();
                final safeSubjectId =
                    subjectsById.containsKey(_selectedSubjectId)
                    ? _selectedSubjectId
                    : null;
                return SizedBox(
                  width: isMobile ? (MediaQuery.of(context).size.width - 48 - AppSpacing.md) / 2 : 150,
                  child: DropdownButtonFormField<int>(
                    key: ValueKey('test-subject-$safeSubjectId-${subjectsById.keys.join(",")}'),
                    decoration: const InputDecoration(labelText: 'Subject', border: OutlineInputBorder()),
                    initialValue: safeSubjectId,
                    isExpanded: true,
                    items: subjects.map((e) => DropdownMenuItem<int>(
                      value: e.id,
                      child: Text(e.subjectName, overflow: TextOverflow.ellipsis),
                    )).toList(),
                    onChanged: subjects.isEmpty ? null : (v) => setState(() => _selectedSubjectId = v),
                  ),
                );
              },
            ),
            PrimaryButton(
              label: 'Load Students',
              onPressed: _loadStudents,
              width: isMobile ? double.infinity : null,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMarksGrid() {
    return Consumer<StudentProvider>(
      builder: (context, provider, _) {
        if (provider.isLoading) return const Center(child: CircularProgressIndicator());
        if (provider.students.isEmpty) return const SizedBox.shrink();

        final subjects = context.read<SubjectProvider>().subjects;
        final selectedSubject = subjects.where((s) => s.id == _selectedSubjectId).firstOrNull;
        final maxMarks = selectedSubject?.totalMarks ?? 100;

        return Container(
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(AppTokens.radius12),
            border: Border.all(color: AppTokens.mutedText.withValues(alpha: 0.2)),
          ),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minWidth: MediaQuery.of(context).size.width - 48,
              ),
              child: DataTable(
                columns: [
                  const DataColumn(label: Text('Roll No')),
                  const DataColumn(label: Text('Student Name')),
                  DataColumn(label: Text('Marks (Max: $maxMarks)')),
                  const DataColumn(label: Text('Remarks')),
                ],
                rows: provider.students.map((student) {
                  return DataRow(
                    cells: [
                      DataCell(Text(student.rollNo ?? '-')),
                      DataCell(Text('${student.firstName} ${student.lastName ?? ''}')),
                      DataCell(
                        SizedBox(
                          width: 80,
                          child: TextFormField(
                            controller: _marksControllers[student.id],
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(contentPadding: EdgeInsets.symmetric(vertical: AppTokens.space8)),
                          ),
                        ),
                      ),
                      DataCell(
                        SizedBox(
                          width: 150,
                          child: TextFormField(
                            controller: _remarksControllers[student.id],
                            decoration: const InputDecoration(hintText: 'Notes', contentPadding: EdgeInsets.symmetric(vertical: AppTokens.space8)),
                          ),
                        ),
                      ),
                    ],
                  );
                }).toList(),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildSubmitAction() {
    final bool isMobile = ResponsiveSize.isMobile(context);
    return Consumer<StudentProvider>(
      builder: (context, provider, _) {
        if (provider.students.isEmpty) return const SizedBox.shrink();
        return Center(
          child: PrimaryButton(
            label: 'Submit Marks',
            onPressed: _submitMarks,
            width: isMobile ? double.infinity : null,
          ),
        );
      },
    );
  }

  void _submitMarks() async {
    if (_selectedExamId == null || _selectedSubjectId == null) return;

    final subjects = context.read<SubjectProvider>().subjects;
    final selectedSubject = subjects.where((s) => s.id == _selectedSubjectId).firstOrNull;
    final maxMarks = selectedSubject?.totalMarks?.toDouble() ?? 100.0;

    List<MarksModel> marksList = [];
    final students = context.read<StudentProvider>().students;

    for (var student in students) {
      if (student.id == null) continue;
      final obtainedStr = _marksControllers[student.id]?.text ?? '';
      if (obtainedStr.isNotEmpty) {
        final obtained = double.tryParse(obtainedStr) ?? 0.0;
        marksList.add(MarksModel(
          studentId: student.id!,
          examId: _selectedExamId!,
          subjectId: _selectedSubjectId!,
          obtainedMarks: obtained,
          totalMarks: maxMarks,
          remarks: _remarksControllers[student.id]?.text,
        ));
      }
    }

    if (marksList.isNotEmpty) {
      final success = await context.read<ExamProvider>().saveMarks(marksList);
      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Marks saved successfully')),
        );
      }
    }
  }
}
