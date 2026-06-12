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

class TeacherManagementScreen extends StatefulWidget {
  const TeacherManagementScreen({super.key});

  @override
  State<TeacherManagementScreen> createState() => _TeacherManagementScreenState();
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
        content: Text('Delete ${teacher.name}?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete', style: TextStyle(color: AppTheme.errorRed)),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    final provider = context.read<TeacherProvider>();
    final success = await provider.deleteTeacher(teacher.id!);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(success ? 'Teacher deleted' : provider.errorMessage ?? 'Failed')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TeacherProvider>();
    final teachers = provider.teachers;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ModuleHeader(
            title: 'Teachers',
            subtitle:
                '${provider.loadedTeachers} of ${provider.totalTeachers} faculty · ${provider.activeTeachers} active',
          ),
          const SizedBox(height: AppSpacing.lg),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Wrap(
                spacing: AppSpacing.md,
                runSpacing: AppSpacing.md,
                children: [
                  SizedBox(
                    width: ResponsiveSize.isMobile(context) ? double.infinity : 280,
                    child: CustomTextField(
                      controller: _searchController,
                      hint: 'Search teachers...',
                      prefixIcon: Icons.search,
                    ),
                  ),
                  SizedBox(
                    width: ResponsiveSize.isMobile(context) ? double.infinity : 160,
                    child: CustomDropdown<int?>(
                      label: 'Status',
                      value: _statusFilter,
                      items: const [null, 1, 0],
                      itemLabelBuilder: (v) => v == null ? 'All' : (v == 1 ? 'Active' : 'Inactive'),
                      onChanged: (v) {
                        setState(() => _statusFilter = v);
                        _fetchTeachers();
                      },
                    ),
                  ),
                  PrimaryButton(
                    label: 'Add Teacher',
                    icon: Icons.person_add,
                    onPressed: () => context.go('/teachers/add'),
                  ),
                  OutlinedButton.icon(
                    onPressed: _fetchTeachers,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Refresh'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          if (provider.isLoading)
            const Center(child: Padding(padding: EdgeInsets.all(32), child: CircularProgressIndicator()))
          else if (provider.errorMessage != null)
            Text(provider.errorMessage!, style: const TextStyle(color: AppTheme.errorRed))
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
    );
  }

  Widget _table(TeacherProvider provider, List<TeacherModel> teachers) {
    final isMobile = ResponsiveSize.isMobile(context);
    final columns = isMobile ? ['ID', 'Name', 'Status'] : ['ID', 'Name', 'Designation', 'Phone', 'Status'];
    final widths = isMobile ? [100.0, 220.0, 90.0] : [100.0, 200.0, 160.0, 130.0, 90.0];

    return Container(
      decoration: BoxDecoration(
        color: AppTheme.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.border),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Column(
          children: [
            DataTableHeader(columns: columns, columnWidths: widths, showActions: true),
            if (teachers.isEmpty)
              const EmptyState(icon: Icons.person_off, title: 'No teachers', message: 'Add a teacher to get started')
            else
              ...List.generate(teachers.length, (i) {
                final t = teachers[i];
                final values = isMobile
                    ? [t.teacherId ?? t.employeeId ?? '-', t.name, provider.statusLabel(t)]
                    : [t.teacherId ?? t.employeeId ?? '-', t.name, t.designation ?? '-', t.phone ?? '-', provider.statusLabel(t)];
                return DataTableRow(
                  isEven: i.isOdd,
                  values: values,
                  columnWidths: widths,
                  showActions: true,
                  onEdit: () => context.go('/teachers/edit/${t.id}'),
                  onDelete: () => _delete(t),
                );
              }),
          ],
        ),
      ),
    );
  }
}
