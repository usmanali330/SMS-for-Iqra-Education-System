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
          const ModuleHeader(
            title: 'Teacher Attendance Dashboard',
            subtitle: 'Manage today\'s attendance for your assigned classes.',
          ),
          const SizedBox(height: AppSpacing.lg),
          InfoCard(
            label: 'Current Date',
            value: DateTimeHelper.formatDate(DateTime.now()),
            icon: Icons.calendar_today,
          ),
          const SizedBox(height: AppSpacing.lg),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Play Group - Section A',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      _buildStatusBadge('Pending', Colors.red),
                    ],
                  ),
                  const SizedBox(height: 16),
                  AdaptiveFormGrid(
                    crossAxisCount: 2,
                    children: [
                      _buildDetailRow('Total Students', '2'),
                      const SizedBox.shrink(),
                    ],
                  ),
                  const SizedBox(height: 16),
                  PrimaryButton(
                    label: 'Mark Attendance',
                    onPressed: () => context.go('/administrator/add-attendance'),
                    width: ResponsiveSize.isMobile(context) ? double.infinity : 200,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12, fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
        ),
      ],
    );
  }

  Widget _buildFilters(BuildContext context, bool isAdmin) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          children: [
            AdaptiveFormGrid(
              children: [
                CustomDropdown<String>(
                  label: 'Class',
                  hint: 'All Classes',
                  value: null,
                  items: const ['Class 1', 'Class 2'],
                  itemLabelBuilder: (s) => s,
                  onChanged: (v) {},
                ),
                CustomDropdown<String>(
                  label: 'Section',
                  hint: 'All Sections',
                  value: null,
                  items: const ['A', 'B'],
                  itemLabelBuilder: (s) => s,
                  onChanged: (v) {},
                ),
              ],
            ),
            AdaptiveFormGrid(
              children: [
                if (isAdmin)
                  CustomDatePicker(
                    label: 'Date',
                    selectedDate: DateTime.now(),
                    onDateSelected: (v) {},
                  )
                else
                  CustomDropdown<String>(
                    label: 'Student',
                    hint: 'All Students',
                    value: null,
                    items: const ['Student 1'],
                    itemLabelBuilder: (s) => s,
                    onChanged: (v) {},
                  ),
                CustomDropdown<String>(
                  label: 'Status',
                  hint: 'All Status',
                  value: null,
                  items: const ['Present', 'Absent'],
                  itemLabelBuilder: (s) => s,
                  onChanged: (v) {},
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            PrimaryButton(
              label: 'Apply Filters',
              onPressed: () {},
              width: double.infinity,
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
    return AdaptiveFormGrid(
      crossAxisCount: ResponsiveSize.isMobile(context) ? 2 : 4,
      children: [
        _buildStatCard(context, '0', 'TOTAL STUDENTS'),
        _buildStatCard(context, '0', 'PRESENT'),
        _buildStatCard(context, '0', 'ABSENT'),
        _buildStatCard(context, '0.00%', 'ATTENDANCE %'),
      ],
    );
  }

  Widget _buildStatCard(BuildContext context, String value, String label) {
    return InfoCard(
      label: label,
      value: value,
      color: AppTheme.primaryBlue,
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
