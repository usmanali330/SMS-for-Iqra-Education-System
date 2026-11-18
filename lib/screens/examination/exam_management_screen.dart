import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/exam_model.dart';
import '../../providers/class_provider.dart';
import '../../providers/exam_provider.dart';
import '../../utils/utils.dart';
import '../../widgets/pagination_footer.dart';
import '../../widgets/widgets.dart';
import '../../themes/app_theme.dart';
import '../../themes/app_tokens.dart';

class ExamManagementScreen extends StatefulWidget {
  const ExamManagementScreen({super.key});

  @override
  State<ExamManagementScreen> createState() => _ExamManagementScreenState();
}

class _ExamManagementScreenState extends State<ExamManagementScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _statusFilter = 'All';
  String _typeFilter = 'All';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ExamProvider>().fetchExams();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<ExamModel> _filteredExams(ExamProvider provider) {
    final query = _searchController.text.trim().toLowerCase();
    return provider.exams.where((exam) {
      if (query.isNotEmpty && !exam.examName.toLowerCase().contains(query)) {
        return false;
      }
      if (_typeFilter != 'All' && exam.examType != _typeFilter) return false;
      return true;
    }).toList();
  }

  String _classLabel(int? classId) {
    if (classId == null) return 'All Classes';
    final classes = context.read<ClassProvider>().classes;
    final match = classes.where((c) => c.id == classId);
    if (match.isEmpty) return 'Class $classId';
    final cls = match.first;
    final section = cls.section;
    return section != null && section.isNotEmpty
        ? '${cls.className} ($section)'
        : cls.className;
  }

  @override
  Widget build(BuildContext context) {
    final examProvider = context.watch<ExamProvider>();
    final exams = _filteredExams(examProvider);

    return Scaffold(
      appBar: const CustomAppBar(title: 'Exam Management'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ModuleHeader(
              title: 'Exam Management',
              subtitle: 'Setup and manage examination schedules',
              showBackButton: false,
              actions: [
                PrimaryButton(
                  label: 'Add New Exam',
                  onPressed: () => _showAddExamDialog(context),
                  icon: Icons.add,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),
            _buildFilters(),
            const SizedBox(height: AppSpacing.lg),
            if (examProvider.isLoading)
              const LoadingWidget()
            else if (exams.isEmpty)
              const EmptyState(
                icon: Icons.assignment,
                title: 'No exams',
                message: 'Add an exam to get started',
              )
            else ...[
              _buildExamTable(exams),
              PaginationFooter(
                loadedCount: examProvider.exams.length,
                totalCount: examProvider.totalExams,
                hasMore: examProvider.hasMore,
                isLoadingMore: examProvider.isLoadingMore,
                onLoadMore: examProvider.loadMoreExams,
                onRefresh: () => examProvider.fetchExams(refresh: true),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildFilters() {
    final bool isMobile = ResponsiveSize.isMobile(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.md,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            SizedBox(
              width: isMobile ? double.infinity : 300,
              child: CustomTextField(
                controller: _searchController,
                hint: 'Search exams...',
                prefixIcon: Icons.search,
                onChanged: (_) => setState(() {}),
              ),
            ),
            SizedBox(
              width: isMobile ? (MediaQuery.of(context).size.width - 48 - AppSpacing.md) / 2 : 180,
              child: CustomDropdown<String>(
                label: '',
                value: _statusFilter,
                items: const ['All', 'Scheduled', 'In Progress', 'Completed'],
                itemLabelBuilder: (v) => v,
                onChanged: (v) => setState(() => _statusFilter = v ?? 'All'),
                hint: 'Status',
              ),
            ),
            SizedBox(
              width: isMobile ? (MediaQuery.of(context).size.width - 48 - AppSpacing.md) / 2 : 180,
              child: CustomDropdown<String>(
                label: '',
                value: _typeFilter,
                items: const ['All', 'Term', 'Monthly', 'Annual'],
                itemLabelBuilder: (v) => v,
                onChanged: (v) => setState(() => _typeFilter = v ?? 'All'),
                hint: 'Type',
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildExamTable(List<ExamModel> exams) {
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
            minWidth: MediaQuery.of(context).size.width - (AppSpacing.lg * 2),
          ),
          child: DataTable(
            columns: const [
              DataColumn(label: Text('Exam Name')),
              DataColumn(label: Text('Type')),
              DataColumn(label: Text('Class')),
              DataColumn(label: Text('Start Date')),
              DataColumn(label: Text('End Date')),
              DataColumn(label: Text('Total Marks')),
              DataColumn(label: Text('Actions')),
            ],
            rows: List.generate(exams.length, (index) {
              final exam = exams[index];
              return DataRow(
                cells: [
                  DataCell(Text(exam.examName)),
                  DataCell(Text(exam.examType ?? '-')),
                  DataCell(Text(_classLabel(exam.classId))),
                  DataCell(Text(exam.startDate ?? '-')),
                  DataCell(Text(exam.endDate ?? '-')),
                  DataCell(Text('${exam.totalMarks ?? '-'}')),
                  DataCell(Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (exam.id != null)
                        IconButton(
                          icon: const Icon(Icons.delete_outline, size: 18, color: AppTheme.danger),
                          tooltip: 'Delete',
                          onPressed: () async {
                            final confirm = await showDialog<bool>(
                              context: context,
                              builder: (dialogContext) => AlertDialog(
                                title: const Text('Delete Exam'),
                                content: Text('Delete ${exam.examName} and its date sheet, marks, and result records?'),
                                actions: [
                                  TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Cancel')),
                                  TextButton(onPressed: () => Navigator.pop(dialogContext, true), child: const Text('Delete')),
                                ],
                              ),
                            );
                            if (confirm != true || !mounted) return;
                            final provider = context.read<ExamProvider>();
                            final ok = await provider.deleteExam(exam.id!);
                            if (!mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(ok ? 'Exam deleted' : provider.errorMessage ?? 'Could not delete exam')),
                            );
                          },
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                        ),
                    ],
                  )),
                ],
              );
            }),
          ),
        ),
      ),
    );
  }

  void _showAddExamDialog(BuildContext context) {
    final nameController = TextEditingController();
    String examType = 'Term';
    int? classId;
    DateTime? startDate;
    DateTime? endDate;
    final totalMarksController = TextEditingController(text: '100');
    final classes = context.read<ClassProvider>().classes;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Add New Exam'),
          content: SizedBox(
            width: 500,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CustomTextField(label: 'Exam Name', controller: nameController, required: true),
                  const SizedBox(height: AppSpacing.md),
                  AdaptiveFormGrid(
                    children: [
                      CustomDropdown<String>(
                        label: 'Exam Type',
                        value: examType,
                        items: const ['Term', 'Monthly', 'Annual'],
                        itemLabelBuilder: (e) => e,
                        onChanged: (v) => setDialogState(() => examType = v ?? 'Term'),
                      ),
                      CustomDropdown<int>(
                        label: 'Class',
                        value: classId ?? -1,
                        items: [
                          -1,
                          ...{
                            for (final c in classes)
                              if (c.id != null) c.id!: c,
                          }.keys,
                        ],
                        itemLabelBuilder: (id) =>
                            id == -1 ? 'All Classes' : _classLabel(id),
                        onChanged: (v) =>
                            setDialogState(() => classId = v == -1 ? null : v),
                      ),
                    ],
                  ),
                  AdaptiveFormGrid(
                    children: [
                      CustomDatePicker(
                        label: 'Start Date',
                        selectedDate: startDate,
                        onDateSelected: (v) => setDialogState(() => startDate = v),
                        required: true,
                      ),
                      CustomDatePicker(
                        label: 'End Date',
                        selectedDate: endDate,
                        onDateSelected: (v) => setDialogState(() => endDate = v),
                        required: true,
                      ),
                    ],
                  ),
                  CustomTextField(
                    label: 'Total Marks',
                    controller: totalMarksController,
                    keyboardType: TextInputType.number,
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            PrimaryButton(
              label: 'Save Exam',
              onPressed: () async {
                if (nameController.text.trim().isEmpty) return;
                final exam = ExamModel(
                  examName: nameController.text.trim(),
                  examType: examType,
                  classId: classId,
                  startDate: startDate?.toIso8601String().split('T').first,
                  endDate: endDate?.toIso8601String().split('T').first,
                  totalMarks: int.tryParse(totalMarksController.text),
                );
                final ok = await context.read<ExamProvider>().addExam(exam);
                if (!ctx.mounted) return;
                Navigator.pop(ctx);
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(ok ? 'Exam saved' : 'Failed to save exam')),
                );
              },
              width: 150,
            ),
          ],
        ),
      ),
    );
  }
}
