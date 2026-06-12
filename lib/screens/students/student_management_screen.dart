import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../models/student_model.dart';
import '../../providers/student_provider.dart';
import '../../themes/app_theme.dart';
import '../../utils/utils.dart';
import '../../widgets/pagination_footer.dart';
import '../../widgets/widgets.dart';

class StudentManagementScreen extends StatefulWidget {
  const StudentManagementScreen({super.key});

  @override
  State<StudentManagementScreen> createState() =>
      _StudentManagementScreenState();
}

class _StudentManagementScreenState extends State<StudentManagementScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  int? _selectedClassId;
  int? _statusFilter;
  Timer? _searchDebounce;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) => _fetchStudents());
  }

  void _onSearchChanged() {
    setState(() => _searchQuery = _searchController.text);
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 400), _fetchStudents);
  }

  void _fetchStudents() {
    context.read<StudentProvider>().fetchStudents(
      refresh: true,
      query: _searchQuery,
      classId: _selectedClassId,
      statusFilter: _statusFilter,
      applyFilters: true,
    );
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _handleDelete(StudentModel student, StudentProvider provider) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Student'),
        content: Text(
          'Delete ${provider.fullName(student)}? This cannot be undone.',
        ),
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

    final success = await provider.deleteStudent(student.id!);
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? 'Student deleted'
              : provider.errorMessage ?? 'Delete failed',
        ),
      ),
    );
  }

  void _showDetails(StudentModel student, StudentProvider provider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(provider.fullName(student)),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _detail('Student ID', student.studentId),
              _detail('Admission No', student.admissionNo),
              _detail('Roll No', student.rollNo),
              _detail('Class', provider.classLabel(student)),
              _detail('Father', student.fatherName),
              _detail('Mother', student.motherName),
              _detail('Gender', student.gender),
              _detail('DOB', student.dateOfBirth),
              _detail('Blood Group', student.bloodGroup),
              _detail('Phone', student.phone),
              _detail('Email', student.email),
              _detail('Address', student.address),
              _detail('Admission Date', student.admissionDate),
              _detail('Fee Status', student.feeStatus),
              _detail('Status', provider.statusLabel(student)),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              context.go('/students/edit/${student.id}');
            },
            child: const Text('Edit'),
          ),
        ],
      ),
    );
  }

  Widget _detail(String label, String? value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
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
    final students = provider.students;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ModuleHeader(
            title: 'Students',
            subtitle: provider.isLoading
                ? 'Loading...'
                : '${provider.loadedStudents} of ${provider.totalStudents} students · ${provider.activeStudents} active',
          ),
          const SizedBox(height: AppSpacing.lg),
          _buildStats(provider),
          const SizedBox(height: AppSpacing.lg),
          _buildToolbar(provider),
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
                padding: EdgeInsets.all(AppSpacing.xxl),
                child: CircularProgressIndicator(),
              ),
            )
          else ...[
            _buildTable(provider, students),
            PaginationFooter(
              loadedCount: provider.loadedStudents,
              totalCount: provider.totalStudents,
              hasMore: provider.hasMore,
              isLoadingMore: provider.isLoadingMore,
              onLoadMore: provider.loadMoreStudents,
              onRefresh: _fetchStudents,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStats(StudentProvider provider) {
    return Wrap(
      spacing: AppSpacing.md,
      runSpacing: AppSpacing.md,
      children: [
        _statCard('Total', '${provider.totalStudents}', Icons.groups_rounded),
        _statCard('Active', '${provider.activeStudents}', Icons.check_circle_outline),
        _statCard(
          'Inactive',
          '${provider.totalStudents - provider.activeStudents}',
          Icons.pause_circle_outline,
        ),
        _statCard('Classes', '${provider.classes.length}', Icons.class_rounded),
      ],
    );
  }

  Widget _statCard(String label, String value, IconData icon) {
    return Container(
      width: ResponsiveSize.isMobile(context) ? double.infinity : 180,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppTheme.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.border),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppTheme.primaryBlue),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(label, style: const TextStyle(color: AppTheme.textSecondary)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildToolbar(StudentProvider provider) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.md,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            SizedBox(
              width: ResponsiveSize.isMobile(context) ? double.infinity : 280,
              child: CustomTextField(
                controller: _searchController,
                hint: 'Search name, ID, admission, roll, parent...',
                prefixIcon: Icons.search,
              ),
            ),
            SizedBox(
              width: ResponsiveSize.isMobile(context) ? double.infinity : 180,
              child: CustomDropdown<int?>(
                label: 'Class',
                value: _selectedClassId,
                items: [null, ...provider.classes.map((c) => c.id)],
                itemLabelBuilder: (id) {
                  if (id == null) return 'All Classes';
                  final cls = provider.classes.firstWhere((c) => c.id == id);
                  final section = cls.section;
                  return section != null && section.isNotEmpty
                      ? '${cls.className} ($section)'
                      : cls.className;
                },
                onChanged: (value) {
                  setState(() => _selectedClassId = value);
                  _fetchStudents();
                },
              ),
            ),
            SizedBox(
              width: ResponsiveSize.isMobile(context) ? double.infinity : 160,
              child: CustomDropdown<int?>(
                label: 'Status',
                value: _statusFilter,
                items: const [null, 1, 0],
                itemLabelBuilder: (v) {
                  if (v == null) return 'All Status';
                  return v == 1 ? 'Active' : 'Inactive';
                },
                onChanged: (value) {
                  setState(() => _statusFilter = value);
                  _fetchStudents();
                },
              ),
            ),
            PrimaryButton(
              label: 'Add Student',
              icon: Icons.person_add_rounded,
              onPressed: () => context.go('/students/add'),
              width: ResponsiveSize.isMobile(context) ? double.infinity : null,
            ),
            OutlinedButton.icon(
              onPressed: _fetchStudents,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Refresh'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTable(StudentProvider provider, List<StudentModel> students) {
    final isMobile = ResponsiveSize.isMobile(context);
    final columns = isMobile
        ? ['ID', 'Name', 'Class', 'Status']
        : ['ID', 'Name', 'Class', 'Roll', 'Parent', 'Fee', 'Status'];
    final widths = isMobile
        ? [100.0, 200.0, 130.0, 90.0]
        : [100.0, 180.0, 140.0, 70.0, 150.0, 90.0, 90.0];

    return Container(
      decoration: BoxDecoration(
        color: AppTheme.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.border),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minWidth: isMobile ? 520 : constraints.maxWidth,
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
                      icon: Icons.school_outlined,
                      title: 'No students found',
                      message: 'Add a student or adjust your filters',
                    )
                  else
                    ...List.generate(students.length, (index) {
                      final student = students[index];
                      final values = isMobile
                          ? [
                              student.studentId ?? student.admissionNo ?? '-',
                              provider.fullName(student),
                              provider.classLabel(student),
                              provider.statusLabel(student),
                            ]
                          : [
                              student.studentId ?? student.admissionNo ?? '-',
                              provider.fullName(student),
                              provider.classLabel(student),
                              student.rollNo ?? '-',
                              student.fatherName ?? '-',
                              student.feeStatus ?? '-',
                              provider.statusLabel(student),
                            ];

                      return DataTableRow(
                        isEven: index.isOdd,
                        values: values,
                        columnWidths: widths,
                        showActions: true,
                        onTap: () => _showDetails(student, provider),
                        onEdit: () => context.go('/students/edit/${student.id}'),
                        onDelete: () => _handleDelete(student, provider),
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
