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
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: isMobile ? 2 : 4,
      mainAxisSpacing: AppSpacing.md,
      crossAxisSpacing: AppSpacing.md,
      childAspectRatio: isMobile ? 1.2 : 1.5,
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
        return Card(
          clipBehavior: Clip.antiAlias,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minWidth: isMobile ? 500 : constraints.maxWidth,
              ),
              child: Column(
                children: [
                  const DataTableHeader(
                    columns: ['Staff Name', 'Month', 'Amount', 'Status'],
                    columnWidths: [150, 100, 100, 100],
                  ),
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: 5,
                    itemBuilder: (context, index) {
                      return const DataTableRow(
                        values: ['Usman Ali', 'Sept 2023', '₹35,000', 'Paid'],
                        columnWidths: [150, 100, 100, 100],
                        isEven: true,
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
