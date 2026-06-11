import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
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
import 'model_mappers.dart';

/// Loads all SQLite-backed data into registered providers.
class AppBootstrapService {
  static Future<void> loadCoreData(BuildContext context) async {
    await Future.wait([
      context.read<StudentProvider>().fetchStudents(),
      context.read<TeacherProvider>().fetchTeachers(),
      context.read<ClassProvider>().fetchClasses(),
      context.read<SchoolFeeProvider>().fetchAllFees(),
      context.read<ExamProvider>().fetchExams(),
      context.read<NoticeProvider>().fetchNotices(),
      context.read<SubjectProvider>().fetchAllSubjects(),
      context.read<TimetableProvider>().fetchAllTimetable(),
      context.read<NotificationProvider>().fetchAllNotifications(),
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
        break;
      case 'Parent':
        _hydrateParentPortal(context);
        break;
      case 'Teacher':
        _hydrateTeacherPortal(context);
        break;
      default:
        _hydrateAdminPortal(context);
    }
  }

  static void _hydrateAdminPortal(BuildContext context) {
    final classProvider = context.read<ClassProvider>();
    final studentProvider = context.read<StudentProvider>();
    final students = studentProvider.students;
    context.read<AdminProvider>()
      ..setStudents(
        students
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
    final students = studentProvider.students;
    if (students.isEmpty) return;

    final student = students.firstWhere(
      (s) => s.id.toString() == user.id || s.studentId == user.username,
      orElse: () => students.first,
    );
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

  static void _hydrateParentPortal(BuildContext context) {
    final studentProvider = context.read<StudentProvider>();
    final students = studentProvider.students;
    if (students.isNotEmpty) {
      context.read<ParentPortalProvider>().setChildren(
        students
            .take(3)
            .map((s) => s.toPortalStudent(classLabel: studentProvider.classLabel(s)))
            .toList(),
      );
    }
  }

  static void _hydrateTeacherPortal(BuildContext context) {
    final studentProvider = context.read<StudentProvider>();
    final students = studentProvider.students;
    context.read<TeacherPortalProvider>().setMyStudents(
      students
          .take(30)
          .map((s) => s.toPortalStudent(classLabel: studentProvider.classLabel(s)))
          .toList(),
    );
  }
}
