import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../themes/app_colors.dart';
import '../../utils/utils.dart';
import '../../providers/providers.dart';
import '../../models/models.dart';
import '../../widgets/widgets.dart';

class ParentGradesScreen extends StatelessWidget {
  const ParentGradesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final parentProvider = context.watch<ParentPortalProvider>();
    final grades = parentProvider.grades;
    final isMobile = ResponsiveSize.isMobile(context);

    // Group grades by exam
    final examGroups = <String, List<Grade>>{};
    for (var grade in grades) {
      examGroups.putIfAbsent(grade.examName, () => []).add(grade);
    }

    return Scaffold(
      body: SingleChildScrollView(
        padding: EdgeInsets.all(isMobile ? 16 : 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const ModuleHeader(
              title: 'Academic Grades',
              subtitle: 'Monitor your child\'s performance across different subjects',
            ),
            const SizedBox(height: 32),

            if (grades.isEmpty)
              const EmptyState(
                icon: Icons.grade_rounded,
                title: 'No grades available yet',
                message: 'Grades will be updated once examinations are completed and results are published.',
              )
            else
              ...examGroups.entries.map((entry) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      entry.key,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w900,
                            letterSpacing: -0.5,
                          ),
                    ),
                    const SizedBox(height: 20),
                    ...entry.value.map((grade) => _GradeCard(grade: grade)),
                    const SizedBox(height: 32),
                  ],
                );
              }),
          ],
        ),
      ),
    );
  }
}

class _GradeCard extends StatelessWidget {
  final Grade grade;

  const _GradeCard({required this.grade});

  @override
  Widget build(BuildContext context) {
    final percentage = grade.percentage;
    final isExcellent = percentage >= 90;
    final isGood = percentage >= 75 && percentage < 90;
    final isAverage = percentage >= 60 && percentage < 75;

    Color iconColor;
    IconData statusIcon;

    if (isExcellent) {
      iconColor = AppColors.success;
      statusIcon = Icons.stars_rounded;
    } else if (isGood) {
      iconColor = AppColors.info;
      statusIcon = Icons.thumb_up_rounded;
    } else if (isAverage) {
      iconColor = AppColors.warning;
      statusIcon = Icons.trending_up_rounded;
    } else {
      iconColor = AppColors.error;
      statusIcon = Icons.warning_rounded;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: iconColor.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.book_rounded,
                    color: iconColor,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        grade.subject,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Grade: ${grade.grade}',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontSize: 14,
                          color: iconColor,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: iconColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(statusIcon, size: 16, color: iconColor),
                      const SizedBox(width: 6),
                      Text(
                        grade.remark,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          fontWeight: FontWeight.w900,
                          color: iconColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Marks: ${grade.obtainedMarks.toStringAsFixed(1)} / ${grade.totalMarks.toStringAsFixed(1)}',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    Text(
                      '${percentage.toStringAsFixed(1)}%',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w900,
                        color: iconColor,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: percentage / 100,
                    backgroundColor: AppColors.gray200,
                    valueColor: AlwaysStoppedAnimation<Color>(iconColor),
                    minHeight: 10,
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
