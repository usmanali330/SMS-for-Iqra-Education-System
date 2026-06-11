import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/class_provider.dart';
import '../../providers/exam_provider.dart';
import '../../providers/student_provider.dart';
import '../../utils/utils.dart';
import '../../widgets/widgets.dart';

class RollNoSlipScreen extends StatefulWidget {
  const RollNoSlipScreen({super.key});

  @override
  State<RollNoSlipScreen> createState() => _RollNoSlipScreenState();
}

class _RollNoSlipScreenState extends State<RollNoSlipScreen> {
  int? _examId;
  int? _classId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ExamProvider>().fetchExams();
      context.read<StudentProvider>().fetchStudents();
    });
  }

  List get _students {
    if (_classId == null) return [];
    return context.read<StudentProvider>().students
        .where((s) => s.classId == _classId)
        .take(12)
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final exams = context.watch<ExamProvider>().exams;
    final classes = context.watch<ClassProvider>().classes;
    final studentProvider = context.watch<StudentProvider>();
    final students = _students;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ModuleHeader(
            title: 'Roll No Slips',
            subtitle: 'Generate and print examination entry slips',
          ),
          const SizedBox(height: AppSpacing.xl),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Wrap(
                spacing: AppSpacing.md,
                runSpacing: AppSpacing.md,
                crossAxisAlignment: WrapCrossAlignment.end,
                children: [
                  SizedBox(
                    width: ResponsiveSize.isMobile(context) ? double.infinity : 200,
                    child: CustomDropdown<int?>(
                      label: 'Exam',
                      value: _examId,
                      items: exams.map((e) => e.id).toList(),
                      itemLabelBuilder: (id) {
                        if (id == null) return 'Select exam';
                        final match = exams.where((e) => e.id == id);
                        return match.isEmpty ? '-' : match.first.examName;
                      },
                      onChanged: (v) => setState(() => _examId = v),
                    ),
                  ),
                  SizedBox(
                    width: ResponsiveSize.isMobile(context) ? double.infinity : 200,
                    child: CustomDropdown<int?>(
                      label: 'Class',
                      value: _classId,
                      items: classes.where((c) => c.id != null).map((c) => c.id!).toList(),
                      itemLabelBuilder: (id) {
                        if (id == null) return 'Select class';
                        final match = classes.where((c) => c.id == id);
                        return match.isEmpty
                            ? '-'
                            : context.read<ClassProvider>().classLabel(match.first);
                      },
                      onChanged: (v) => setState(() => _classId = v),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          if (students.isEmpty)
            const EmptyState(
              icon: Icons.badge_outlined,
              title: 'No slips to show',
              message: 'Select a class to preview roll number slips',
            )
          else
            Center(
              child: Wrap(
                spacing: AppSpacing.lg,
                runSpacing: AppSpacing.lg,
                alignment: WrapAlignment.center,
                children: students.map((s) {
                  return _buildSingleSlip(
                    studentProvider.fullName(s),
                    s.rollNo ?? s.admissionNo ?? '-',
                    studentProvider.classLabel(s),
                  );
                }).toList(),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildSingleSlip(String name, String roll, String cls) {
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(maxWidth: 400),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.black, width: 1.5),
        color: Colors.white,
      ),
      child: Column(
        children: [
          const Text(
            'SCHOOL MANAGEMENT SYSTEM',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.black),
            textAlign: TextAlign.center,
          ),
          const Text('EXAMINATION ENTRY SLIP', style: TextStyle(fontSize: 12)),
          const Divider(thickness: 2, color: Colors.black),
          const SizedBox(height: 8),
          _buildInfoRow('Name:', name),
          _buildInfoRow('Roll No:', roll),
          _buildInfoRow('Class:', cls),
          const SizedBox(height: 16),
          const Text('Authorized Signature', style: TextStyle(fontSize: 10)),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(width: 80, child: Text(label, style: const TextStyle(fontWeight: FontWeight.bold))),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}
