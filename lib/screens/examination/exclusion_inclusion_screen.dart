import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/exam_model.dart';
import '../../models/student_model.dart';
import '../../models/class_model.dart';
import '../../models/exam_eligibility_model.dart';
import '../../providers/exam_provider.dart';
import '../../providers/student_provider.dart';
import '../../providers/class_provider.dart';
import '../../utils/utils.dart';
import '../../widgets/widgets.dart';

class ExclusionInclusionScreen extends StatefulWidget {
  final bool isExclusion;
  const ExclusionInclusionScreen({super.key, required this.isExclusion});

  @override
  State<ExclusionInclusionScreen> createState() =>
      _ExclusionInclusionScreenState();
}

class _ExclusionInclusionScreenState extends State<ExclusionInclusionScreen> {
  int? _selectedExamId;
  int? _selectedClassId;
  final Map<int, TextEditingController> _reasonControllers = {};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ExamProvider>().fetchExams();
      context.read<ClassProvider>().fetchClasses(refresh: true);
    });
  }

  @override
  void dispose() {
    for (var controller in _reasonControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer3<ExamProvider, StudentProvider, ClassProvider>(
      builder: (context, examProvider, studentProvider, classProvider, child) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ModuleHeader(
                title: widget.isExclusion ? 'Exclude Students' : 'Include Students',
                subtitle: widget.isExclusion
                    ? 'Remove students from examination eligibility'
                    : 'Add students back to examination list',
              ),
              const SizedBox(height: AppSpacing.xl),
              _buildFilters(examProvider, classProvider),
              const SizedBox(height: AppSpacing.lg),
              if (_selectedExamId != null && _selectedClassId != null)
                _buildStudentTable(examProvider, studentProvider),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFilters(ExamProvider examProvider, ClassProvider classProvider) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            Expanded(
              child: DropdownButtonFormField<int>(
                value: _selectedExamId,
                decoration: const InputDecoration(
                  labelText: 'Select Exam',
                  border: OutlineInputBorder(),
                ),
                items: examProvider.exams.map((e) {
                  return DropdownMenuItem(value: e.id, child: Text(e.examName));
                }).toList(),
                onChanged: (v) {
                  setState(() {
                    _selectedExamId = v;
                    if (_selectedExamId != null) {
                      examProvider.fetchEligibility(_selectedExamId!);
                    }
                  });
                },
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: DropdownButtonFormField<int>(
                value: _selectedClassId,
                decoration: const InputDecoration(
                  labelText: 'Select Class',
                  border: OutlineInputBorder(),
                ),
                items: classProvider.classes.map((c) {
                  return DropdownMenuItem(value: c.id, child: Text('${c.className} - ${c.section}'));
                }).toList(),
                onChanged: (v) {
                  setState(() => _selectedClassId = v);
                },
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            PrimaryButton(
              label: 'Fetch List',
              onPressed: () {
                if (_selectedClassId != null) {
                  context.read<StudentProvider>().fetchStudentsByClass(_selectedClassId!);
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStudentTable(ExamProvider examProvider, StudentProvider studentProvider) {
    if (studentProvider.isLoading || examProvider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final filteredStudents = studentProvider.students.where((student) {
      final eligibility = examProvider.eligibilities.firstWhere(
        (e) => e.studentId == student.id,
        orElse: () => ExamEligibilityModel(examId: _selectedExamId!, studentId: student.id!),
      );
      // If we are in Exclusion mode, show only eligible students
      // If we are in Inclusion mode, show only excluded (not eligible) students
      return widget.isExclusion ? eligibility.isEligible : !eligibility.isEligible;
    }).toList();

    if (filteredStudents.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Text(
            widget.isExclusion ? 'No eligible students found to exclude.' : 'No excluded students found to include.',
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
      );
    }

    return Card(
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          columns: [
            const DataColumn(label: Text('Roll No')),
            const DataColumn(label: Text('Student Name')),
            const DataColumn(label: Text('Status')),
            DataColumn(label: Text(widget.isExclusion ? 'Reason' : 'Action')),
            const DataColumn(label: Text('Action')),
          ],
          rows: filteredStudents.map((student) {
            final eligibility = examProvider.eligibilities.firstWhere(
              (e) => e.studentId == student.id,
              orElse: () => ExamEligibilityModel(examId: _selectedExamId!, studentId: student.id!),
            );
            return _buildRow(student, eligibility);
          }).toList(),
        ),
      ),
    );
  }

  DataRow _buildRow(StudentModel student, ExamEligibilityModel eligibility) {
    if (!_reasonControllers.containsKey(student.id)) {
      _reasonControllers[student.id!] = TextEditingController(text: eligibility.reason);
    }

    return DataRow(
      cells: [
        DataCell(Text(student.rollNo ?? '-')),
        DataCell(Text('${student.firstName} ${student.lastName}')),
        DataCell(Text(eligibility.isEligible ? 'Eligible' : 'Excluded')),
        DataCell(
          widget.isExclusion
              ? TextFormField(
                  controller: _reasonControllers[student.id],
                  decoration: const InputDecoration(
                    hintText: 'e.g. Dues pending',
                  ),
                )
              : Text(eligibility.reason ?? '-'),
        ),
        DataCell(
          ElevatedButton(
            onPressed: () => _toggleEligibility(eligibility, student.id!),
            style: ElevatedButton.styleFrom(
              backgroundColor: widget.isExclusion ? Colors.red : Colors.green,
              foregroundColor: Colors.white,
            ),
            child: Text(widget.isExclusion ? 'Exclude' : 'Include'),
          ),
        ),
      ],
    );
  }

  void _toggleEligibility(ExamEligibilityModel eligibility, int studentId) async {
    final newEligibility = eligibility.copyWith(
      isEligible: !widget.isExclusion,
      reason: widget.isExclusion ? _reasonControllers[studentId]?.text : null,
    );

    final success = await context.read<ExamProvider>().updateStudentEligibility(newEligibility);
    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(widget.isExclusion ? 'Student excluded successfully' : 'Student included successfully'),
        ),
      );
    }
  }
}
