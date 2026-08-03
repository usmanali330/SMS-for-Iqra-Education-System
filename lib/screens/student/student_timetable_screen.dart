import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../themes/app_theme.dart';
import '../../utils/utils.dart';
import '../../providers/providers.dart' hide TimetableProvider;
import '../../providers/timetable_provider.dart';
import '../../providers/subject_provider.dart';
import '../../providers/teacher_provider.dart';
import '../../models/timetable_model.dart';

class StudentTimetableScreen extends StatefulWidget {
  const StudentTimetableScreen({super.key});

  @override
  State<StudentTimetableScreen> createState() => _StudentTimetableScreenState();
}

class _StudentTimetableScreenState extends State<StudentTimetableScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final student = context.read<StudentPortalProvider>().currentStudent;
      if (student?.classId != null) {
        context.read<TimetableProvider>().fetchTimetableByClass(student!.classId!);
      }
    });
  }

  String _getSubjectName(int subjectId) {
    final subjects = context.read<SubjectProvider>().subjects;
    final subject = subjects.where((s) => s.id == subjectId).firstOrNull;
    return subject?.subjectName ?? 'Subject $subjectId';
  }

  String _getTeacherName(int? teacherId) {
    if (teacherId == null) return 'N/A';
    final teachers = context.read<TeacherProvider>().teachers;
    final teacher = teachers.where((t) => t.id == teacherId).firstOrNull;
    return teacher?.name ?? 'Teacher $teacherId';
  }

  @override
  Widget build(BuildContext context) {
    final timetableProvider = context.watch<TimetableProvider>();
    final entries = timetableProvider.timetable;
    final isMobile = ResponsiveSize.isMobile(context);

    final days = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday'];
    // Extract unique start times from entries to build the grid rows, or fallback to default periods
    final periods = entries.map((e) => e.startTime).toSet().toList()..sort();
    if (periods.isEmpty) {
      periods.addAll(['08:00', '09:00', '10:00', '11:00', '12:00']);
    }
    
    final today = DateFormat('EEEE').format(DateTime.now());

    return Scaffold(
      body: timetableProvider.isLoading 
        ? const Center(child: CircularProgressIndicator())
        : RefreshIndicator(
            onRefresh: () async {
              final student = context.read<StudentPortalProvider>().currentStudent;
              if (student?.classId != null) {
                await context.read<TimetableProvider>().fetchTimetableByClass(student!.classId!);
              }
            },
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.all(isMobile ? 16 : 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          gradient: AppTheme.primaryGradient,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.calendar_today_rounded,
                          color: Colors.white,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Weekly Timetable',
                              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Your class schedule for this week',
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: AppTheme.textSecondary,
                                  ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Timetable Grid
                  if (entries.isEmpty)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 40),
                        child: Text('No timetable entries found.'),
                      ),
                    )
                  else if (isMobile)
                    _buildMobileTimetable(context, entries, days, periods, today)
                  else
                    _buildDesktopTimetable(context, entries, days, periods, today),
                ],
              ),
            ),
          ),
    );
  }

  Widget _buildDesktopTimetable(
    BuildContext context,
    List<TimetableModel> entries,
    List<String> days,
    List<String> periods,
    String today,
  ) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 900),
        child: DataTable(
          headingRowColor: WidgetStateProperty.all(AppTheme.primaryBlue),
          headingTextStyle: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
          dataRowMinHeight: 60.0,
          dataRowMaxHeight: 80.0,
          columns: [
            const DataColumn(
              label: Text('Time'),
            ),
            ...days.map(
              (day) => DataColumn(
                label: Text(
                  day,
                  style: TextStyle(
                    color: day == today ? Colors.yellow : Colors.white,
                    fontWeight: day == today ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
              ),
            ),
          ],
          rows: periods.map((period) {
            return DataRow(
              cells: [
                DataCell(
                  Text(
                    period,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                ...days.map((day) {
                  final timetableEntry = entries.where(
                        (e) => e.day == day && e.startTime == period,
                      ).firstOrNull;

                  return DataCell(
                    Container(
                      width: 140,
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: timetableEntry != null
                            ? AppTheme.primaryBlueLight.withValues(alpha: 0.1)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: timetableEntry != null
                          ? Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  _getSubjectName(timetableEntry.subjectId),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  _getTeacherName(timetableEntry.teacherId),
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: AppTheme.textSecondary,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                if (timetableEntry.roomNo != null) ...[
                                  const SizedBox(height: 4),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppTheme.warningOrange.withValues(alpha: 0.2),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      timetableEntry.roomNo!,
                                      style: const TextStyle(
                                        fontSize: 10,
                                        color: AppTheme.warningOrange,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            )
                          : const Text(
                              '-',
                              style: TextStyle(color: AppTheme.textSecondary),
                            ),
                    ),
                  );
                }),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildMobileTimetable(
    BuildContext context,
    List<TimetableModel> entries,
    List<String> days,
    List<String> periods,
    String today,
  ) {
    return Column(
      children: days.map((day) {
        final dayEntries = entries.where((e) => e.day == day).toList();
        if (dayEntries.isEmpty) return const SizedBox.shrink();
        final isToday = day == today;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
              decoration: BoxDecoration(
                color: isToday ? AppTheme.primaryBlue : Colors.transparent,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.calendar_today_rounded,
                    size: 18,
                    color: isToday ? Colors.white : AppTheme.primaryBlue,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    day,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: isToday ? Colors.white : AppTheme.textDark,
                    ),
                  ),
                  if (isToday) ...[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Text(
                        'Today',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 12),
            ...dayEntries.map((entry) {
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppTheme.border,
                    width: 1,
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryBlueLight.withValues(alpha: 0.2),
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
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _getSubjectName(entry.subjectId),
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _getTeacherName(entry.teacherId),
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppTheme.textSecondary,
                            ),
                          ),
                          if (entry.roomNo != null)
                            Text(
                              'Room: ${entry.roomNo}',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppTheme.warningOrange,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }),
            const SizedBox(height: 16),
          ],
        );
      }).toList(),
    );
  }
}
