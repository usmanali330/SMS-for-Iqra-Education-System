import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../themes/app_theme.dart';
import '../../themes/app_colors.dart';
import '../../utils/utils.dart';
import '../../providers/providers.dart';
import '../../widgets/widgets.dart';

class ParentAttendanceScreen extends StatelessWidget {
  const ParentAttendanceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final parentProvider = context.watch<ParentPortalProvider>();
    final attendanceRecords = parentProvider.attendanceRecords;
    final isMobile = ResponsiveSize.isMobile(context);

    final totalDays = attendanceRecords.length;
    final presentDays = attendanceRecords.where((r) => r.status == 'Present' || r.status == 'Late').length;
    final absentDays = attendanceRecords.where((r) => r.status == 'Absent').length;
    final attendancePercentage = totalDays > 0 ? (presentDays / totalDays) * 100 : 0;

    return Scaffold(
      body: SingleChildScrollView(
        padding: EdgeInsets.all(isMobile ? 16 : 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const ModuleHeader(
              title: 'Child Attendance',
              subtitle: 'Monitor your child\'s attendance record and consistency',
            ),
            const SizedBox(height: 32),

            // Statistics Cards
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: isMobile ? 2 : 4,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: isMobile ? 1.0 : 1.3,
              children: [
                _StatCard(
                  title: 'Attendance %',
                  value: '${attendancePercentage.toStringAsFixed(1)}%',
                  icon: Icons.pie_chart_rounded,
                  gradient: AppColors.primaryGradient,
                ),
                _StatCard(
                  title: 'Present',
                  value: '$presentDays',
                  icon: Icons.check_circle_rounded,
                  gradient: AppColors.successGradient,
                ),
                _StatCard(
                  title: 'Absent',
                  value: '$absentDays',
                  icon: Icons.cancel_rounded,
                  gradient: AppColors.dangerGradient,
                ),
                _StatCard(
                  title: 'Total Days',
                  value: '$totalDays',
                  icon: Icons.calendar_today_rounded,
                  gradient: AppColors.infoGradient,
                ),
              ],
            ),
            const SizedBox(height: 40),

            // Attendance Records
            Text(
              'Attendance History',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.5,
                  ),
            ),
            const SizedBox(height: 16),

            if (attendanceRecords.isEmpty)
              const EmptyState(
                icon: Icons.inbox_rounded,
                title: 'No attendance records',
                message: 'Records will appear here once the attendance is marked for this child.',
              )
            else
              ...attendanceRecords.map((record) => _AttendanceRecordCard(record: record)),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Gradient gradient;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.gradient,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(24),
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
                fontSize: 24,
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

class _AttendanceRecordCard extends StatelessWidget {
  final dynamic record;

  const _AttendanceRecordCard({required this.record});

  @override
  Widget build(BuildContext context) {
    Color statusColor;
    IconData statusIcon;

    switch (record.status.toLowerCase()) {
      case 'present':
        statusColor = AppColors.success;
        statusIcon = Icons.check_circle_rounded;
        break;
      case 'absent':
        statusColor = AppColors.error;
        statusIcon = Icons.cancel_rounded;
        break;
      case 'late':
        statusColor = AppColors.warning;
        statusIcon = Icons.schedule_rounded;
        break;
      default:
        statusColor = AppColors.textSecondary;
        statusIcon = Icons.help_rounded;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: statusColor.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(statusIcon, color: statusColor, size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    DateFormat('EEEE, MMM dd, yyyy').format(record.date),
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  if (record.subject != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      'Subject: ${record.subject}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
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
                record.status.toUpperCase(),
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
      ),
    );
  }
}

