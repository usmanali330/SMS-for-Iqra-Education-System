import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../themes/app_theme.dart';
import '../../themes/app_colors.dart';
import '../../utils/utils.dart';
import '../../providers/providers.dart' hide TimetableProvider;
import '../../providers/subject_provider.dart';
import '../../providers/class_provider.dart';
import '../../providers/timetable_provider.dart';
import '../../models/timetable_model.dart';
import '../../widgets/reminder_widget.dart';

class TeacherDashboardScreen extends StatelessWidget {
  const TeacherDashboardScreen({super.key});

  String _getSubjectName(BuildContext context, int subjectId) {
    final subjects = context.read<SubjectProvider>().subjects;
    final subject = subjects.where((s) => s.id == subjectId).firstOrNull;
    return subject?.subjectName ?? 'Subject $subjectId';
  }

  String _getClassName(BuildContext context, int classId) {
    final classes = context.read<ClassProvider>().classes;
    final cls = classes.where((c) => c.id == classId).firstOrNull;
    if (cls == null) return 'Class $classId';
    return '${cls.className}${cls.section != null ? ' - ${cls.section}' : ''}';
  }

  @override
  Widget build(BuildContext context) {
    final teacherProvider = context.watch<TeacherPortalProvider>();
    final timetableProvider = context.watch<TimetableProvider>();
    final classProvider = context.watch<ClassProvider>(); // Rebuild on class data
    final subjectProvider = context.watch<SubjectProvider>(); // Rebuild on subject data
    final isMobile = ResponsiveSize.isMobile(context);
    final isTablet = ResponsiveSize.isTablet(context);

    // Get today's classes
    final today = 'Monday'; // In real app, use DateTime.now()
    final todayClasses = timetableProvider.timetable.where((e) => e.day == today).toList();

    return Scaffold(
      body: SingleChildScrollView(
        padding: EdgeInsets.all(isMobile ? 16 : 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Welcome Header
            Container(
              padding: EdgeInsets.all(isMobile ? 20 : 32),
              decoration: BoxDecoration(
                gradient: AppColors.teacherGradient,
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
                      Icons.person_rounded,
                      size: isMobile ? 30 : 40,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(width: isMobile ? 16 : 20),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Welcome, Teacher!',
                          style: TextStyle(
                            fontSize: isMobile ? 20 : 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'You have ${todayClasses.length} classes today',
                          style: TextStyle(
                            fontSize: isMobile ? 12 : 14,
                            color: Colors.white.withValues(alpha: 0.9),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (!isMobile && !isTablet)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.calendar_today_rounded, size: 16, color: Colors.white),
                          SizedBox(width: 8),
                          Text(
                            'Today\'s Schedule',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // Quick Actions
            Text(
              'Quick Actions',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: isMobile ? 2 : 4,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: isMobile ? 1.1 : 1.4,
              children: [
                _QuickActionCard(
                  title: 'Mark Attendance',
                  icon: Icons.how_to_reg_rounded,
                  gradient: AppColors.successGradient,
                  onTap: () {
                    context.go('/teacher-attendance');
                  },
                ),
                _QuickActionCard(
                  title: 'View Timetable',
                  icon: Icons.calendar_today_rounded,
                  gradient: AppColors.infoGradient,
                  onTap: () {
                    context.go('/timetable');
                  },
                ),
                _QuickActionCard(
                  title: 'Notifications',
                  icon: Icons.notifications_rounded,
                  gradient: AppColors.adminGradient,
                  onTap: () {
                    context.go('/notification');
                  },
                ),
                _QuickActionCard(
                  title: 'Reminders',
                  icon: Icons.schedule_rounded,
                  gradient: AppColors.teacherGradient,
                  onTap: () {
                    context.go('/reminder');
                  },
                ),
              ],
            ),
            const SizedBox(height: 32),

            // Today's Classes & Statistics
            if (!isMobile)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 2,
                    child: _buildTodayClasses(context, todayClasses),
                  ),
                  const SizedBox(width: 24),
                  Expanded(
                    child: Column(
                      children: [
                        _buildAttendanceSummary(context, teacherProvider),
                        const SizedBox(height: 24),
                        const ReminderWidget(userRole: 'Teacher'),
                      ],
                    ),
                  ),
                ],
              )
            else
              Column(
                children: [
                  _buildTodayClasses(context, todayClasses),
                  const SizedBox(height: 24),
                  _buildAttendanceSummary(context, teacherProvider),
                  const SizedBox(height: 24),
                  const ReminderWidget(userRole: 'Teacher'),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildTodayClasses(BuildContext context, List<TimetableModel> todayClasses) {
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
              const Icon(Icons.class_rounded, color: AppTheme.primaryBlue),
              const SizedBox(width: 12),
              Text(
                'Today\'s Classes',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (todayClasses.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(40),
                child: Text(
                  'No classes scheduled for today',
                  style: TextStyle(color: AppTheme.textSecondary),
                ),
              ),
            )
          else
            ...todayClasses.map((entry) => Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryBlueLight.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppTheme.primaryBlue.withValues(alpha: 0.2),
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppTheme.primaryBlue.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          entry.startTime,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppTheme.primaryBlue,
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _getSubjectName(context, entry.subjectId),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _getClassName(context, entry.classId),
                              style: const TextStyle(
                                fontSize: 14,
                                color: AppTheme.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                )),
        ],
      ),
    );
  }

  Widget _buildAttendanceSummary(BuildContext context, TeacherPortalProvider provider) {
    final totalStudents = provider.myStudents.length;
    final todayAttendance = provider.attendanceRecords.length;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppColors.shadowMd,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.analytics_rounded, color: AppColors.warning),
              const SizedBox(width: 12),
              Text(
                'Statistics',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          _StatItem(
            icon: Icons.people_rounded,
            label: 'My Students',
            value: '$totalStudents',
            color: AppColors.info,
          ),
          const SizedBox(height: 16),
          _StatItem(
            icon: Icons.check_circle_rounded,
            label: 'Attendance Marked',
            value: '$todayAttendance',
            color: AppColors.success,
          ),
          const SizedBox(height: 16),
          _StatItem(
            icon: Icons.book_rounded,
            label: 'Assigned Subjects',
            value: '${provider.timetableEntries.map((e) => e.subject).toSet().length}',
            color: AppColors.accentViolet,
          ),
        ],
      ),
    );
  }
}

class _QuickActionCard extends StatefulWidget {
  final String title;
  final IconData icon;
  final Gradient gradient;
  final VoidCallback onTap;

  const _QuickActionCard({
    required this.title,
    required this.icon,
    required this.gradient,
    required this.onTap,
  });

  @override
  State<_QuickActionCard> createState() => _QuickActionCardState();
}

class _QuickActionCardState extends State<_QuickActionCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: widget.gradient,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: _isHovered ? 0.3 : 0.15),
                blurRadius: _isHovered ? 20 : 12,
                offset: Offset(0, _isHovered ? 8 : 4),
              ),
            ],
          ),
          transform: Matrix4.diagonal3Values(
            _isHovered ? 1.05 : 1.0,
            _isHovered ? 1.05 : 1.0,
            1.0,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(widget.icon, color: Colors.white, size: 32),
              const SizedBox(height: 8),
              Text(
                widget.title,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _StatItem({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: color, size: 24),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppTheme.textSecondary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
