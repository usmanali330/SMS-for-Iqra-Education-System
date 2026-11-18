import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/exam_provider.dart';
import '../../models/exam_model.dart';
import '../../utils/utils.dart';
import '../../widgets/widgets.dart';
import '../../themes/app_theme.dart';
import '../../themes/app_tokens.dart';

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
      appBar: const CustomAppBar(title: 'Monthly Test Management'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            ModuleHeader(
              title: 'Monthly Test Management',
              subtitle: 'Schedule and manage periodic assessments',
              showBackButton: false,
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
            borderRadius: BorderRadius.circular(AppTokens.radius12),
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
                                onPressed: () => _showAddTestDialog(context, test),
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(),
                              ),
                              const SizedBox(width: AppTokens.space8),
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

  void _showAddTestDialog(BuildContext context, [ExamModel? exam]) {
    showDialog(
      context: context,
      builder: (context) => AddTestDialog(exam: exam),
    );
  }
}

class AddTestDialog extends StatefulWidget {
  final ExamModel? exam;
  const AddTestDialog({super.key, this.exam});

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
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final exam = widget.exam;
    if (exam != null) {
      _nameController.text = exam.examName;
      _totalMarksController.text = exam.totalMarks?.toString() ?? '100';
      _passingMarksController.text = exam.passingMarks?.toString() ?? '40';
      _startDate = DateTime.tryParse(exam.startDate ?? '');
      _endDate = DateTime.tryParse(exam.endDate ?? '');
    }
  }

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
      title: Text(widget.exam == null ? 'Add Monthly Test' : 'Edit Monthly Test'),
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
                validator: (v) => v?.trim().isEmpty ?? true ? 'Enter a test name.' : null,
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _totalMarksController,
                      decoration: const InputDecoration(labelText: 'Total Marks'),
                      keyboardType: TextInputType.number,
                      validator: (v) {
                        final value = int.tryParse(v ?? '');
                        return value == null || value <= 0 ? 'Enter a valid total.' : null;
                      },
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: TextFormField(
                      controller: _passingMarksController,
                      decoration: const InputDecoration(labelText: 'Passing Marks'),
                      keyboardType: TextInputType.number,
                      validator: (v) {
                        final passing = int.tryParse(v ?? '');
                        final total = int.tryParse(_totalMarksController.text);
                        return passing == null || passing < 0 || total == null || passing > total
                            ? 'Enter a passing mark no greater than total marks.'
                            : null;
                      },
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
                          initialDate: _startDate ?? DateTime.now(),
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
                          initialDate: _endDate ?? DateTime.now(),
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
          onPressed: _saving ? null : _submit,
          child: Text(_saving ? 'Saving…' : widget.exam == null ? 'Add Test' : 'Update Test'),
        ),
      ],
    );
  }

  Future<void> _submit() async {
    if (_formKey.currentState?.validate() ?? false) {
      if (_startDate == null || _endDate == null) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Choose both test dates.')));
        return;
      }
      if (_startDate!.isAfter(_endDate!)) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Start date must be on or before end date.')));
        return;
      }
      setState(() => _saving = true);
      final exam = ExamModel(
        id: widget.exam?.id,
        examName: _nameController.text,
        examType: 'Monthly Test',
        classId: widget.exam?.classId,
        startDate: _startDate?.toString().split(' ').first,
        endDate: _endDate?.toString().split(' ').first,
        totalMarks: int.tryParse(_totalMarksController.text),
        passingMarks: int.tryParse(_passingMarksController.text),
      );

      final provider = context.read<ExamProvider>();
      final success = widget.exam == null
          ? await provider.addExam(exam)
          : await provider.updateExam(exam);
      if (success && mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(widget.exam == null ? 'Test added successfully' : 'Test updated successfully')),
        );
      } else if (mounted) {
        setState(() => _saving = false);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(provider.errorMessage ?? 'Could not save test.')));
      }
    }
  }
}
