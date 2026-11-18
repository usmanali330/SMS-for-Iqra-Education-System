import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/subject_model.dart';
import '../../providers/class_provider.dart';
import '../../providers/subject_provider.dart';
import '../../providers/teacher_provider.dart';
import '../../utils/utils.dart';
import '../../widgets/pagination_footer.dart';
import '../../widgets/widgets.dart';
import '../../themes/app_theme.dart';
import '../../themes/app_tokens.dart';

class SubjectManagementScreen extends StatefulWidget {
  const SubjectManagementScreen({super.key});

  @override
  State<SubjectManagementScreen> createState() =>
      _SubjectManagementScreenState();
}

class _SubjectManagementScreenState extends State<SubjectManagementScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SubjectProvider>().fetchAllSubjects();
      context.read<ClassProvider>().fetchAllClasses();
      context.read<TeacherProvider>().fetchAllTeachers();
    });
  }

  String _classLabel(int? classId) {
    if (classId == null) return '-';
    final classes = context.read<ClassProvider>().classes.where(
      (c) => c.id == classId,
    );
    if (classes.isEmpty) return 'Class $classId';
    final cls = classes.first;
    return context.read<ClassProvider>().classLabel(cls);
  }

  String _teacherName(int? teacherId) {
    if (teacherId == null) return '-';
    final teachers = context.read<TeacherProvider>().teachers.where(
      (t) => t.id == teacherId,
    );
    if (teachers.isEmpty) return '-';
    return teachers.first.name;
  }

  @override
  Widget build(BuildContext context) {
    final subjectProvider = context.watch<SubjectProvider>();
    final subjects = subjectProvider.subjects;

    return Scaffold(
      appBar: const CustomAppBar(title: 'Subject Management'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ModuleHeader(
              title: 'Subject Management',
              subtitle: 'Add and manage subjects for different classes',
              showBackButton: false,
              actions: [
                PrimaryButton(
                  label: 'Add Subject',
                  onPressed: () => _showAddDialog(context),
                  icon: Icons.add,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),
            if (subjectProvider.isLoading)
              const LoadingWidget()
            else if (subjects.isEmpty)
              const EmptyState(
                icon: Icons.menu_book,
                title: 'No subjects',
                message: 'Add subjects to assign them to classes',
              )
            else ...[
              _buildSubjectsTable(subjects),
              PaginationFooter(
                loadedCount: subjectProvider.subjects.length,
                totalCount: subjectProvider.totalSubjects,
                hasMore: subjectProvider.hasMore,
                isLoadingMore: subjectProvider.isLoadingMore,
                onLoadMore: subjectProvider.loadMoreSubjects,
                onRefresh: () =>
                    subjectProvider.fetchAllSubjects(refresh: true),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSubjectsTable(List<SubjectModel> subjects) {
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
                columns: ['Subject Name', 'Code', 'Assigned Class', 'Teacher'],
                columnWidths: [250, 150, 150, 200],
                showActions: true,
              ),
              ...List.generate(subjects.length, (index) {
                final s = subjects[index];
                return DataTableRow(
                  isEven: index.isOdd,
                  values: [
                    s.subjectName,
                    s.subjectCode ?? '-',
                    _classLabel(s.classId),
                    _teacherName(s.teacherId),
                  ],
                  columnWidths: const [250, 150, 150, 200],
                );
              }),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showAddDialog(BuildContext context) async {
    final nameController = TextEditingController();
    final codeController = TextEditingController();
    final totalMarksController = TextEditingController(text: '100');
    int? classId;
    int? teacherId;
    final classes = context.read<ClassProvider>().classes;
    final teachers = context.read<TeacherProvider>().teachers;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Add Subject'),
          content: SizedBox(
            width: 420,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CustomTextField(
                    label: 'Subject Name',
                    controller: nameController,
                    required: true,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  CustomTextField(
                    label: 'Subject Code',
                    controller: codeController,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  CustomTextField(
                    label: 'Total Marks',
                    controller: totalMarksController,
                    required: true,
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  CustomDropdown<int?>(
                    label: 'Class',
                    value: classId,
                    items: classes.map((c) => c.id).toList(),
                    itemLabelBuilder: (id) =>
                        id == null ? 'Select' : _classLabel(id),
                    onChanged: (v) => setDialogState(() => classId = v),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  CustomDropdown<int?>(
                    label: 'Teacher',
                    value: teacherId,
                    items: teachers.map((t) => t.id).toList(),
                    itemLabelBuilder: (id) {
                      if (id == null) return 'Select';
                      final t = teachers.where((x) => x.id == id);
                      return t.isEmpty ? '-' : t.first.name;
                    },
                    onChanged: (v) => setDialogState(() => teacherId = v),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            PrimaryButton(
              label: 'Save',
              onPressed: () async {
                final totalMarks = int.tryParse(
                  totalMarksController.text.trim(),
                );
                if (nameController.text.trim().isEmpty ||
                    classId == null ||
                    totalMarks == null ||
                    totalMarks <= 0) {
                  return;
                }
                final subject = SubjectModel(
                  subjectName: nameController.text.trim(),
                  subjectCode: codeController.text.trim().isEmpty
                      ? null
                      : codeController.text.trim(),
                  classId: classId,
                  teacherId: teacherId,
                  totalMarks: totalMarks,
                );
                final ok = await context.read<SubjectProvider>().addSubject(
                  subject,
                );
                if (ok) {
                  if (context.mounted) {
                    await context.read<SubjectProvider>().fetchAllSubjects();
                  }
                }
                if (!ctx.mounted) return;
                Navigator.pop(ctx);
              },
              width: 120,
            ),
          ],
        ),
      ),
    );
    nameController.dispose();
    codeController.dispose();
    totalMarksController.dispose();
  }
}
