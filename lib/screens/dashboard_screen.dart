import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../providers/providers.dart' hide NoticeProvider;
import '../providers/class_provider.dart';
import '../providers/fee_provider.dart';
import '../providers/notice_provider.dart';
import '../providers/student_provider.dart';
import '../providers/teacher_provider.dart';
import '../themes/app_theme.dart';
import '../utils/utils.dart';
import '../widgets/widgets.dart';
import '../services/pdf_service.dart';
import '../services/pdf_output_service.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  static bool _isExporting = false;

  @override
  Widget build(BuildContext context) {
    final userProvider = context.watch<UserProvider>();
    final user = userProvider.currentUser;
    final isAdmin = user?.role == 'Admin';

    final schoolSettings = context.watch<SchoolSettingsProvider>().settings;
    final String schoolName = schoolSettings?.schoolName ?? 'EDUCORE';
    final padding = ResponsiveSize.isMobile(context)
        ? AppSpacing.lg
        : AppSpacing.xl;

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: EdgeInsets.all(padding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ModuleHeader(
            title: schoolName,
            subtitle: isAdmin
                ? 'Welcome back, here\'s what\'s happening today.'
                : 'Teacher Portal • Welcome back, ${user?.name ?? 'Teacher'}.',
          ),
          const SizedBox(height: AppSpacing.xl),
          isAdmin
              ? _buildAdminStatsGrid(context)
              : _buildTeacherStatsGrid(context),
          const SizedBox(height: AppSpacing.xl),
          isAdmin
              ? _buildAdminMainContent(context, user)
              : _buildTeacherMainContent(context, user),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(
    BuildContext context,
    String title,
    VoidCallback onViewAll,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
        ),
        TextButton(onPressed: onViewAll, child: const Text('View All')),
      ],
    );
  }

  Widget _buildAdminStatsGrid(BuildContext context) {
    final students = context.watch<StudentProvider>().totalStudents;
    final teachers = context.watch<TeacherProvider>().totalTeachers;
    final classes = context.watch<ClassProvider>().totalClasses;
    final revenueM = context.watch<SchoolFeeProvider>().paidRevenue / 1000000;

    return AdaptiveFormGrid(
      crossAxisCount: ResponsiveSize.getGridCrossAxisCount(context),
      children: [
        _buildStatCard(
          context,
          students.toDouble(),
          'Total Students',
          Icons.people_alt_rounded,
          AppTheme.primaryBlue,
          onTap: () => context.push('/students'),
        ),
        _buildStatCard(
          context,
          teachers.toDouble(),
          'Total Teachers',
          Icons.school_rounded,
          AppTheme.secondaryIndigo,
          onTap: () => context.push('/teachers'),
        ),
        _buildStatCard(
          context,
          classes.toDouble(),
          'Total Classes',
          Icons.class_rounded,
          AppTheme.success,
          onTap: () => context.push('/classes'),
        ),
        _buildStatCard(
          context,
          revenueM,
          'Revenue',
          Icons.account_balance_wallet_rounded,
          AppTheme.warning,
          prefix: 'PKR ',
          suffix: 'M',
          onTap: () => context.push('/accounting'),
        ),
      ],
    );
  }

  Widget _buildTeacherStatsGrid(BuildContext context) {
    final classes = context.watch<ClassProvider>().totalClasses;
    final students = context.watch<StudentProvider>().totalStudents;
    return AdaptiveFormGrid(
      crossAxisCount: ResponsiveSize.getGridCrossAxisCount(context),
      children: [
        _buildStatCard(
          context,
          classes.toDouble(),
          'Classes',
          Icons.book_rounded,
          AppTheme.primaryBlue,
          onTap: () => context.go('/classes'),
        ),
        _buildStatCard(
          context,
          students.toDouble(),
          'Total Students',
          Icons.people_alt_rounded,
          AppTheme.secondaryIndigo,
          onTap: () => context.go('/students'),
        ),
        _buildStatCard(
          context,
          context.watch<SchoolFeeProvider>().pendingFeeCount.toDouble(),
          'Pending Fees',
          Icons.payments_rounded,
          AppTheme.warning,
          onTap: () => context.go('/fees'),
        ),
        _buildStatCard(
          context,
          context.watch<NoticeProvider>().notices.length.toDouble(),
          'Notices',
          Icons.announcement_rounded,
          AppTheme.success,
          onTap: () => context.go('/notification'),
        ),
      ],
    );
  }

  Widget _buildStatCard(
    BuildContext context,
    double value,
    String label,
    IconData icon,
    Color color, {
    String prefix = '',
    String suffix = '',
    VoidCallback? onTap,
  }) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: value),
      duration: const Duration(milliseconds: 900),
      curve: Curves.easeOutCubic,
      builder: (context, animatedValue, _) {
        final String textValue = suffix == 'M'
            ? '$prefix${animatedValue.toStringAsFixed(1)}$suffix'
            : '$prefix${animatedValue.round()}$suffix';
        return InfoCard(
          label: label,
          value: textValue,
          icon: icon,
          color: color,
          onTap: onTap,
        );
      },
    );
  }

  Widget _buildAdminMainContent(BuildContext context, User? user) {
    final isMobile = ResponsiveSize.isMobile(context);
    final isTablet = ResponsiveSize.isTablet(context);

    final mainWidgets = [
      _buildMainCharts(context),
      const SizedBox(height: AppSpacing.xl),
      _buildRecentActivity(context),
    ];
    final secondaryWidgets = [
      _buildNoticesCard(context),
      const SizedBox(height: AppSpacing.xl),
      ReminderWidget(userRole: user?.role, userId: user?.id),
    ];

    if (isMobile) {
      return Column(
        children: [
          ...mainWidgets,
          const SizedBox(height: AppSpacing.lg),
          ...secondaryWidgets,
        ],
      );
    }

    if (isTablet) {
      return Column(
        children: [
          ...mainWidgets,
          const SizedBox(height: AppSpacing.lg),
          ...secondaryWidgets,
        ],
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(flex: 2, child: Column(children: mainWidgets)),
        const SizedBox(width: AppSpacing.xl),
        Expanded(child: Column(children: secondaryWidgets)),
      ],
    );
  }

  Widget _buildTeacherMainContent(BuildContext context, User? user) {
    final isMobile = ResponsiveSize.isMobile(context);
    final isTablet = ResponsiveSize.isTablet(context);

    final mainWidgets = [
      _buildTodaySchedule(context),
      const SizedBox(height: AppSpacing.xl),
      _buildClassPerformance(context),
    ];
    final secondaryWidgets = [
      _buildNoticesCard(context),
      const SizedBox(height: AppSpacing.xl),
      ReminderWidget(userRole: user?.role, userId: user?.id),
    ];

    if (isMobile) {
      return Column(
        children: [
          ...mainWidgets,
          const SizedBox(height: AppSpacing.lg),
          ...secondaryWidgets,
        ],
      );
    }

    if (isTablet) {
      return Column(
        children: [
          ...mainWidgets,
          const SizedBox(height: AppSpacing.lg),
          ...secondaryWidgets,
        ],
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(flex: 2, child: Column(children: mainWidgets)),
        const SizedBox(width: AppSpacing.xl),
        Expanded(child: Column(children: secondaryWidgets)),
      ],
    );
  }

  Widget _buildTodaySchedule(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionHeader(context, 'Today\'s Schedule', () {}),
            const SizedBox(height: AppSpacing.lg),
            _buildScheduleItem(
              context,
              '08:30 AM',
              'Mathematics',
              'Grade 10-A',
              AppTheme.primaryBlue,
            ),
            _buildScheduleItem(
              context,
              '09:30 AM',
              'Physics',
              'Grade 9-B',
              AppTheme.secondaryIndigo,
            ),
            _buildScheduleItem(
              context,
              '11:00 AM',
              'Break',
              'School Hall',
              AppTheme.warning,
              isBreak: true,
            ),
            _buildScheduleItem(
              context,
              '11:30 AM',
              'Mathematics',
              'Grade 10-B',
              AppTheme.primaryBlue,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildScheduleItem(
    BuildContext context,
    String time,
    String subject,
    String room,
    Color color, {
    bool isBreak = false,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.1)),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 80,
            child: Text(
              time,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: AppTheme.textDark,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  subject,
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: isBreak ? color : AppTheme.textDark,
                  ),
                ),
                Text(
                  room,
                  style: TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                ),
              ],
            ),
          ),
          if (!isBreak)
            Icon(
              Icons.arrow_forward_ios_rounded,
              size: 14,
              color: AppTheme.mediumGray,
            ),
        ],
      ),
    );
  }

  Widget _buildClassPerformance(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Class Performance (Average Marks)',
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: AppSpacing.xl),
            _buildPerformanceBar(context, 'Grade 10-A', 0.85, AppTheme.success),
            _buildPerformanceBar(
              context,
              'Grade 9-B',
              0.72,
              AppTheme.primaryBlue,
            ),
            _buildPerformanceBar(context, 'Grade 10-B', 0.65, AppTheme.warning),
          ],
        ),
      ),
    );
  }

  Widget _buildPerformanceBar(
    BuildContext context,
    String label,
    double value,
    Color color,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Text(
                '${(value * 100).toInt()}%',
                style: TextStyle(color: color, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: value,
              minHeight: 8,
              backgroundColor: color.withValues(alpha: 0.1),
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMainCharts(BuildContext context) {
    final bool isMobile = ResponsiveSize.isMobile(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: AppSpacing.md,
              runSpacing: AppSpacing.sm,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                SizedBox(
                  width: isMobile ? double.infinity : 280,
                  child: Text(
                    'Attendance Overview',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                TextButton.icon(
                  onPressed: () => _exportDashboard(context),
                  icon: const Icon(Icons.download_rounded, size: 18),
                  label: const Text('Export Report'),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),
            _buildAttendanceChart(context),
          ],
        ),
      ),
    );
  }

  Future<void> _exportDashboard(BuildContext context) async {
    if (_isExporting) return;
    _isExporting = true;

    final settings = context.read<SchoolSettingsProvider>();
    try {
      final result = await PdfService.generateDashboardSummary(
        statistics: {
          'Students': '${context.read<StudentProvider>().totalStudents}',
          'Teachers': '${context.read<TeacherProvider>().totalTeachers}',
          'Classes': '${context.read<ClassProvider>().totalClasses}',
          'Paid Revenue': context
              .read<SchoolFeeProvider>()
              .paidRevenue
              .toStringAsFixed(2),
          'Generated': DateTime.now().toString(),
        },
        schoolName: settings.schoolName,
        schoolAddress: settings.schoolAddress,
        schoolPhone: settings.schoolPhone,
        logoBytes: settings.schoolLogoBytes,
      );

      if (!context.mounted) return;
      if (result == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Export cancelled')),
        );
        return;
      }

      _showSavedPdfDialog(context, result);
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Export failed: $error')),
      );
    } finally {
      _isExporting = false;
    }
  }

  void _showSavedPdfDialog(BuildContext context, PdfSaveResult result) {
    PdfOutputService.showSavedSnackBar(context, result);
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Report saved'),
        content: SelectableText(result.filePath),
        actions: [
          TextButton.icon(
            onPressed: () => PdfOutputService.openFolder(result.folderPath),
            icon: const Icon(Icons.folder_open),
            label: const Text('Open Folder'),
          ),
          TextButton.icon(
            onPressed: () => PdfOutputService.openFile(result.filePath),
            icon: const Icon(Icons.picture_as_pdf),
            label: const Text('Open File'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Done'),
          ),
        ],
      ),
    );
  }

  Widget _buildAttendanceChart(BuildContext context) {
    final bars = [
      (label: 'Mon', value: 0.82, color: AppTheme.primaryBlue),
      (label: 'Tue', value: 0.88, color: AppTheme.accentTeal),
      (label: 'Wed', value: 0.74, color: AppTheme.warning),
      (label: 'Thu', value: 0.91, color: AppTheme.secondaryIndigo),
      (label: 'Fri', value: 0.86, color: AppTheme.success),
    ];

    return Container(
      height: 220,
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 12),
      decoration: BoxDecoration(
        gradient: AppTheme.surfaceGradient,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppTheme.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: bars
            .map(
              (bar) => Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Align(
                          alignment: Alignment.bottomCenter,
                          child: TweenAnimationBuilder<double>(
                            tween: Tween(begin: 0, end: bar.value),
                            duration: const Duration(milliseconds: 900),
                            curve: Curves.easeOutCubic,
                            builder: (context, value, _) {
                              return FractionallySizedBox(
                                heightFactor: value,
                                widthFactor: 1,
                                alignment: Alignment.bottomCenter,
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    color: bar.color,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        bar.label,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ),
            )
            .toList(),
      ),
    );
  }

  Widget _buildNoticesCard(BuildContext context) {
    final notices = context.watch<NoticeProvider>().notices.take(5).toList();
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Notices',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: AppSpacing.lg),
            if (notices.isEmpty)
              const Text(
                'No notices yet',
                style: TextStyle(color: AppTheme.textSecondary),
              )
            else
              ...notices.map(
                (n) => _buildActivityItem(
                  context,
                  n.title ?? 'Notice',
                  n.createdDate?.split('T').first ?? '',
                  Icons.description_outlined,
                  AppTheme.info,
                ),
              ),
          ],
        ),
      ),
    );
  }


  Widget _buildRecentActivity(BuildContext context) {
    final studentProvider = context.watch<StudentProvider>();
    final recent = studentProvider.students.take(8).toList();
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Text(
              'Recent Student Admissions',
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
            ),
          ),
          OverflowFix.scrollableTable(
            context: context,
            child: Container(
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Theme.of(context).dividerColor),
              ),
              child: Column(
                children: [
                  const DataTableHeader(
                    columns: ['Student Name', 'ID', 'Class', 'Status'],
                  ),
                  if (recent.isEmpty)
                    const EmptyState(
                      icon: Icons.school,
                      title: 'No students',
                      message: 'Add students to see them here',
                    )
                  else
                    ...List.generate(recent.length, (i) {
                      final s = recent[i];
                      return DataTableRow(
                        isEven: i.isOdd,
                        values: [
                          studentProvider.fullName(s),
                          s.admissionNo ?? s.studentId ?? '-',
                          studentProvider.classLabel(s),
                          studentProvider.statusLabel(s),
                        ],
                      );
                    }),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
        ],
      ),
    );
  }

  Widget _buildActivityItem(
    BuildContext context,
    String title,
    String time,
    IconData icon,
    Color color,
  ) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.sm),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 16),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                Text(
                  time,
                  style: TextStyle(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.62),
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

}
