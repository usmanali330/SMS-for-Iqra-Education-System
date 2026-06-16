import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/exam_provider.dart';
import '../../providers/class_provider.dart';
import '../../providers/subject_provider.dart';
import '../../models/exam_model.dart';
import '../../utils/utils.dart';
import '../../widgets/widgets.dart';
import '../../themes/app_theme.dart';

class MonthlyTestScreen extends StatefulWidget {
  const MonthlyTestScreen({super.key});

  @override
  State<MonthlyTestScreen> createState() => _MonthlyTestScreenState();
}

class _MonthlyTestScreenState extends State<MonthlyTestScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ExamProvider>().fetchExams(refresh: true, query: '');
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            ModuleHeader(
              title: 'Monthly Test Management',
              subtitle: 'Schedule and manage periodic assessments',
              showBackButton: true,
              actions: [
                PrimaryButton(
                  label: 'New Test',
                  onPressed: () => _showAddTestDialog(context),
                  icon: Icons.add,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),
            _buildTestList(),
          ],
        ),
      ),
    );
  }

  Widget _buildTestList() {
    return Consumer<ExamProvider>(
      builder: (context, provider, child) {
        if (provider.isLoading && provider.exams.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        final tests = provider.exams.where((e) => e.examType == 'Monthly Test').toList();

        if (tests.isEmpty) {
          return const EmptyState(
            icon: Icons.assignment_outlined,
            title: 'No Monthly Tests Found',
            message: 'Add your first monthly test to get started',
          );
        }

        return Container(
          decoration: BoxDecoration(
            color: AppTheme.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppTheme.border),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minWidth: MediaQuery.of(context).size.width - (AppSpacing.lg * 2),
                  ),
                  child: DataTable(
                    columns: const [
                      DataColumn(label: Text('Test Name')),
                      DataColumn(label: Text('Exam Type')),
                      DataColumn(label: Text('Start Date')),
                      DataColumn(label: Text('End Date')),
                      DataColumn(label: Text('Total Marks')),
                      DataColumn(label: Text('Actions')),
                    ],
                    rows: tests.asMap().entries.map((entry) {
                      final index = entry.key;
                      final test = entry.value;
                      return DataRow(
                        cells: [
                          DataCell(Text(test.examName)),
                          DataCell(Text(test.examType ?? '-')),
                          DataCell(Text(test.startDate ?? '-')),
                          DataCell(Text(test.endDate ?? '-')),
                          DataCell(Text(test.totalMarks?.toString() ?? '-')),
                          DataCell(Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.edit_outlined, size: 18, color: AppTheme.primaryBlue),
                                tooltip: 'Edit',
                                onPressed: () {},
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(),
                              ),
                              const SizedBox(width: 8),
                              IconButton(
                                icon: const Icon(Icons.delete_outline, size: 18, color: AppTheme.danger),
                                tooltip: 'Delete',
                                onPressed: () => _confirmDelete(test),
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(),
                              ),
                            ],
                          )),
                        ],
                      );
                    }).toList(),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _confirmDelete(ExamModel test) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Test'),
        content: Text('Are you sure you want to delete "${test.examName}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: AppTheme.error),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true && test.id != null) {
      if (mounted) {
        final success = await context.read<ExamProvider>().deleteExam(test.id!);
        if (success && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Test deleted successfully')),
          );
        }
      }
    }
  }

  void _showAddTestDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => const AddTestDialog(),
    );
  }
}

class AddTestDialog extends StatefulWidget {
  const AddTestDialog({super.key});

  @override
  State<AddTestDialog> createState() => _AddTestDialogState();
}

class _AddTestDialogState extends State<AddTestDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _totalMarksController = TextEditingController(text: '100');
  final _passingMarksController = TextEditingController(text: '40');
  DateTime? _startDate;
  DateTime? _endDate;

  @override
  void dispose() {
    _nameController.dispose();
    _totalMarksController.dispose();
    _passingMarksController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add Monthly Test'),
      content: SizedBox(
        width: 400,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Test Name (e.g., May Test)'),
                validator: (v) => v?.isEmpty ?? true ? 'Required' : null,
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _totalMarksController,
                      decoration: const InputDecoration(labelText: 'Total Marks'),
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: TextFormField(
                      controller: _passingMarksController,
                      decoration: const InputDecoration(labelText: 'Passing Marks'),
                      keyboardType: TextInputType.number,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        final date = await showDatePicker(
                          context: context,
                          initialDate: DateTime.now(),
                          firstDate: DateTime(2020),
                          lastDate: DateTime(2030),
                        );
                        if (date != null) setState(() => _startDate = date);
                      },
                      icon: const Icon(Icons.calendar_today),
                      label: Text(_startDate == null
                          ? 'Start Date'
                          : _startDate!.toString().split(' ').first),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        final date = await showDatePicker(
                          context: context,
                          initialDate: DateTime.now(),
                          firstDate: DateTime(2020),
                          lastDate: DateTime(2030),
                        );
                        if (date != null) setState(() => _endDate = date);
                      },
                      icon: const Icon(Icons.calendar_today),
                      label: Text(_endDate == null
                          ? 'End Date'
                          : _endDate!.toString().split(' ').first),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _submit,
          child: const Text('Add Test'),
        ),
      ],
    );
  }

  void _submit() async {
    if (_formKey.currentState?.validate() ?? false) {
      final exam = ExamModel(
        examName: _nameController.text,
        examType: 'Monthly Test',
        startDate: _startDate?.toString().split(' ').first,
        endDate: _endDate?.toString().split(' ').first,
        totalMarks: int.tryParse(_totalMarksController.text),
        passingMarks: int.tryParse(_passingMarksController.text),
      );

      final success = await context.read<ExamProvider>().addExam(exam);
      if (success && mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Test added successfully')),
        );
      }
    }
  }
}
