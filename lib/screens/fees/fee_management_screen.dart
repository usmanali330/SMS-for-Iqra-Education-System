import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../models/fee_model.dart';
import '../../providers/fee_provider.dart';
import '../../themes/app_theme.dart';
import '../../utils/utils.dart';
import '../../widgets/pagination_footer.dart';
import '../../widgets/widgets.dart';

class FeeManagementScreen extends StatefulWidget {
  const FeeManagementScreen({super.key});

  @override
  State<FeeManagementScreen> createState() => _FeeManagementScreenState();
}

class _FeeManagementScreenState extends State<FeeManagementScreen> {
  final _searchController = TextEditingController();
  String _search = '';
  String? _statusFilter;
  Timer? _searchDebounce;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) => _fetchFees());
  }

  void _onSearchChanged() {
    setState(() => _search = _searchController.text);
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 400), _fetchFees);
  }

  void _fetchFees() {
    context.read<SchoolFeeProvider>().fetchAllFees(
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

  Future<void> _delete(FeeModel fee) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Fee'),
        content: const Text('Delete this fee record?'),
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
    final provider = context.read<SchoolFeeProvider>();
    final success = await provider.deleteFee(fee.id!);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success ? 'Fee deleted' : provider.errorMessage ?? 'Failed',
        ),
      ),
    );
  }

  Future<void> _confirmMarkPaid(FeeModel fee) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Mark as Paid'),
        content: Text(
          'Record payment of ₹${fee.amount.toStringAsFixed(0)} for '
          '${context.read<SchoolFeeProvider>().studentName(fee.studentId)}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;

    final provider = context.read<SchoolFeeProvider>();
    final success = await provider.recordPayment(fee);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success ? 'Payment recorded' : provider.errorMessage ?? 'Failed',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SchoolFeeProvider>();
    final fees = provider.fees;

    return Scaffold(
      appBar: const CustomAppBar(title: 'Fee Management'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const ModuleHeader(
              title: 'Fees',
              subtitle: 'Fee records management',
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
                        hint: 'Search student or fee type...',
                        prefixIcon: Icons.search,
                      ),
                    ),
                    SizedBox(
                      width: ResponsiveSize.isMobile(context)
                          ? double.infinity
                          : 160,
                      child: CustomDropdown<String?>(
                        label: 'Status',
                        value: _statusFilter,
                        items: const [null, 'Paid', 'Pending', 'Unpaid'],
                        itemLabelBuilder: (v) => v ?? 'All',
                        onChanged: (v) {
                          setState(() => _statusFilter = v);
                          _fetchFees();
                        },
                      ),
                    ),
                    PrimaryButton(
                      label: 'Assign Fee',
                      icon: Icons.add,
                      onPressed: () => context.go('/fees/add'),
                    ),
                    OutlinedButton.icon(
                      onPressed: _fetchFees,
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
              _table(provider, fees),
              PaginationFooter(
                loadedCount: provider.loadedFees,
                totalCount: provider.totalFees,
                hasMore: provider.hasMore,
                isLoadingMore: provider.isLoadingMore,
                onLoadMore: provider.loadMoreFees,
                onRefresh: _fetchFees,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _table(SchoolFeeProvider provider, List<FeeModel> fees) {
    final columns = [
      'Student',
      'Student ID',
      'Admission',
      'Roll',
      'Class/Section',
      'Parent',
      'Contact',
      'Type',
      'Amount',
      'Due',
      'Payment Date',
      'Status',
    ];
    final widths = [
      180.0,
      120.0,
      130.0,
      90.0,
      140.0,
      170.0,
      140.0,
      150.0,
      100.0,
      120.0,
      120.0,
      110.0,
    ];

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
            DataTableHeader(
              columns: columns,
              columnWidths: widths,
              showActions: true,
            ),
            if (fees.isEmpty)
              const EmptyState(
                icon: Icons.payments,
                title: 'No fees',
                message: 'Assign a fee to get started',
              )
            else
              ...List.generate(fees.length, (i) {
                final f = fees[i];
                return DataTableRow(
                  isEven: i.isOdd,
                  values: [
                    provider.studentName(f.studentId),
                    provider.studentIdentifier(f.studentId),
                    provider.admissionNumber(f.studentId),
                    provider.rollNumber(f.studentId),
                    provider.classSectionLabel(f.studentId),
                    provider.parentName(f.studentId),
                    provider.parentContact(f.studentId),
                    f.feeType ?? '-',
                    '${f.amount}',
                    f.dueDate ?? '-',
                    f.paymentDate ?? 'Not Available',
                    f.paymentStatus ?? '-',
                  ],
                  columnWidths: widths,
                  showActions: true,
                  onEdit: () => context.go('/fees/edit/${f.id}'),
                  onDelete: () => _delete(f),
                  onMarkPaid: f.paymentStatus != 'Paid'
                      ? () => _confirmMarkPaid(f)
                      : null,
                );
              }),
          ],
        ),
      ),
    );
  }
}
