import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../themes/app_colors.dart';
import '../../utils/utils.dart';
import '../../providers/providers.dart';
import '../../widgets/widgets.dart';

class ParentFeesScreen extends StatelessWidget {
  const ParentFeesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final parentProvider = context.watch<ParentPortalProvider>();
    final fees = parentProvider.fees;
    final isMobile = ResponsiveSize.isMobile(context);
    final isTablet = ResponsiveSize.isTablet(context);

    final totalPaid = fees.where((f) => f.status == 'Paid').map((f) => f.paidAmount).fold(0.0, (a, b) => a + b);
    final totalPending = fees.where((f) => f.status == 'Pending').map((f) => f.pendingAmount).fold(0.0, (a, b) => a + b);
    final totalOverdue = fees.where((f) => f.status == 'Overdue').map((f) => f.pendingAmount).fold(0.0, (a, b) => a + b);

    return Scaffold(
      body: SingleChildScrollView(
        padding: EdgeInsets.all(isMobile ? 16 : 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const ModuleHeader(
              title: 'Fee Management',
              subtitle: 'Track fee payments, dues, and transaction history',
            ),
            const SizedBox(height: 32),

            // Fee Overview Cards
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: isMobile ? 2 : (isTablet ? 3 : 3),
              crossAxisSpacing: 20,
              mainAxisSpacing: 20,
              childAspectRatio: isMobile ? 1.1 : 1.4,
              children: [
                _FeeStatCard(
                  title: 'Total Paid',
                  value: '\$${totalPaid.toStringAsFixed(2)}',
                  icon: Icons.check_circle_rounded,
                  gradient: AppColors.successGradient,
                ),
                _FeeStatCard(
                  title: 'Pending',
                  value: '\$${totalPending.toStringAsFixed(2)}',
                  icon: Icons.schedule_rounded,
                  gradient: AppColors.infoGradient,
                ),
                _FeeStatCard(
                  title: 'Overdue',
                  value: '\$${totalOverdue.toStringAsFixed(2)}',
                  icon: Icons.warning_rounded,
                  gradient: totalOverdue > 0
                      ? AppColors.dangerGradient
                      : AppColors.successGradient,
                ),
              ],
            ),
            const SizedBox(height: 40),

            // Fee Records
            Text(
              'Fee History',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.5,
                  ),
            ),
            const SizedBox(height: 16),

            if (fees.isEmpty)
              const EmptyState(
                icon: Icons.receipt_long_rounded,
                title: 'No fee records available',
                message: 'You don\'t have any fee records at the moment.',
              )
            else
              ...fees.map((fee) => _FeeCard(fee: fee)),
          ],
        ),
      ),
    );
  }
}

class _FeeStatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Gradient gradient;

  const _FeeStatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.gradient,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(24),
        boxShadow: AppColors.shadowSm,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: Colors.white, size: 32),
          const SizedBox(height: 12),
          Text(
            value,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w900,
              color: Colors.white,
              letterSpacing: -1,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: Colors.white.withValues(alpha: 0.9),
              letterSpacing: 0.5,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _FeeCard extends StatelessWidget {
  final dynamic fee;

  const _FeeCard({required this.fee});

  @override
  Widget build(BuildContext context) {
    final Color statusColor = AppColors.getStatusColor(fee.status);
    final isMobile = ResponsiveSize.isMobile(context);

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: EdgeInsets.all(isMobile ? 16 : 24),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.receipt_long_rounded,
                    color: statusColor,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        fee.feeType ?? 'Fee',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Due: ${DateFormat('MMM dd, yyyy').format(fee.dueDate)}',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    fee.status.toUpperCase(),
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                      color: statusColor,
                      letterSpacing: 1,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'TOTAL AMOUNT',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: AppColors.textMuted,
                        letterSpacing: 0.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '\$${fee.amount.toStringAsFixed(2)}',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'PENDING',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: AppColors.textMuted,
                        letterSpacing: 0.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '\$${fee.pendingAmount.toStringAsFixed(2)}',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w900,
                        color: statusColor,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            if (fee.status != 'Paid') ...[
              const SizedBox(height: 20),
              PrimaryButton(
                label: 'Pay Now',
                onPressed: () {
                  // Implement payment logic
                },
                height: 44,
                icon: Icons.payment_rounded,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
