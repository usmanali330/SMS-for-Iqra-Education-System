import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../models/fee_model.dart';
import '../../providers/fee_provider.dart';
import '../../providers/student_provider.dart';
import '../../themes/app_theme.dart';
import '../../utils/utils.dart';
import '../../widgets/widgets.dart';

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
    _searchController.addListener(() => setState(() => _search = _searchController.text));
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await context.read<StudentProvider>().fetchStudents();
      await context.read<SchoolFeeProvider>().fetchPendingFees();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _markPaid(FeeModel fee) async {
    final provider = context.read<SchoolFeeProvider>();
    final success = await provider.recordPayment(fee);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(success ? 'Payment recorded' : provider.errorMessage ?? 'Failed')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final feeProvider = context.watch<SchoolFeeProvider>();
    final studentProvider = context.watch<StudentProvider>();
    final dues = feeProvider.filterFees(_search, statusFilter: null)
        .where((f) => f.paymentStatus != 'Paid')
        .toList();

    String classFor(FeeModel fee) {
      final matches = studentProvider.students.where((s) => s.id == fee.studentId);
      if (matches.isEmpty) return '-';
      return studentProvider.classLabel(matches.first);
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ModuleHeader(
            title: 'Pending Dues',
            subtitle: '${dues.length} outstanding fee records',
          ),
          const SizedBox(height: AppSpacing.xl),
          SizedBox(
            width: ResponsiveSize.isMobile(context) ? double.infinity : 350,
            child: CustomTextField(
              controller: _searchController,
              hint: 'Search by student or fee type...',
              prefixIcon: Icons.search,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          if (feeProvider.isLoading)
            const Center(child: Padding(padding: EdgeInsets.all(32), child: CircularProgressIndicator()))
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
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.border),
              ),
              child: Column(
                children: [
                  const DataTableHeader(
                    columns: ['Student', 'Class', 'Fee Type', 'Amount', 'Due Date', 'Status'],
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
                        '${fee.amount}',
                        fee.dueDate ?? '-',
                        fee.paymentStatus ?? '-',
                      ],
                      columnWidths: const [180, 120, 140, 100, 110, 90],
                      showActions: true,
                      onEdit: () => context.go('/fees/edit/${fee.id}'),
                      onTap: () => _markPaid(fee),
                    );
                  }),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
