import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/accounting_provider.dart';
import '../../services/settings_service.dart';
import '../../themes/app_theme.dart';
import '../../themes/app_tokens.dart';
import '../../utils/utils.dart';
import '../../widgets/widgets.dart';

class SalaryDashboardScreen extends StatefulWidget {
  const SalaryDashboardScreen({super.key});

  @override
  State<SalaryDashboardScreen> createState() => _SalaryDashboardScreenState();
}

class _SalaryDashboardScreenState extends State<SalaryDashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<AccountingProvider>().fetchSalaryDashboard();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final accounting = context.watch<AccountingProvider>();
    final stats = accounting.salaryStats;
    final payouts = accounting.recentPayouts;
    final isInitialLoad = stats == null && accounting.isLoading;

    return Scaffold(
      appBar: const CustomAppBar(title: 'Salary Dashboard'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const ModuleHeader(
              title: 'Salary Dashboard',
              subtitle: 'Overview of staff salaries and payouts',
              showBackButton: false,
            ),
            const SizedBox(height: AppSpacing.xl),
            if (isInitialLoad)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(32),
                  child: CircularProgressIndicator(),
                ),
              )
            else ...[
              if (accounting.errorMessage != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.md),
                  child: Text(
                    accounting.errorMessage!,
                    style: const TextStyle(color: AppTheme.errorRed),
                  ),
                ),
              _buildStatsGrid(context, accounting, stats),
              const SizedBox(height: AppSpacing.xl),
              const SectionTitle(
                title: 'Recent Payouts',
                padding: EdgeInsets.zero,
              ),
              const SizedBox(height: AppSpacing.md),
              _buildRecentPayouts(accounting, payouts),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildStatsGrid(
    BuildContext context,
    AccountingProvider accounting,
    stats,
  ) {
    final cards = [
      InfoCard(
        label: 'Total Paid',
        value: accounting.formatCurrency(stats?.totalPaid ?? 0),
        icon: Icons.payments,
        color: AppTheme.success,
      ),
      InfoCard(
        label: 'Pending',
        value: accounting.formatCurrency(stats?.pendingTotal ?? 0),
        icon: Icons.pending,
        color: AppTheme.warning,
      ),
      InfoCard(
        label: 'Staff Count',
        value: '${stats?.staffCount ?? 0}',
        icon: Icons.people,
        color: AppTheme.primaryBlue,
      ),
      InfoCard(
        label: 'Avg Salary',
        value: accounting.formatCurrency(stats?.averageSalary ?? 0),
        icon: Icons.analytics,
        color: AppTheme.info,
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final columnCount = width >= 1200
            ? 4
            : width >= 800
            ? 3
            : width >= 600
            ? 2
            : 1;
        final tileWidth =
            (width - AppSpacing.md * (columnCount - 1)) / columnCount;
        final aspectRatio = (tileWidth / AppTokens.infoCardMinHeight)
            .clamp(0.1, 2.4)
            .toDouble();

        return GridView.count(
          crossAxisCount: columnCount,
          crossAxisSpacing: AppSpacing.md,
          mainAxisSpacing: AppSpacing.md,
          childAspectRatio: aspectRatio,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          children: cards,
        );
      },
    );
  }

  Widget _buildRecentPayouts(AccountingProvider accounting, payouts) {
    if (payouts.isEmpty) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: EmptyState(
            icon: Icons.payments_outlined,
            title: 'No payouts yet',
            message: 'Record salary payouts from Manage Salary Records',
          ),
        ),
      );
    }

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          const DataTableHeader(
            columns: ['Staff Name', 'Month', 'Amount', 'Status'],
            columnWidths: [200, 150, 150, 150],
          ),
          ...List.generate(payouts.length, (index) {
            final payout = payouts[index];
            return DataTableRow(
              values: [
                accounting.teacherName(payout.teacherId),
                payout.month,
                SettingsService().formatCurrency(payout.amount),
                payout.status,
              ],
              columnWidths: const [200, 150, 150, 150],
              isEven: index.isOdd,
            );
          }),
        ],
      ),
    );
  }
}
