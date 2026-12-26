import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../models/fee_model.dart';
import '../../providers/accounting_provider.dart';
import '../../providers/fee_provider.dart';
import '../../providers/student_provider.dart';
import '../../providers/providers.dart' show SchoolSettingsProvider;
import '../../themes/app_theme.dart';
import '../../utils/utils.dart';
import '../../widgets/widgets.dart';
import '../../themes/app_tokens.dart';

class StudentDuesScreen extends StatefulWidget {
  const StudentDuesScreen({super.key});

  @override
  State<StudentDuesScreen> createState() => _StudentDuesScreenState();
}

class _StudentDuesScreenState extends State<StudentDuesScreen> {
  final _searchController = TextEditingController();
  String _search = '';

  @override
  void initState() {
    super.initState();
    _searchController.addListener(
      () => setState(() => _search = _searchController.text),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      await context.read<StudentProvider>().fetchStudents();
      if (!mounted) return;
      await context.read<SchoolFeeProvider>().fetchPendingFees();
      if (!mounted) return;
      await context.read<AccountingProvider>().fetchStudentDues();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    await context.read<SchoolFeeProvider>().fetchPendingFees(refresh: true);
    if (!mounted) return;
    await context.read<AccountingProvider>().fetchStudentDues(query: _search);
  }

  Future<void> _confirmMarkPaid(FeeModel fee) async {
    final feeProvider = context.read<SchoolFeeProvider>();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Mark as Paid'),
        content: Text(
          'Record payment of ${context.read<SchoolSettingsProvider>().formatCurrency(fee.amount)} for '
          '${feeProvider.studentName(fee.studentId)}?',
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

    final success = await feeProvider.recordPayment(fee);
    if (!mounted) return;
    if (success) {
      await context.read<AccountingProvider>().fetchStudentDues(query: _search);
      await context.read<StudentProvider>().refreshFeeStatuses();
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success ? 'Payment recorded' : feeProvider.errorMessage ?? 'Failed',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final feeProvider = context.watch<SchoolFeeProvider>();
    final studentProvider = context.watch<StudentProvider>();
    final accounting = context.watch<AccountingProvider>();
    final settings = context.watch<SchoolSettingsProvider>();
    final dues = feeProvider
        .filterFees(_search, statusFilter: null)
        .where((f) => f.paymentStatus != 'Paid')
        .toList();

    String classFor(FeeModel fee) {
      final matches = studentProvider.students.where(
        (s) => s.id == fee.studentId,
      );
      if (matches.isEmpty) return '-';
      return studentProvider.classLabel(matches.first);
    }

    return Scaffold(
      appBar: const CustomAppBar(title: 'Student Dues'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ModuleHeader(
              title: 'Pending Dues',
              subtitle:
                  '${dues.length} outstanding fee records · '
                  '${accounting.studentDues.length} students with balances',
              showBackButton: false,
            ),
            const SizedBox(height: AppSpacing.lg),
            Wrap(
              spacing: AppSpacing.md,
              runSpacing: AppSpacing.md,
              children: [
                SizedBox(
                  width: ResponsiveSize.isMobile(context)
                      ? double.infinity
                      : 350,
                  child: CustomTextField(
                    controller: _searchController,
                    hint: 'Search by student or fee type...',
                    prefixIcon: Icons.search,
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: _refresh,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Refresh'),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            if (feeProvider.isLoading || accounting.isLoading)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(AppTokens.space32),
                  child: CircularProgressIndicator(),
                ),
              )
            else if (dues.isEmpty)
              const EmptyState(
                icon: Icons.check_circle_outline,
                title: 'No pending dues',
                message: 'All fees are up to date',
              )
            else
              Container(
                decoration: BoxDecoration(
                  color: AppTheme.white,
                  borderRadius: BorderRadius.circular(AppTokens.radius12),
                  border: Border.all(color: AppTheme.border),
                ),
                child: Column(
                  children: [
                    const DataTableHeader(
                      columns: [
                        'Student',
                        'Class',
                        'Fee Type',
                        'Amount',
                        'Due Date',
                        'Status',
                      ],
                      columnWidths: [180, 120, 140, 100, 110, 90],
                      showActions: true,
                    ),
                    ...List.generate(dues.length, (i) {
                      final fee = dues[i];
                      return DataTableRow(
                        isEven: i.isOdd,
                        values: [
                          feeProvider.studentName(fee.studentId),
                          classFor(fee),
                          fee.feeType ?? '-',
                          settings.formatCurrency(fee.amount),
                          fee.dueDate ?? '-',
                          fee.paymentStatus ?? '-',
                        ],
                        columnWidths: const [180, 120, 140, 100, 110, 90],
                        showActions: true,
                        onEdit: () => context.go('/fees/edit/${fee.id}'),
                        onMarkPaid: () => _confirmMarkPaid(fee),
                      );
                    }),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
