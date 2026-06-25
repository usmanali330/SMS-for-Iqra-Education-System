import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../themes/app_theme.dart';
import '../../utils/utils.dart';
import '../../providers/providers.dart' hide TimetableProvider, NoticeProvider;
import '../../providers/timetable_provider.dart';
import '../../providers/notice_provider.dart';
import '../../providers/subject_provider.dart';
import '../../themes/app_colors.dart';
import '../../models/notice_model.dart';
import '../../models/timetable_model.dart';
import '../../widgets/reminder_widget.dart';

class StudentDashboardScreen extends StatelessWidget {
  const StudentDashboardScreen({super.key});

  String _getSubjectName(BuildContext context, int subjectId) {
    final subjects = context.read<SubjectProvider>().subjects;
    final subject = subjects.where((s) => s.id == subjectId).firstOrNull;
    return subject?.subjectName ?? 'Subject $subjectId';
  }

  @override
  Widget build(BuildContext context) {
    final studentProvider = context.watch<StudentPortalProvider>();
    final subjectProvider = context.watch<SubjectProvider>(); // Trigger rebuild on subject changes
    final student = studentProvider.currentStudent;
    final isMobile = ResponsiveSize.isMobile(context);
    final isTablet = ResponsiveSize.isTablet(context);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SingleChildScrollView(
        padding: EdgeInsets.all(isMobile ? 12 : (isTablet ? 16 : 24)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Welcome Header
            Container(
              padding: EdgeInsets.all(isMobile ? 16 : (isTablet ? 24 : 32)),
              decoration: BoxDecoration(
                gradient: AppColors.studentGradient,
                borderRadius: BorderRadius.circular(20),
                boxShadow: AppColors.shadowLg,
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
                      Icons.school_rounded,
                      size: isMobile ? 30 : 40,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Welcome back, ${student?.name ?? 'Student'}!',
                          style: TextStyle(
                            fontSize: isMobile ? 18 : 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${student?.className} - Section ${student?.section}',
                          style: TextStyle(
                            fontSize: isMobile ? 12 : 14,
                            color: Colors.white.withValues(alpha: 0.9),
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
            const SizedBox(height: 24),

            // Quick Statistics
            Text(
              'Quick Statistics',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: isMobile ? 2 : (isTablet ? 3 : 4),
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: isMobile ? 1.0 : (isTablet ? 1.3 : 1.5),
              children: [
                _StatCard(
                  title: 'Attendance',
                  value: '${studentProvider.attendancePercentage.toStringAsFixed(1)}%',
                  icon: Icons.how_to_reg_rounded,
                  color: AppColors.success,
                  gradient: AppColors.successGradient,
                ),
                _StatCard(
                  title: 'GPA',
                  value: studentProvider.gpa.toStringAsFixed(2),
                  icon: Icons.grade_rounded,
                  color: AppColors.info,
                  gradient: AppColors.infoGradient,
                ),
                _StatCard(
                  title: 'Subjects',
                  value: '${studentProvider.grades.map((g) => g.subject).toSet().length}',
                  icon: Icons.book_rounded,
                  color: AppColors.accentViolet,
                  gradient: AppColors.violetGradient,
                ),
                _StatCard(
                  title: 'Fee Status',
                  value: studentProvider.feeStatus,
                  icon: Icons.account_balance_wallet_rounded,
                  color: studentProvider.feeStatus == 'Paid'
                      ? AppColors.success
                      : AppColors.error,
                  gradient: studentProvider.feeStatus == 'Paid'
                      ? AppColors.successGradient
                      : AppColors.dangerGradient,
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Today's Schedule & Upcoming Exams
            if (!isMobile && !isTablet)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _buildTodaySchedule(context),
                  ),
                  const SizedBox(width: 24),
                  Expanded(
                    child: _buildUpcomingExams(context),
                  ),
                ],
              )
            else
              Column(
                children: [
                  _buildTodaySchedule(context),
                  const SizedBox(height: 16),
                  _buildUpcomingExams(context),
                ],
              ),
            const SizedBox(height: 24),

            // Latest Notices
            _buildLatestNotices(context),
            const SizedBox(height: 24),

            // Reminders Widget
            const ReminderWidget(userRole: 'Student'),
          ],
        ),
      ),
    );
  }

  Widget _buildTodaySchedule(BuildContext context) {
    final timetableProvider = context.watch<TimetableProvider>();
    final today = 'Monday'; // In real app, use DateTime.now()
    final todayClasses = timetableProvider.timetable.where((e) => e.day == today).toList();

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
              Icon(Icons.calendar_today_rounded, color: AppTheme.primaryBlue),
              const SizedBox(width: 12),
              Text(
                'Today\'s Schedule',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (todayClasses.isEmpty)
            const Center(
              child: Text(
                'No classes scheduled for today',
                style: TextStyle(color: AppTheme.textSecondary),
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: todayClasses.length,
              separatorBuilder: (context, index) => const Divider(height: 20),
              itemBuilder: (context, index) {
                final entry = todayClasses[index];
                return Row(
                  children: [
                    Container(
                      width: 60,
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryBlue.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Column(
                        children: [
                          Text(
                            entry.startTime,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.primaryBlue,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _getSubjectName(context, entry.subjectId),
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          Text(
                            'Room: ${entry.roomNo ?? 'N/A'}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppTheme.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
        ],
      ),
    );
  }

  Widget _buildUpcomingExams(BuildContext context) {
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
              const Icon(Icons.assignment_rounded, color: AppTheme.warningOrange),
              const SizedBox(width: 12),
              Text(
                'Upcoming Exams',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Center(
            child: Text(
              'No upcoming exams',
              style: TextStyle(color: AppTheme.textSecondary),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLatestNotices(BuildContext context) {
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
                'Latest Notices',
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
                        ),
                      ],
                    ),
                  ),
                )),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;
  final Gradient gradient;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
    required this.gradient,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.3),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.25),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: Colors.white, size: 24),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                title,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.white.withValues(alpha: 0.9),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
