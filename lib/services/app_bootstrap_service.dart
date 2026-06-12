import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../providers/accounting_provider.dart';
import '../providers/attendance_provider.dart';
import '../providers/class_provider.dart';
import '../providers/exam_provider.dart';
import '../providers/fee_provider.dart';
import '../providers/notice_provider.dart';
import '../providers/notification_provider.dart';
import '../providers/providers.dart' hide FeeProvider, NotificationProvider, NoticeProvider, TimetableProvider;
import '../providers/student_provider.dart';
import '../providers/subject_provider.dart';
import '../providers/teacher_provider.dart';
import '../providers/timetable_provider.dart';
import '../repositories/settings_repository.dart';
import '../repositories/student_repository.dart';
import 'model_mappers.dart';

/// Loads summary counts and lightweight data on startup (no full table scans).
class AppBootstrapService {
  static Future<void> loadCoreData(BuildContext context) async {
    await Future.wait([
      context.read<StudentProvider>().fetchSummary(),
      context.read<TeacherProvider>().fetchSummary(),
      context.read<ClassProvider>().fetchClasses(),
      context.read<SchoolFeeProvider>().fetchSummary(),
      context.read<AccountingProvider>().fetchSalaryDashboard(),
      context.read<ExamProvider>().fetchSummary(),
      context.read<NoticeProvider>().fetchNotices(refresh: true),
      context.read<SubjectProvider>().fetchSummary(),
      context.read<NotificationProvider>().fetchSummary(),
      context.read<StudentProvider>().fetchStudents(refresh: true),
      _loadSettings(context),
    ]);
  }

  static Future<void> _loadSettings(BuildContext context) async {
    final settings = await SettingsRepository().getSettings();
    if (settings != null && context.mounted) {
      context.read<SchoolSettingsProvider>().setSettings(settings.toPortalSettings());
    }
  }

  static Future<void> loadForUser(BuildContext context, User user) async {
    await loadCoreData(context);
    if (!context.mounted) return;

    final userId = int.tryParse(user.id) ?? 1;
    await context.read<NotificationProvider>().fetchNotifications(userId);
    if (!context.mounted) return;

    switch (user.role) {
      case 'Student':
        await _hydrateStudentPortal(context, user);
      case 'Parent':
        await _hydrateParentPortal(context);
      case 'Teacher':
        await _hydrateTeacherPortal(context);
      default:
        _hydrateAdminPortal(context);
    }
  }

  static void _hydrateAdminPortal(BuildContext context) {
    final classProvider = context.read<ClassProvider>();
    final studentProvider = context.read<StudentProvider>();
    context.read<AdminProvider>()
      ..setStudents(
        studentProvider.students
            .map((s) => s.toPortalStudent(classLabel: studentProvider.classLabel(s)))
            .toList(),
      )
      ..setTeachers(
        context.read<TeacherProvider>().teachers.map((t) => t.toPortalTeacher()).toList(),
      )
      ..setClasses(
        classProvider.classes
            .map((c) => c.toPortalClass(studentCount: classProvider.studentCountFor(c.id)))
            .toList(),
      )
      ..setSubjects(
        context.read<SubjectProvider>().subjects.map((s) => s.toPortalSubject()).toList(),
      );
  }

  static Future<void> _hydrateStudentPortal(BuildContext context, User user) async {
    final studentProvider = context.read<StudentProvider>();
    final portal = context.read<StudentPortalProvider>();
    final repo = StudentRepository();

    final bySearch = await repo.searchStudents(user.username ?? '', limit: 5);
    final student = bySearch.isNotEmpty
        ? bySearch.firstWhere(
            (s) => s.id.toString() == user.id || s.studentId == user.username,
            orElse: () => bySearch.first,
          )
        : (studentProvider.students.isNotEmpty ? studentProvider.students.first : null);

    if (student == null) return;

    portal.setCurrentStudent(
      student.toPortalStudent(classLabel: studentProvider.classLabel(student)),
    );

    if (student.id != null) {
      await context.read<AttendanceProvider>().fetchStudentAttendance(student.id!);
      await context.read<SchoolFeeProvider>().fetchFeesByStudent(student.id!);
      if (student.classId != null) {
        await context.read<TimetableProvider>().fetchTimetableByClass(student.classId!);
      }
    }
  }

  static Future<void> _hydrateParentPortal(BuildContext context) async {
    final studentProvider = context.read<StudentProvider>();
    final children = await StudentRepository().getStudentsPage(limit: 3, offset: 0);
    if (children.isNotEmpty) {
      context.read<ParentPortalProvider>().setChildren(
        children
            .map((s) => s.toPortalStudent(classLabel: studentProvider.classLabel(s)))
            .toList(),
      );
    }
  }

  static Future<void> _hydrateTeacherPortal(BuildContext context) async {
    final studentProvider = context.read<StudentProvider>();
    final students = await StudentRepository().getStudentsPage(limit: 30, offset: 0);
    context.read<TeacherPortalProvider>().setMyStudents(
      students
          .map((s) => s.toPortalStudent(classLabel: studentProvider.classLabel(s)))
          .toList(),
    );
  }
}
