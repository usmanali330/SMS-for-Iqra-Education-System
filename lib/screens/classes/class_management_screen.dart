import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../models/class_model.dart';
import '../../providers/class_provider.dart';
import '../../themes/app_theme.dart';
import '../../utils/utils.dart';
import '../../widgets/pagination_footer.dart';
import '../../widgets/widgets.dart';

class ClassManagementScreen extends StatefulWidget {
  final bool fromAdministrator;

  const ClassManagementScreen({super.key, this.fromAdministrator = false});

  @override
  State<ClassManagementScreen> createState() => _ClassManagementScreenState();
}

class _ClassManagementScreenState extends State<ClassManagementScreen> {
  final _searchController = TextEditingController();
  String _search = '';
  Timer? _searchDebounce;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) => _fetchClasses());
  }

  void _onSearchChanged() {
    setState(() => _search = _searchController.text);
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 400), _fetchClasses);
  }

  void _fetchClasses() {
    context.read<ClassProvider>().fetchClasses(
      refresh: true,
      query: _search,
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

  Future<void> _delete(ClassModel cls) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Class'),
        content: Text('Delete ${cls.className}?'),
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
    final provider = context.read<ClassProvider>();
    final success = await provider.deleteClass(cls.id!);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success ? 'Class deleted' : provider.errorMessage ?? 'Failed',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ClassProvider>();
    final classes = provider.classes;

    return Scaffold(
      appBar: CustomAppBar(
        title: 'Class Management',
        onBackPressed: widget.fromAdministrator
            ? () => context.go('/administrator')
            : null,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ModuleHeader(
              title: 'Classes',
              subtitle:
                  '${provider.loadedClasses} of ${provider.totalClasses} classes configured',
              showBackButton: false,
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
                      width: ResponsiveSize.isMobile(context)
                          ? double.infinity
                          : 280,
                      child: CustomTextField(
                        controller: _searchController,
                        hint: 'Search classes...',
                        prefixIcon: Icons.search,
                      ),
                    ),
                    PrimaryButton(
                      label: 'Add Class',
                      icon: Icons.add,
                      onPressed: () => context.go(
                        widget.fromAdministrator
                            ? '/classes/add?from=administrator'
                            : '/classes/add',
                      ),
                    ),
                    OutlinedButton.icon(
                      onPressed: _fetchClasses,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Refresh'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            if (provider.isLoading)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(32),
                  child: CircularProgressIndicator(),
                ),
              )
            else ...[
              _table(provider, classes),
              PaginationFooter(
                loadedCount: provider.loadedClasses,
                totalCount: provider.totalClasses,
                hasMore: provider.hasMore,
                isLoadingMore: provider.isLoadingMore,
                onLoadMore: provider.loadMoreClasses,
                onRefresh: _fetchClasses,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _table(ClassProvider provider, List<ClassModel> classes) {
    final columns = ['Class', 'Section', 'Teacher', 'Room', 'Students'];
    final widths = [136.0, 76.0, 166.0, 72.0, 84.0];

    return Container(
      decoration: BoxDecoration(
        color: AppTheme.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.border),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minWidth: widths.reduce((a, b) => a + b) + 24,
          ),
          child: Column(
            children: [
              DataTableHeader(
                columns: columns,
                columnWidths: widths,
                showActions: true,
              ),
              if (classes.isEmpty)
                const EmptyState(
                  icon: Icons.class_,
                  title: 'No classes',
                  message: 'Add a class to get started',
                )
              else
                ...List.generate(classes.length, (i) {
                  final c = classes[i];
                  return DataTableRow(
                    isEven: i.isOdd,
                    values: [
                      c.className,
                      c.section ?? '-',
                      c.classTeacher ?? '-',
                      c.roomNo ?? '-',
                      '${provider.studentCountFor(c.id)}',
                    ],
                    columnWidths: widths,
                    showActions: true,
                    onEdit: () => context.go(
                      widget.fromAdministrator
                          ? '/classes/edit/${c.id}?from=administrator'
                          : '/classes/edit/${c.id}',
                    ),
                    onDelete: () => _delete(c),
                  );
                }),
            ],
          ),
        ),
      ),
    );
  }
}
