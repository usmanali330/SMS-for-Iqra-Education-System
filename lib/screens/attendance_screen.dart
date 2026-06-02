import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../providers/providers.dart';
import '../themes/app_theme.dart';
import '../utils/utils.dart';
import '../widgets/widgets.dart';

class AttendanceScreen extends StatelessWidget {
  const AttendanceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserProvider>().currentUser;
    final isAdmin = user?.role == 'Admin';

    if (isAdmin) {
      return _buildAdminView(context);
    } else {
      return _buildTeacherDashboard(context);
    }
  }

  Widget _buildAdminView(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ModuleHeader(
            title: 'Attendance Management',
            subtitle: 'Track student and teacher attendance across all classes.',
          ),
          const SizedBox(height: AppSpacing.lg),
          _buildFilters(context, true),
          const SizedBox(height: AppSpacing.lg),
          _buildSummaryCards(context),
          const SizedBox(height: AppSpacing.lg),
          _buildActionButtons(context),
          const SizedBox(height: AppSpacing.lg),
          _buildChartSection(context),
        ],
      ),
    );
  }

  Widget _buildTeacherDashboard(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        'Teacher Attendance Dashboard',
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Serif',
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        width: 30,
                        height: 3,
                        decoration: BoxDecoration(
                          color: Colors.blueAccent,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Date: ${DateTimeHelper.formatDate(DateTime.now())}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Play Group',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildDetailRow('Section:', 'A'),
                  _buildDetailRow('Total Students:', '2'),
                  Row(
                    children: [
                      const Text(
                        'Today\'s Status: ',
                        style: TextStyle(color: AppTheme.mediumGray, fontSize: 13),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.red.shade50,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          'Pending',
                          style: TextStyle(
                            color: Colors.red.shade400,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => context.go('/administrator/add-attendance'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2563EB),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    ),
                    child: const Text(
                      'Mark Attendance',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4.0),
      child: Row(
        children: [
          Text(
            label,
            style: const TextStyle(color: AppTheme.mediumGray, fontSize: 13),
          ),
          const SizedBox(width: 4),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 13),
          ),
        ],
      ),
    );
  }

  Widget _buildFilters(BuildContext context, bool isAdmin) {
    final isMobile = ResponsiveSize.isMobile(context);
    final bool isSmallMobile = MediaQuery.of(context).size.width < 400;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: AppSpacing.md,
              runSpacing: AppSpacing.md,
              crossAxisAlignment: WrapCrossAlignment.end,
              children: [
                _buildFilterItem(
                  context,
                  'Class',
                  'All Classes',
                  const ['Class 1', 'Class 2'],
                  isMobile,
                  isSmallMobile,
                ),
                _buildFilterItem(
                  context,
                  'Section',
                  'All Sections',
                  const ['A', 'B'],
                  isMobile,
                  isSmallMobile,
                ),
                if (isAdmin)
                  SizedBox(
                    width: isMobile ? (isSmallMobile ? double.infinity : (MediaQuery.of(context).size.width - AppSpacing.lg * 3) / 2) : 180,
                    child: const CustomTextField(
                      label: 'Date',
                      hint: '23/05/2026',
                      prefixIcon: Icons.calendar_today_rounded,
                    ),
                  )
                else
                  _buildFilterItem(
                    context,
                    'Student',
                    'All Students',
                    const ['Student 1'],
                    isMobile,
                    isSmallMobile,
                  ),
                _buildFilterItem(
                  context,
                  'Status',
                  'All Status',
                  const ['Present', 'Absent'],
                  isMobile,
                  isSmallMobile,
                ),
                SizedBox(
                  width: isMobile ? double.infinity : 150,
                  child: PrimaryButton(
                    label: 'Apply',
                    onPressed: () {},
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterItem(
    BuildContext context,
    String label,
    String hint,
    List<String> items,
    bool isMobile,
    bool isSmallMobile,
  ) {
    final width = isMobile
        ? (isSmallMobile
            ? double.infinity
            : (MediaQuery.of(context).size.width - AppSpacing.lg * 4) / 2)
        : 160.0;
    return SizedBox(
      width: width,
      child: CustomDropdown<String>(
        label: label,
        hint: hint,
        value: null,
        items: items,
        itemLabelBuilder: (s) => s,
        onChanged: (v) {},
      ),
    );
  }

  Widget _buildSummaryCards(BuildContext context) {
    final isMobile = ResponsiveSize.isMobile(context);
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: isMobile ? 2 : 4,
      childAspectRatio: isMobile ? 1.65 : 2.4,
      mainAxisSpacing: AppSpacing.md,
      crossAxisSpacing: AppSpacing.md,
      children: [
        _buildStatCard(context, '0', 'TOTAL STUDENTS'),
        _buildStatCard(context, '0', 'PRESENT'),
        _buildStatCard(context, '0', 'ABSENT'),
        _buildStatCard(context, '0.00%', 'ATTENDANCE %'),
      ],
    );
  }

  Widget _buildStatCard(BuildContext context, String value, String label) {
    return Card(
      child: Stack(
        children: [
          Positioned(
            right: -5,
            top: -5,
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppTheme.primaryBlue.withValues(alpha: 0.05),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                FittedBox(
                  alignment: Alignment.centerLeft,
                  fit: BoxFit.scaleDown,
                  child: Text(
                    value,
                    maxLines: 1,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: AppTheme.primaryBlue,
                      fontWeight: FontWeight.bold,
                      fontSize: 22,
                    ),
                  ),
                ),
                const SizedBox(height: 2),
                FittedBox(
                  alignment: Alignment.centerLeft,
                  fit: BoxFit.scaleDown,
                  child: Text(
                    label,
                    maxLines: 1,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.md,
      runSpacing: AppSpacing.md,
      children: [
        _buildOutlinedButton('Monthly Report', AppTheme.primaryBlue),
        _buildOutlinedButton('Export Excel', AppTheme.primaryBlue),
        _buildOutlinedButton('Export PDF', AppTheme.primaryBlue),
      ],
    );
  }

  Widget _buildOutlinedButton(String label, Color color) {
    return OutlinedButton(
      onPressed: () {},
      style: OutlinedButton.styleFrom(
        foregroundColor: color,
        side: BorderSide(color: AppTheme.mediumGray.withValues(alpha: 0.5)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
      child: Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
    );
  }

  Widget _buildChartSection(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Attendance Statistics Chart',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 40),
            Center(
              child: Text(
                'No data.',
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: AppTheme.secondaryGray),
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}
