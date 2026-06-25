import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../themes/app_theme.dart';
import '../../themes/app_colors.dart';
import '../../utils/utils.dart';
import '../../providers/providers.dart';
import '../../widgets/widgets.dart';
import '../../widgets/reminder_widget.dart';
import '../../providers/notice_provider.dart';

class ParentDashboardScreen extends StatelessWidget {
  const ParentDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final parentProvider = context.watch<ParentPortalProvider>();
    final children = parentProvider.children;
    final isMobile = ResponsiveSize.isMobile(context);
    final isTablet = ResponsiveSize.isTablet(context);

    return Scaffold(
      body: SingleChildScrollView(
        padding: EdgeInsets.all(isMobile ? 16 : (isTablet ? 24 : 32)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Welcome Header
            Container(
              padding: EdgeInsets.all(isMobile ? 20 : (isTablet ? 28 : 36)),
              decoration: BoxDecoration(
                gradient: AppColors.parentGradient,
                borderRadius: BorderRadius.circular(24),
                boxShadow: AppColors.shadowMd,
              ),
              child: Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(isMobile ? 12 : 16),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.family_restroom_rounded,
                      size: isMobile ? 32 : 44,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Welcome, ${parentProvider.currentParent?.name ?? 'Parent'}!',
                          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w900,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'You have ${children.length} ${children.length == 1 ? 'child' : 'children'} enrolled',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Colors.white.withValues(alpha: 0.9),
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // Children List
            Text(
              'My Children',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.5,
                  ),
            ),
            const SizedBox(height: 16),

            if (children.isEmpty)
              const EmptyState(
                icon: Icons.child_care_rounded,
                title: 'No children registered',
                message: 'Contact administration to link your children to your account.',
              )
            else
              ...children.map((child) => _ChildOverviewCard(child: child)),

            const SizedBox(height: 32),

            // Quick Stats
            Text(
              'Quick Overview',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.5,
                  ),
            ),
            const SizedBox(height: 16),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: isMobile ? 2 : (isTablet ? 3 : 4),
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: isMobile ? 1.0 : (isTablet ? 1.2 : 1.4),
              children: [
                _QuickStatCard(
                  title: 'Average Attendance',
                  value: '${children.isNotEmpty ? children.first.attendancePercentage.toStringAsFixed(1) : 0}%',
                  icon: Icons.how_to_reg_rounded,
                  gradient: AppColors.primaryGradient,
                ),
                _QuickStatCard(
                  title: 'Current GPA',
                  value: children.isNotEmpty ? children.first.gpa.toStringAsFixed(2) : '0.00',
                  icon: Icons.grade_rounded,
                  gradient: AppColors.studentGradient,
                ),
                _QuickStatCard(
                  title: 'Pending Fees',
                  value: '\$${parentProvider.totalPendingFees.toStringAsFixed(2)}',
                  icon: Icons.account_balance_wallet_rounded,
                  gradient: parentProvider.totalPendingFees > 0
                      ? AppColors.dangerGradient
                      : AppColors.successGradient,
                ),
                _QuickStatCard(
                  title: 'Recent Notices',
                  value: '${parentProvider.notices.length}',
                  icon: Icons.notifications_rounded,
                  gradient: AppColors.violetGradient,
                ),
              ],
            ),
            const SizedBox(height: 32),

            // Reminders Widget
            const ReminderWidget(userRole: 'Parent'),
            const SizedBox(height: 32),

            // Recent Notices
            _buildRecentNotices(context),
          ],
        ),
      ),
    );
  }
}

class _ChildOverviewCard extends StatelessWidget {
  final dynamic child;

  const _ChildOverviewCard({required this.child});

  @override
  Widget build(BuildContext context) {
    final isMobile = ResponsiveSize.isMobile(context);

    return Card(
      margin: const EdgeInsets.only(bottom: 20),
      child: Padding(
        padding: EdgeInsets.all(isMobile ? 16 : 24),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    gradient: AppColors.studentGradient,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(
                    Icons.person_rounded,
                    color: Colors.white,
                    size: isMobile ? 28 : 36,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        child.name,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${child.className} - Section ${child.section} | Roll No: ${child.rollNumber}',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: child.feeStatus == 'Paid'
                        ? AppColors.success.withValues(alpha: 0.1)
                        : AppColors.error.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    child.feeStatus.toUpperCase(),
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      fontWeight: FontWeight.w900,
                      color: child.feeStatus == 'Paid'
                          ? AppColors.success
                          : AppColors.error,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: _ChildStat(
                    label: 'Attendance',
                    value: '${child.attendancePercentage.toStringAsFixed(1)}%',
                    color: AppColors.success,
                    icon: Icons.how_to_reg_rounded,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _ChildStat(
                    label: 'GPA',
                    value: child.gpa.toStringAsFixed(2),
                    color: AppColors.info,
                    icon: Icons.grade_rounded,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _ChildStat(
                    label: 'Subjects',
                    value: '8',
                    color: AppColors.accentViolet,
                    icon: Icons.book_rounded,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ChildStat extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final IconData icon;

  const _ChildStat({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.1)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w900,
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickStatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Gradient gradient;

  const _QuickStatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.gradient,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(20),
        boxShadow: AppColors.shadowSm,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: Colors.white, size: 28),
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w900,
                color: Colors.white,
                letterSpacing: -1,
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            title,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: Colors.white.withValues(alpha: 0.9),
              letterSpacing: 0.5,
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

Widget _buildRecentNotices(BuildContext context) {
  final noticeProvider = context.watch<NoticeProvider>();
  final notices = noticeProvider.notices.take(3).toList();

  return Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.surface,
      borderRadius: BorderRadius.circular(16),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.05),
          blurRadius: 10,
          offset: const Offset(0, 4),
        ),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.notifications_rounded, color: AppTheme.primaryBlue),
            const SizedBox(width: 12),
            Text(
              'Recent Notices',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (notices.isEmpty)
          const Center(
            child: Text(
              'No notices available',
              style: TextStyle(color: AppTheme.textSecondary),
            ),
          )
        else
          ...notices.map((notice) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryBlueLight.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        notice.title ?? 'No Title',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        notice.description ?? 'No Description',
                        style: const TextStyle(
                          color: AppTheme.textSecondary,
                          fontSize: 14,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              )),
      ],
    ),
  );
}

