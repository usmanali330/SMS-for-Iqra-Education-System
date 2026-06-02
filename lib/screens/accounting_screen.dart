import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../utils/utils.dart';
import '../widgets/widgets.dart';

class AccountingScreen extends StatelessWidget {
  const AccountingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ModuleHeader(
            title: 'Accounting',
            subtitle: 'Finance and fee operations',
          ),
          const SizedBox(height: AppSpacing.xl),
          _buildGrid(context),
        ],
      ),
    );
  }

  Widget _buildGrid(BuildContext context) {
    final isMobile = ResponsiveSize.isMobile(context);
    final isTablet = ResponsiveSize.isTablet(context);

    final List<
      ({IconData icon, String title, String description, String? route})
    >
    items = [
      (
        icon: Icons.payment_rounded,
        title: 'Record Payment',
        description: 'Record student payments and receipts.',
        route: '/accounting/record-payment',
      ),
      (
        icon: Icons.calendar_month_rounded,
        title: 'Monthly Fee Receipt',
        description: 'Search student and issue monthly receipt.',
        route: '/accounting/monthly-fee-receipt',
      ),
      (
        icon: Icons.pending_actions_rounded,
        title: 'Student Dues',
        description: 'View all students with pending fee dues.',
        route: '/accounting/student-dues',
      ),
      (
        icon: Icons.currency_rupee_rounded,
        title: 'Salary',
        description: 'Open salary management dashboard.',
        route: '/accounting/salary',
      ),
      (
        icon: Icons.manage_accounts_rounded,
        title: 'Manage Salary Records',
        description: 'Manage salary records and setup.',
        route: '/accounting/manage-salary',
      ),
      (
        icon: Icons.warning_amber_rounded,
        title: 'Warning Letter',
        description: 'Open warning letter workspace.',
        route: '/accounting/warning-letter',
      ),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: isMobile ? 2 : (isTablet ? 3 : 5),
        childAspectRatio: isMobile ? 0.85 : 1.1,
        crossAxisSpacing: AppSpacing.md,
        mainAxisSpacing: AppSpacing.md,
      ),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        return ModuleGridItem(
          icon: item.icon,
          title: item.title,
          description: item.description,
          onTap: () {
            if (item.route != null) {
              context.go(item.route!);
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('${item.title} is coming soon!')),
              );
            }
          },
        );
      },
    );
  }
}
