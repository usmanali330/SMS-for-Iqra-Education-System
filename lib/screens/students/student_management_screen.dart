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
import '../../themes/app_tokens.dart';

class StudentManagementScreen extends StatefulWidget {
  final bool fromAdministrator;

  const StudentManagementScreen({super.key, this.fromAdministrator = false});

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
  bool _isFetching = false;
  bool _fetchQueued = false;
  bool _isOpeningAddStudent = false;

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

  Future<void> _fetchStudents() async {
    if (_isFetching) {
      _fetchQueued = true;
      return;
    }

    final provider = context.read<StudentProvider>();
    do {
      _fetchQueued = false;
      if (mounted) setState(() => _isFetching = true);
      await provider.fetchStudents(
        refresh: true,
        query: _searchQuery,
        classId: _selectedClassId,
        statusFilter: _statusFilter,
        applyFilters: true,
      );
      if (mounted) setState(() => _isFetching = false);
    } while (_fetchQueued && mounted);
  }

  Future<void> _openAddStudent() async {
    if (_isOpeningAddStudent) return;
    setState(() => _isOpeningAddStudent = true);
    try {
      await context.push(
        widget.fromAdministrator
            ? '/students/add?from=administrator'
            : '/students/add',
      );
    } finally {
      if (mounted) setState(() => _isOpeningAddStudent = false);
    }
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _handleDelete(
    StudentModel student,
    StudentProvider provider,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Student'),
        content: Text(
          'Remove ${provider.fullName(student)} from active students? Records with school history will be kept as inactive.',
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
              ? provider.lastDeleteArchived ? 'Student marked inactive; history was kept' : 'Student deleted'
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
              _detail('Gender', student.gender),
              _detail('DOB', student.dateOfBirth),
              _detail('Date of Birth (in Word)', student.dateOfBirthWords),
              _detail('Blood Group', student.bloodGroup),
              _detail('Mobile No', student.mobileNo),
              _detail('Email', student.email),
              _detail('WhatsApp No', student.whatsappNo),
              _detail('Date of Registration', student.admissionDate),
              _detail('Student Form-B', student.formB),
              _detail('Cast', student.studentCast),
              _detail('Religion', student.religion),
              _detail('Nationality', student.nationality),
              _detail('Name of Father / Guardian / Spouse', student.guardianName),
              _detail('Alive or Dead', student.fatherAliveStatus),
              _detail('Father Occupation', student.fatherOccupation),
              _detail('Father NIC', student.fatherNic),
              _detail('No dependents', student.dependentsCount?.toString()),
              _detail('Mohalla', student.mohalla),
              _detail('Village', student.village),
              _detail('Post Office', student.postOffice),
              _detail('Tehsil', student.tehsil),
              _detail('District', student.district),
              _detail('Zip Code', student.zipCode),
              _detail('Postal Address', student.address),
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
    final students = provider.students;
    final hasLoadError = provider.errorMessage != null && !provider.isLoading;

    return Scaffold(
      appBar: CustomAppBar(
        title: 'Student Management',
        onBackPressed: widget.fromAdministrator
            ? () => context.go('/administrator')
            : null,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ModuleHeader(
              title: 'Students',
              subtitle: provider.isLoading
                  ? 'Loading...'
                  : '${provider.loadedStudents} of ${provider.totalStudents} students · ${provider.activeStudents} active',
              showBackButton: false,
            ),
            const SizedBox(height: AppSpacing.md),
            _buildStats(provider),
            const SizedBox(height: AppSpacing.md),
            _buildToolbar(provider),
            const SizedBox(height: AppSpacing.md),
            if (hasLoadError) _buildErrorState(provider.errorMessage!),
            if (provider.isLoading && students.isEmpty)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(AppSpacing.xxl),
                  child: CircularProgressIndicator(),
                ),
              )
            else if (hasLoadError && students.isEmpty)
              const SizedBox.shrink()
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
      ),
    );
  }

  Widget _buildStats(StudentProvider provider) {
    final cards = [
      _statCard('Total', '${provider.totalStudents}', Icons.groups_rounded),
      _statCard(
        'Active',
        '${provider.activeStudents}',
        Icons.check_circle_outline,
      ),
      _statCard(
        'Inactive',
        '${provider.totalStudents - provider.activeStudents}',
        Icons.pause_circle_outline,
      ),
      _statCard('Classes', '${provider.classes.length}', Icons.class_rounded),
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= 800) {
          return Row(
            children: [
              for (var i = 0; i < cards.length; i++) ...[
                if (i > 0) const SizedBox(width: AppSpacing.sm),
                Expanded(child: cards[i]),
              ],
            ],
          );
        }
        if (constraints.maxWidth < 600) {
          return Column(
            children: [
              for (var i = 0; i < cards.length; i++) ...[
                if (i > 0) const SizedBox(height: AppSpacing.sm),
                SizedBox(width: double.infinity, child: cards[i]),
              ],
            ],
          );
        }
        final cardWidth = (constraints.maxWidth - AppSpacing.sm) / 2;
        return Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: cards
              .map((card) => SizedBox(width: cardWidth, child: card))
              .toList(),
        );
      },
    );
  }

  Widget _statCard(String label, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
      decoration: BoxDecoration(
        color: AppTheme.white,
        borderRadius: BorderRadius.circular(AppTokens.radius12),
        border: Border.all(color: AppTheme.border),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppTheme.primaryBlue),
          const SizedBox(width: AppTokens.space12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: const TextStyle(
                  fontSize: AppTokens.font22,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                label,
                style: const TextStyle(color: AppTheme.textSecondary),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(String message) {
    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isNarrow = constraints.maxWidth < 620;
            final text = Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Unable to load students',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  message,
                  style: const TextStyle(color: AppTheme.textSecondary),
                ),
              ],
            );
            final retry = OutlinedButton.icon(
              onPressed: _fetchStudents,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Retry'),
            );

            if (isNarrow) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Icon(
                    Icons.error_outline,
                    color: AppTheme.errorRed,
                    size: 28,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  text,
                  const SizedBox(height: AppSpacing.md),
                  retry,
                ],
              );
            }

            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.error_outline, color: AppTheme.errorRed),
                const SizedBox(width: AppSpacing.md),
                Expanded(child: text),
                const SizedBox(width: AppSpacing.md),
                retry,
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _toolbarButton({
    required Widget child,
    double? width,
    required double height,
  }) {
    return SizedBox(width: width, height: height, child: child);
  }

  Widget _compactOutlinedButton({
    required String label,
    required IconData icon,
    required VoidCallback? onPressed,
    double? width,
    required double height,
  }) {
    return _toolbarButton(
      width: width,
      height: height,
      child: OutlinedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: 18),
        label: Text(label, overflow: TextOverflow.ellipsis, maxLines: 1),
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTokens.radius12),
          ),
        ),
      ),
    );
  }

  Widget _compactPrimaryButton({
    required String label,
    required IconData icon,
    required VoidCallback? onPressed,
    required bool isLoading,
    double? width,
    required double height,
  }) {
    return PrimaryButton(
      label: label,
      icon: icon,
      onPressed: onPressed,
      isLoading: isLoading,
      width: width,
      height: height,
    );
  }

  Widget _toolbarRow({
    required Widget search,
    required Widget classFilter,
    required Widget statusFilter,
    required Widget add,
    required Widget refresh,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(flex: 4, child: search),
        const SizedBox(width: AppSpacing.sm),
        SizedBox(width: 150, child: classFilter),
        const SizedBox(width: AppSpacing.sm),
        SizedBox(width: 140, child: statusFilter),
        const SizedBox(width: AppSpacing.sm),
        add,
        const SizedBox(width: AppSpacing.sm),
        refresh,
      ],
    );
  }

  Widget _toolbarWrap({
    required Widget search,
    required Widget classFilter,
    required Widget statusFilter,
    required Widget add,
    required Widget refresh,
    required double maxWidth,
  }) {
    final halfWidth = (maxWidth - AppSpacing.md) / 2;
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      crossAxisAlignment: WrapCrossAlignment.end,
      children: [
        SizedBox(width: maxWidth, child: search),
        SizedBox(
          width: halfWidth.clamp(220, 360).toDouble(),
          child: classFilter,
        ),
        SizedBox(
          width: halfWidth.clamp(180, 260).toDouble(),
          child: statusFilter,
        ),
        add,
        refresh,
      ],
    );
  }

  Widget _toolbarStack({
    required Widget search,
    required Widget classFilter,
    required Widget statusFilter,
    required double controlHeight,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        search,
        const SizedBox(height: AppSpacing.md),
        classFilter,
        const SizedBox(height: AppSpacing.md),
        statusFilter,
        const SizedBox(height: AppSpacing.md),
        _compactPrimaryButton(
          label: 'Add Student',
          icon: Icons.person_add_rounded,
          onPressed: _isOpeningAddStudent ? null : _openAddStudent,
          isLoading: _isOpeningAddStudent,
          height: controlHeight,
        ),
        const SizedBox(height: AppSpacing.md),
        _compactOutlinedButton(
          label: 'Refresh',
          icon: Icons.refresh_rounded,
          onPressed: _isFetching ? null : _fetchStudents,
          width: double.infinity,
          height: controlHeight,
        ),
      ],
    );
  }

  Widget _buildToolbar(StudentProvider provider) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            const controlHeight = AppTokens.primaryButtonHeight;
            const mobileBreakpoint = 640.0;
            const desktopBreakpoint = 900.0;

            final search = CustomTextField(
              controller: _searchController,
              hint: 'Search name, ID, admission, roll, mobile, parent...',
              prefixIcon: Icons.search,
            );
            final classFilter = CustomDropdown<int?>(
              label: 'Class',
              value: _selectedClassId,
              items: <int?>[
                null,
                ...provider.classes.map((c) => c.id).whereType<int>(),
              ],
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
            );
            final statusFilter = CustomDropdown<int?>(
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
            );
            final add = _compactPrimaryButton(
              label: 'Add Student',
              icon: Icons.person_add_rounded,
              onPressed: _isOpeningAddStudent ? null : _openAddStudent,
              isLoading: _isOpeningAddStudent,
              width: 160,
              height: controlHeight,
            );

            Widget refreshButton({double? buttonWidth}) =>
                _compactOutlinedButton(
                  width: buttonWidth,
                  height: controlHeight,
                  label: 'Refresh',
                  icon: Icons.refresh_rounded,
                  onPressed: provider.isLoading || _isFetching
                      ? null
                      : _fetchStudents,
                );
            final refresh = refreshButton(buttonWidth: 120);

            if (width < mobileBreakpoint) {
              return _toolbarStack(
                search: search,
                classFilter: classFilter,
                statusFilter: statusFilter,
                controlHeight: controlHeight,
              );
            }

            if (width < desktopBreakpoint) {
              return _toolbarWrap(
                search: search,
                classFilter: classFilter,
                statusFilter: statusFilter,
                add: add,
                refresh: refresh,
                maxWidth: width,
              );
            }

            return _toolbarRow(
              search: search,
              classFilter: classFilter,
              statusFilter: statusFilter,
              add: add,
              refresh: refresh,
            );
          },
        ),
      ),
    );
  }

  Widget _buildTable(StudentProvider provider, List<StudentModel> students) {
    final isMobile = ResponsiveSize.isMobile(context);
    final columns = isMobile
        ? ['ID', 'Name', 'Class', 'Mobile', 'Status']
        : ['ID', 'Name', 'Class', 'Roll', 'Parent', 'Mobile', 'Fee', 'Status'];
    final widths = isMobile
        ? [100.0, 180.0, 120.0, 120.0, 90.0]
        : [100.0, 170.0, 130.0, 70.0, 130.0, 120.0, 90.0, 90.0];

    return Container(
      decoration: BoxDecoration(
        color: AppTheme.white,
        borderRadius: BorderRadius.circular(AppTokens.radius12),
        border: Border.all(color: AppTheme.border),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                 minWidth: isMobile ? 610 : constraints.maxWidth,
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
                              student.mobileNo ?? '-',
                              provider.statusLabel(student),
                            ]
                          : [
                              student.studentId ?? student.admissionNo ?? '-',
                              provider.fullName(student),
                              provider.classLabel(student),
                              student.rollNo ?? '-',
                              student.fatherName ?? '-',
                              student.mobileNo ?? '-',
                              student.feeStatus ?? '-',
                              provider.statusLabel(student),
                            ];

                      return DataTableRow(
                        isEven: index.isOdd,
                        values: values,
                        columnWidths: widths,
                        showActions: true,
                        onTap: () => _showDetails(student, provider),
                        onEdit: () => context.go(
                          widget.fromAdministrator
                              ? '/students/edit/${student.id}?from=administrator'
                              : '/students/edit/${student.id}',
                        ),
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
