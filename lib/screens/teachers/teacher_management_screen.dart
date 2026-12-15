import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../models/teacher_model.dart';
import '../../providers/teacher_provider.dart';
import '../../themes/app_theme.dart';
import '../../utils/utils.dart';
import '../../widgets/pagination_footer.dart';
import '../../widgets/widgets.dart';
import '../../themes/app_tokens.dart';

class TeacherManagementScreen extends StatefulWidget {
  final bool fromAdministrator;

  const TeacherManagementScreen({super.key, this.fromAdministrator = false});

  @override
  State<TeacherManagementScreen> createState() =>
      _TeacherManagementScreenState();
}

class _TeacherManagementScreenState extends State<TeacherManagementScreen> {
  final _searchController = TextEditingController();
  String _search = '';
  int? _statusFilter;
  Timer? _searchDebounce;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) => _fetchTeachers());
  }

  void _onSearchChanged() {
    setState(() => _search = _searchController.text);
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 400), _fetchTeachers);
  }

  void _fetchTeachers() {
    context.read<TeacherProvider>().fetchTeachers(
      refresh: true,
      query: _search,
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

  Future<void> _delete(TeacherModel teacher) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Teacher'),
        content: Text(
          'Remove ${teacher.name} from active staff? Teachers with assignments or salary records will be kept as inactive.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text(
              'Delete',
              style: TextStyle(color: AppTheme.errorRed),
            ),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    final provider = context.read<TeacherProvider>();
    final success = await provider.deleteTeacher(teacher.id!);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? provider.lastDeleteArchived
                    ? 'Teacher marked inactive; history was kept'
                    : 'Teacher deleted'
              : provider.errorMessage ?? 'Failed',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TeacherProvider>();
    final teachers = provider.teachers;

    return Scaffold(
      appBar: CustomAppBar(
        title: 'Teacher Management',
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
              title: 'Teachers',
              subtitle:
                  '${provider.loadedTeachers} of ${provider.totalTeachers} faculty · ${provider.activeTeachers} active',
              showBackButton: false,
            ),
            const SizedBox(height: AppSpacing.md),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: _buildToolbar(),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            if (provider.isLoading)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(AppTokens.space32),
                  child: CircularProgressIndicator(),
                ),
              )
            else if (provider.errorMessage != null)
              Text(
                provider.errorMessage!,
                style: const TextStyle(color: AppTheme.errorRed),
              )
            else ...[
              _table(provider, teachers),
              PaginationFooter(
                loadedCount: provider.loadedTeachers,
                totalCount: provider.totalTeachers,
                hasMore: provider.hasMore,
                isLoadingMore: provider.isLoadingMore,
                onLoadMore: provider.loadMoreTeachers,
                onRefresh: _fetchTeachers,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildToolbar() {
    const controlHeight = AppTokens.primaryButtonHeight;
    const mobileBreakpoint = 640.0;
    const desktopBreakpoint = 1024.0;

    void openTeacherForm() {
      context.push(
        widget.fromAdministrator
            ? '/teachers/add?from=administrator'
            : '/teachers/add',
      );
    }

    final search = CustomTextField(
      controller: _searchController,
      hint: 'Search teachers...',
      prefixIcon: Icons.search,
    );
    final status = CustomDropdown<int?>(
      label: 'Status',
      value: _statusFilter,
      items: const [null, 1, 0],
      itemLabelBuilder: (v) =>
          v == null ? 'All' : (v == 1 ? 'Active' : 'Inactive'),
      onChanged: (v) {
        setState(() => _statusFilter = v);
        _fetchTeachers();
      },
    );
    final add = PrimaryButton(
      label: 'Add Teacher',
      icon: Icons.person_add,
      onPressed: openTeacherForm,
      width: AppTokens.labeledPrimaryButtonWidth,
      height: controlHeight,
    );
    Widget refreshButton({double? width}) => SizedBox(
      width: width,
      height: controlHeight,
      child: OutlinedButton.icon(
        onPressed: _fetchTeachers,
        icon: const Icon(Icons.refresh),
        label: const Text('Refresh', overflow: TextOverflow.ellipsis),
        style: OutlinedButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTokens.radius12),
          ),
        ),
      ),
    );
    final refresh = refreshButton(width: 120);

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        if (width < mobileBreakpoint) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              search,
              const SizedBox(height: AppSpacing.md),
              status,
              const SizedBox(height: AppSpacing.md),
              PrimaryButton(
                label: 'Add Teacher',
                icon: Icons.person_add,
                onPressed: openTeacherForm,
                height: controlHeight,
              ),
              const SizedBox(height: AppSpacing.md),
              refreshButton(width: double.infinity),
            ],
          );
        }

        if (width < desktopBreakpoint) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              search,
              const SizedBox(height: AppSpacing.md),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(flex: 2, child: status),
                  const SizedBox(width: AppSpacing.sm),
                  add,
                  const SizedBox(width: AppSpacing.sm),
                  refresh,
                ],
              ),
            ],
          );
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(flex: 4, child: search),
            const SizedBox(width: AppSpacing.sm),
            SizedBox(width: 160, child: status),
            const SizedBox(width: AppSpacing.sm),
            add,
            const SizedBox(width: AppSpacing.sm),
            refresh,
          ],
        );
      },
    );
  }

  Widget _table(TeacherProvider provider, List<TeacherModel> teachers) {
    final isMobile = ResponsiveSize.isMobile(context);
    final columns = isMobile
        ? ['ID', 'Name', 'Status']
        : ['ID', 'Name', 'Designation', 'Phone', 'Status'];
    final widths = isMobile
        ? [118.0, 220.0, 92.0]
        : [142.0, 220.0, 166.0, 138.0, 96.0];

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
            minWidth: widths.reduce((a, b) => a + b) + 24,
            maxWidth:
                widths.reduce((a, b) => a + b) + 24 >
                    MediaQuery.sizeOf(context).width - 296
                ? widths.reduce((a, b) => a + b) + 24
                : MediaQuery.sizeOf(context).width - 296,
          ),
          child: Column(
            children: [
              DataTableHeader(
                columns: columns,
                columnWidths: widths,
                showActions: true,
              ),
              if (teachers.isEmpty)
                const EmptyState(
                  icon: Icons.person_off,
                  title: 'No teachers',
                  message: 'Add a teacher to get started',
                )
              else
                ...List.generate(teachers.length, (i) {
                  final t = teachers[i];
                  final values = isMobile
                      ? [
                          t.teacherId ?? t.employeeId ?? '-',
                          t.name,
                          provider.statusLabel(t),
                        ]
                      : [
                          t.teacherId ?? t.employeeId ?? '-',
                          t.name,
                          t.designation ?? '-',
                          t.phone ?? '-',
                          provider.statusLabel(t),
                        ];
                  return DataTableRow(
                    isEven: i.isOdd,
                    values: values,
                    columnWidths: widths,
                    showActions: true,
                    onEdit: () => context.go(
                      widget.fromAdministrator
                          ? '/teachers/edit/${t.id}?from=administrator'
                          : '/teachers/edit/${t.id}',
                    ),
                    onDelete: () => _delete(t),
                  );
                }),
            ],
          ),
        ),
      ),
    );
  }
}
