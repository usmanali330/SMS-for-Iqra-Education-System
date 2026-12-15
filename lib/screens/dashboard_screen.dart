import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../providers/providers.dart' hide NoticeProvider;
import '../providers/attendance_provider.dart';
import '../providers/class_provider.dart';
import '../providers/fee_provider.dart';
import '../providers/notice_provider.dart';
import '../providers/student_provider.dart';
import '../providers/teacher_provider.dart';
import '../themes/app_theme.dart';
import '../themes/app_tokens.dart';
import '../utils/utils.dart';
import '../widgets/widgets.dart';
import '../services/pdf_service.dart';
import '../services/pdf_output_service.dart';
import '../services/task_inquiry_service.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  static bool _isExporting = false;

  @override
  Widget build(BuildContext context) {
    final userProvider = context.watch<UserProvider>();
    final user = userProvider.currentUser;
    final String schoolName = context
        .watch<SchoolSettingsProvider>()
        .schoolName;
    final padding = ResponsiveSize.isMobile(context)
        ? AppSpacing.lg
        : AppTokens.desktopPagePadding;

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: EdgeInsets.all(padding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ModuleHeader(
            title: schoolName,
            subtitle: 'Welcome back, here\'s what\'s happening today.',
          ),
          const SizedBox(height: AppSpacing.xl),
          _buildAdminStatsGrid(context),
          const SizedBox(height: AppSpacing.xl),
          const _AdminWorkAlerts(),
          const SizedBox(height: AppSpacing.xl),
          _buildAdminMainContent(context, user),
        ],
      ),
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
          prefix: '${context.watch<SchoolSettingsProvider>().currencySymbol} ',
          suffix: 'M',
          onTap: () => context.push('/accounting'),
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
        schoolName: settings.documentSchoolName,
        schoolAddress: settings.schoolAddress,
        schoolPhone: settings.schoolPhone,
        logoBytes: settings.schoolLogoBytes,
      );

      if (!context.mounted) return;
      if (result == null) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Export cancelled')));
        return;
      }

      _showSavedPdfDialog(context, result);
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not export the report. Please try again.'),
        ),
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
    final summaries = context.watch<AttendanceProvider>().recentSchoolSummary;
    final bars = summaries.map((summary) {
      final date = DateTime.tryParse(
        '${summary.date.substring(6, 10)}-'
        '${summary.date.substring(3, 5)}-'
        '${summary.date.substring(0, 2)}',
      );
      final weekday = date == null
          ? summary.date
          : const [
              'Mon',
              'Tue',
              'Wed',
              'Thu',
              'Fri',
              'Sat',
              'Sun',
            ][date.weekday - 1];
      return (
        label: weekday,
        value: summary.attendanceRate,
        total: summary.totalCount,
        color: AppTheme.primaryBlue,
      );
    }).toList();

    if (bars.every((bar) => bar.total == 0)) {
      return Container(
        height: 180,
        width: double.infinity,
        alignment: Alignment.center,
        padding: const EdgeInsets.all(AppTokens.space24),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(AppTokens.radius12),
          border: Border.all(color: Theme.of(context).dividerColor),
        ),
        child: Text(
          'Attendance records from the last five days will appear here.',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      );
    }

    return Container(
      height: 220,
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(
        AppTokens.space16,
        AppTokens.space16,
        AppTokens.space16,
        AppTokens.space12,
      ),
      decoration: BoxDecoration(
        gradient: AppTheme.surfaceGradient,
        borderRadius: BorderRadius.circular(AppTokens.radius12),
        border: Border.all(color: AppTheme.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: bars
            .map(
              (bar) => Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppTokens.space8,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Align(
                          alignment: Alignment.bottomCenter,
                          child: TweenAnimationBuilder<double>(
                            tween: Tween(
                              begin: 0,
                              end: bar.value.clamp(0.0, 1.0),
                            ),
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
                                    borderRadius: BorderRadius.circular(
                                      AppTokens.radius10,
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        '${bar.label}\n${bar.total == 0 ? '—' : '${(bar.value * 100).round()}%'}',
                        textAlign: TextAlign.center,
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
    final isMobile = ResponsiveSize.isMobile(context);
    final columns = isMobile
        ? const ['Student', 'Class']
        : const ['Student Name', 'ID', 'Class', 'Status'];
    final columnWidths = isMobile
        ? const [180.0, 120.0]
        : const [176.0, 104.0, 116.0, 92.0];
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Text(
              'Recent Student Admissions',
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
            ),
          ),
          LayoutBuilder(
            builder: (context, constraints) {
              final tableMinWidth = isMobile
                  ? 320.0
                  : columnWidths.reduce((a, b) => a + b) + 24;
              final tableWidth =
                  constraints.maxWidth.isFinite &&
                      constraints.maxWidth > tableMinWidth
                  ? constraints.maxWidth
                  : tableMinWidth;
              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minWidth: tableWidth,
                    maxWidth: tableWidth,
                  ),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardColor,
                      borderRadius: BorderRadius.circular(AppTokens.radius12),
                      border: Border.all(color: Theme.of(context).dividerColor),
                    ),
                    child: Column(
                      children: [
                        DataTableHeader(
                          columns: columns,
                          columnWidths: columnWidths,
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
                            final values = isMobile
                                ? [
                                    studentProvider.fullName(s),
                                    studentProvider.classLabel(s),
                                  ]
                                : [
                                    studentProvider.fullName(s),
                                    s.admissionNo ?? s.studentId ?? '-',
                                    studentProvider.classLabel(s),
                                    studentProvider.statusLabel(s),
                                  ];
                            return DataTableRow(
                              isEven: i.isOdd,
                              values: values,
                              columnWidths: columnWidths,
                            );
                          }),
                      ],
                    ),
                  ),
                ),
              );
            },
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
                    fontSize: AppTokens.font13,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                Text(
                  time,
                  style: TextStyle(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.62),
                    fontSize: AppTokens.font12,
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

class _AdminWorkAlerts extends StatelessWidget {
  const _AdminWorkAlerts();

  @override
  Widget build(
    BuildContext context,
  ) => FutureBuilder<List<List<Map<String, Object?>>>>(
    future: Future.wait([
      TaskInquiryService().dueTasks(),
      TaskInquiryService().dueFollowups(),
    ]),
    builder: (context, snapshot) {
      if (snapshot.hasError) return const SizedBox.shrink();
      if (!snapshot.hasData) return const SizedBox.shrink();
      final overdue = snapshot.data![0];
      final followups = snapshot.data![1];
      if (overdue.isEmpty && followups.isEmpty) return const SizedBox.shrink();
      return Wrap(
        spacing: AppSpacing.md,
        runSpacing: AppSpacing.md,
        children: [
          if (overdue.isNotEmpty)
            SizedBox(
              width: 360,
              child: Card(
                color: Theme.of(context).colorScheme.errorContainer,
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.warning_amber_rounded),
                      title: Text(
                        '${overdue.length} overdue task${overdue.length == 1 ? '' : 's'}',
                      ),
                      onTap: () => context.push('/administrator/tasks-duties'),
                    ),
                    ...overdue
                        .take(3)
                        .map(
                          (task) => ListTile(
                            dense: true,
                            title: Text(task['title'] as String),
                            subtitle: Text(
                              'Due ${task['due_date']} · ${task['staff_name'] ?? 'Unassigned'}',
                            ),
                          ),
                        ),
                  ],
                ),
              ),
            ),
          if (followups.isNotEmpty)
            SizedBox(
              width: 360,
              child: Card(
                color: Theme.of(context).colorScheme.tertiaryContainer,
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.notifications_active_outlined),
                      title: Text(
                        '${followups.length} follow-up${followups.length == 1 ? '' : 's'} due',
                      ),
                      onTap: () =>
                          context.push('/administrator/admission-inquiries'),
                    ),
                    ...followups
                        .take(3)
                        .map(
                          (inquiry) => ListTile(
                            dense: true,
                            title: Text(inquiry['student_name'] as String),
                            subtitle: Text(
                              'Due ${inquiry['next_follow_up_date']} · ${inquiry['phone'] ?? 'No phone'}',
                            ),
                          ),
                        ),
                  ],
                ),
              ),
            ),
        ],
      );
    },
  );
}
