import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/exam_provider.dart';
import '../../models/grade_model.dart';
import '../../utils/utils.dart';
import '../../widgets/widgets.dart';
import '../../themes/app_theme.dart';
import '../../themes/app_tokens.dart';

class ExamGradingScreen extends StatefulWidget {
  const ExamGradingScreen({super.key});

  @override
  State<ExamGradingScreen> createState() => _ExamGradingScreenState();
}

class _ExamGradingScreenState extends State<ExamGradingScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ExamProvider>().fetchGrades();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(title: 'Grading System'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ModuleHeader(
              title: 'Grading System',
              subtitle: 'Configure exam grading rules and GPAs',
              showBackButton: false,
              actions: [
                PrimaryButton(
                  label: 'Add New Grade',
                  onPressed: () => _showGradeDialog(context),
                  icon: Icons.add,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),
            _buildGradingTable(),
          ],
        ),
      ),
    );
  }

  Widget _buildGradingTable() {
    return Consumer<ExamProvider>(
      builder: (context, provider, child) {
        if (provider.isLoading && provider.grades.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        if (provider.grades.isEmpty) {
          return const EmptyState(
            icon: Icons.grade_outlined,
            title: 'No Grading Rules',
            message: 'Add grading rules to automatically calculate results',
          );
        }

        return Container(
          decoration: BoxDecoration(
            color: AppTheme.white,
            borderRadius: BorderRadius.circular(AppTokens.radius12),
            border: Border.all(color: AppTheme.border),
          ),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minWidth: MediaQuery.of(context).size.width - 48,
              ),
              child: Column(
                children: [
                  const DataTableHeader(
                    columns: ['Grade', 'Min %', 'Max %', 'Grade Point', 'Remarks'],
                    columnWidths: [100, 100, 100, 120, 250],
                    showActions: true,
                  ),
                  ...provider.grades.asMap().entries.map((entry) {
                    final index = entry.key;
                    final g = entry.value;
                    return DataTableRow(
                      isEven: index % 2 != 0,
                      values: [
                        g.gradeName,
                        g.minPercentage.toStringAsFixed(0),
                        g.maxPercentage.toStringAsFixed(0),
                        g.gradePoint.toStringAsFixed(1),
                        g.remarks ?? '-',
                      ],
                      columnWidths: const [100, 100, 100, 120, 250],
                      onEdit: () => _showGradeDialog(context, grade: g),
                      onDelete: () => _confirmDelete(g),
                    );
                  }),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _confirmDelete(GradeModel grade) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Grade'),
        content: Text('Are you sure you want to delete grade "${grade.gradeName}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: AppTheme.error),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true && grade.id != null) {
      if (mounted) {
        await context.read<ExamProvider>().deleteGrade(grade.id!);
      }
    }
  }

  void _showGradeDialog(BuildContext context, {GradeModel? grade}) {
    showDialog(
      context: context,
      builder: (context) => GradeDialog(grade: grade),
    );
  }
}

class GradeDialog extends StatefulWidget {
  final GradeModel? grade;
  const GradeDialog({super.key, this.grade});

  @override
  State<GradeDialog> createState() => _GradeDialogState();
}

class _GradeDialogState extends State<GradeDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _minController;
  late TextEditingController _maxController;
  late TextEditingController _pointController;
  late TextEditingController _remarksController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.grade?.gradeName ?? '');
    _minController = TextEditingController(text: widget.grade?.minPercentage.toString() ?? '');
    _maxController = TextEditingController(text: widget.grade?.maxPercentage.toString() ?? '');
    _pointController = TextEditingController(text: widget.grade?.gradePoint.toString() ?? '');
    _remarksController = TextEditingController(text: widget.grade?.remarks ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _minController.dispose();
    _maxController.dispose();
    _pointController.dispose();
    _remarksController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.grade == null ? 'Add Grade' : 'Edit Grade'),
      content: SizedBox(
        width: 400,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Grade Name (e.g. A+)'),
                validator: (v) => v?.isEmpty ?? true ? 'Required' : null,
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _minController,
                      decoration: const InputDecoration(labelText: 'Min %'),
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: TextFormField(
                      controller: _maxController,
                      decoration: const InputDecoration(labelText: 'Max %'),
                      keyboardType: TextInputType.number,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                controller: _pointController,
                decoration: const InputDecoration(labelText: 'Grade Point (GPA)'),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
              ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                controller: _remarksController,
                decoration: const InputDecoration(labelText: 'Remarks'),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        ElevatedButton(
          onPressed: _submit,
          child: Text(widget.grade == null ? 'Add' : 'Update'),
        ),
      ],
    );
  }

  void _submit() async {
    if (_formKey.currentState?.validate() ?? false) {
      final grade = GradeModel(
        id: widget.grade?.id,
        gradeName: _nameController.text,
        minPercentage: double.tryParse(_minController.text) ?? 0,
        maxPercentage: double.tryParse(_maxController.text) ?? 0,
        gradePoint: double.tryParse(_pointController.text) ?? 0,
        remarks: _remarksController.text,
      );

      final success = await context.read<ExamProvider>().addGrade(grade);
      if (success && mounted) {
        Navigator.pop(context);
      }
    }
  }
}
