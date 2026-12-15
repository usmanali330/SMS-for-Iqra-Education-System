import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../models/student_model.dart';
import '../../providers/student_provider.dart';
import '../../themes/app_theme.dart';
import '../../utils/utils.dart';
import '../../widgets/widgets.dart';
import '../../themes/app_tokens.dart';

class StudentListScreen extends StatefulWidget {
  const StudentListScreen({super.key});

  @override
  State<StudentListScreen> createState() => _StudentListScreenState();
}

class _StudentListScreenState extends State<StudentListScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<StudentProvider>().fetchStudents();
    });
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    setState(() => _searchQuery = _searchController.text);
  }

  String _fullName(StudentModel student) {
    final lastName = student.lastName?.trim();
    return lastName == null || lastName.isEmpty
        ? student.firstName
        : '${student.firstName} $lastName';
  }

  void _handleEdit(StudentModel student) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('Edit ${_fullName(student)}')));
  }

  Future<void> _handleDelete(StudentModel student) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Student'),
        content: Text('Are you sure you want to delete ${_fullName(student)}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Delete',
              style: TextStyle(color: AppTheme.errorRed),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    final provider = context.read<StudentProvider>();
    final success = await provider.deleteStudent(student.id!);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? provider.lastDeleteArchived
                    ? 'Student marked inactive; history was kept'
                    : 'Student deleted successfully'
              : provider.errorMessage ?? 'Failed to delete student',
        ),
      ),
    );
  }

  void _showStudentDetails(StudentModel student, StudentProvider provider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(_fullName(student)),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _detailRow('Student ID', student.studentId),
              _detailRow('Admission No', student.admissionNo),
              _detailRow('Roll No', student.rollNo),
              _detailRow('Class', provider.classLabel(student)),
              _detailRow('Father', student.fatherName),
              _detailRow('Gender', student.gender),
              _detailRow('Email', student.email),
              _detailRow('Fee Status', student.feeStatus),
              _detailRow('Status', provider.statusLabel(student)),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _detailRow(String label, String? value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppTokens.space8),
      child: RichText(
        text: TextSpan(
          style: DefaultTextStyle.of(context).style,
          children: [
            TextSpan(
              text: '$label: ',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            TextSpan(text: value?.isNotEmpty == true ? value : '-'),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<StudentProvider>();
    final students = provider.filterStudents(_searchQuery);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ModuleHeader(
            title: 'Student Directory',
            subtitle: provider.isLoading
                ? 'Loading students...'
                : '${provider.students.length} registered students',
          ),
          const SizedBox(height: AppSpacing.xl),
          _buildFilters(),
          const SizedBox(height: AppSpacing.lg),
          if (provider.errorMessage != null)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: Text(
                provider.errorMessage!,
                style: const TextStyle(color: AppTheme.errorRed),
              ),
            ),
          if (provider.isLoading)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(AppSpacing.xl),
                child: CircularProgressIndicator(),
              ),
            )
          else
            _buildStudentTable(provider, students),
        ],
      ),
    );
  }

  Widget _buildFilters() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.md,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            SizedBox(
              width: ResponsiveSize.isMobile(context) ? double.infinity : 300,
              child: CustomTextField(
                controller: _searchController,
                hint: 'Search by name, ID, or admission no...',
                prefixIcon: Icons.search,
              ),
            ),
            PrimaryButton(
              label: 'Add Student',
              onPressed: () => context.go('/administrator/add-student'),
              icon: Icons.add_rounded,
              width: ResponsiveSize.isMobile(context) ? double.infinity : null,
            ),
            OutlinedButton.icon(
              onPressed: () => context.read<StudentProvider>().fetchStudents(),
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Refresh'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStudentTable(
    StudentProvider provider,
    List<StudentModel> students,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.white,
        borderRadius: BorderRadius.circular(AppTokens.radius12),
        border: Border.all(color: AppTheme.border),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isMobile = ResponsiveSize.isMobile(context);
          final columns = isMobile
              ? ['ID', 'Name', 'Class']
              : ['ID', 'Name', 'Class', 'Parent', 'Status'];
          final widths = isMobile
              ? [118.0, 220.0, 132.0]
              : [142.0, 220.0, 156.0, 174.0, 96.0];

          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minWidth: widths.reduce((a, b) => a + b) + 24,
                maxWidth: constraints.maxWidth,
              ),
              child: Column(
                children: [
                  DataTableHeader(
                    columns: columns,
                    columnWidths: widths,
                    showActions: true,
                  ),
                  if (students.isEmpty)
                    const EmptyState(
                      icon: Icons.person_search_rounded,
                      title: 'No students found',
                      message: 'Try adjusting your search query',
                    )
                  else
                    ...List.generate(students.length, (index) {
                      final student = students[index];
                      final values = isMobile
                          ? [
                              student.studentId ?? student.admissionNo ?? '-',
                              _fullName(student),
                              provider.classLabel(student),
                            ]
                          : [
                              student.studentId ?? student.admissionNo ?? '-',
                              _fullName(student),
                              provider.classLabel(student),
                              student.fatherName ?? '-',
                              provider.statusLabel(student),
                            ];

                      return DataTableRow(
                        isEven: index.isOdd,
                        values: values,
                        columnWidths: widths,
                        showActions: true,
                        onTap: () => _showStudentDetails(student, provider),
                        onEdit: () => _handleEdit(student),
                        onDelete: () => _handleDelete(student),
                      );
                    }),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
