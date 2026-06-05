import 'package:flutter/material.dart';
import '../../themes/app_theme.dart';
import '../../utils/utils.dart';
import '../../widgets/widgets.dart';

class SalaryDashboardScreen extends StatelessWidget {
  const SalaryDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ModuleHeader(
            title: 'Salary Dashboard',
            subtitle: 'Overview of staff salaries and payouts',
          ),
          const SizedBox(height: AppSpacing.xl),
          _buildStatsGrid(context),
          const SizedBox(height: AppSpacing.xl),
          const SectionTitle(title: 'Recent Payouts', padding: EdgeInsets.zero),
          const SizedBox(height: AppSpacing.md),
          _buildRecentPayouts(),
        ],
      ),
    );
  }

  Widget _buildStatsGrid(BuildContext context) {
    final bool isMobile = ResponsiveSize.isMobile(context);
    final bool isTablet = ResponsiveSize.isTablet(context);

    return AdaptiveFormGrid(
      crossAxisCount: isMobile ? 1 : (isTablet ? 2 : 4),
      spacing: AppSpacing.md,
      children: const [
        InfoCard(
          label: 'Total Paid',
          value: '₹4.5L',
          icon: Icons.payments,
          color: AppTheme.success,
        ),
        InfoCard(
          label: 'Pending',
          value: '₹85K',
          icon: Icons.pending,
          color: AppTheme.warning,
        ),
        InfoCard(
          label: 'Staff Count',
          value: '42',
          icon: Icons.people,
          color: AppTheme.primaryBlue,
        ),
        InfoCard(
          label: 'Avg Salary',
          value: '₹22K',
          icon: Icons.analytics,
          color: AppTheme.info,
        ),
      ],
    );
  }

  Widget _buildRecentPayouts() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = ResponsiveSize.isMobile(context);
        
        if (isMobile) {
          return ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: 5,
            itemBuilder: (context, index) {
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(16),
                  title: const Text('Usman Ali', style: TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: const Text('Sept 2023 • ₹35,000'),
                  trailing: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppTheme.success.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      'Paid',
                      style: TextStyle(color: AppTheme.success, fontWeight: FontWeight.bold, fontSize: 12),
                    ),
                  ),
                ),
              );
            },
          );
        }

        return OverflowFix.scrollableTable(
          context: context,
          child: Card(
            clipBehavior: Clip.antiAlias,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minWidth: constraints.maxWidth,
                ),
                child: Column(
                  children: [
                    const DataTableHeader(
                      columns: ['Staff Name', 'Month', 'Amount', 'Status'],
                      columnWidths: [200, 150, 150, 150],
                    ),
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: 5,
                      itemBuilder: (context, index) {
                        return DataTableRow(
                          values: ['Usman Ali', 'Sept 2023', '₹35,000', 'Paid'],
                          columnWidths: const [200, 150, 150, 150],
                          isEven: index % 2 != 0,
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
