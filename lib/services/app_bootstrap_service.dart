import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/accounting_provider.dart';
import '../providers/attendance_provider.dart';
import '../providers/class_provider.dart';
import '../providers/exam_provider.dart';
import '../providers/fee_provider.dart';
import '../providers/notice_provider.dart';
import '../providers/providers.dart' hide NoticeProvider, TimetableProvider;
import '../providers/student_provider.dart';
import '../providers/subject_provider.dart';
import '../providers/teacher_provider.dart';
import 'model_mappers.dart';

/// Loads summary counts and lightweight data on startup (no full table scans).
class AppBootstrapService {
  static Future<void> loadCoreData(BuildContext context) async {
    final futures = <Future>[
      context.read<StudentProvider>().fetchSummary(),
      context.read<TeacherProvider>().fetchSummary(),
      context.read<ClassProvider>().fetchClasses(),
      context.read<SchoolFeeProvider>().fetchSummary(),
      context.read<AttendanceProvider>().loadRecentSchoolSummary(),
      context.read<AccountingProvider>().fetchSalaryDashboard(),
      context.read<ExamProvider>().fetchSummary(),
      context.read<NoticeProvider>().fetchNotices(refresh: true),
      context.read<SubjectProvider>().fetchSummary(),
      context.read<NotificationProvider>().fetchSummary(),
      context.read<ReminderProvider>().loadReminders(),
      context.read<StudentProvider>().fetchStudents(refresh: true),
      _loadSettings(context),
    ];
    await Future.wait(futures);
  }

  static Future<void> _loadSettings(BuildContext context) async {
    if (context.mounted) {
      await context.read<SchoolSettingsProvider>().loadSettings();
    }
  }

  static Future<void> loadForUser(BuildContext context, User user) async {
    await loadCoreData(context);
    if (!context.mounted) return;

    final userId = int.tryParse(user.id) ?? 1;
    await context.read<NotificationProvider>().fetchNotifications(
      userId,
      role: user.role,
      refresh: true,
    );
    if (!context.mounted) return;

    _hydrateAdminPortal(context);
  }

  static void _hydrateAdminPortal(BuildContext context) {
    final classProvider = context.read<ClassProvider>();
    final studentProvider = context.read<StudentProvider>();
    context.read<AdminProvider>()
      ..setStudents(
        studentProvider.students
            .map(
              (s) =>
                  s.toPortalStudent(classLabel: studentProvider.classLabel(s)),
            )
            .toList(),
      )
      ..setTeachers(
        context
            .read<TeacherProvider>()
            .teachers
            .map((t) => t.toPortalTeacher())
            .toList(),
      )
      ..setClasses(
        classProvider.classes
            .map(
              (c) => c.toPortalClass(
                studentCount: classProvider.studentCountFor(c.id),
              ),
            )
            .toList(),
      )
      ..setSubjects(
        context
            .read<SubjectProvider>()
            .subjects
            .map((s) => s.toPortalSubject())
            .toList(),
      );
  }

}
