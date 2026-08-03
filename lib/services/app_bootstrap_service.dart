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
import '../providers/timetable_provider.dart';
import '../repositories/student_repository.dart';
import '../repositories/parent_repository.dart';
import '../repositories/teacher_repository.dart';
import '../models/student_model.dart';
import 'model_mappers.dart';

/// Loads summary counts and lightweight data on startup (no full table scans).
class AppBootstrapService {
  static Future<void> loadCoreData(BuildContext context) async {
    final futures = <Future>[
      context.read<StudentProvider>().fetchSummary(),
      context.read<TeacherProvider>().fetchSummary(),
      context.read<ClassProvider>().fetchClasses(),
      context.read<SchoolFeeProvider>().fetchSummary(),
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

    switch (user.role) {
      case 'Student':
        await _hydrateStudentPortal(context, user);
      case 'Parent':
        await _hydrateParentPortal(context, user);
      case 'Teacher':
        await _hydrateTeacherPortal(context, user);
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

  static Future<void> _hydrateStudentPortal(
    BuildContext context,
    User user,
  ) async {
    final studentProvider = context.read<StudentProvider>();
    final portal = context.read<StudentPortalProvider>();
    final repo = StudentRepository();

    final student = await repo.getStudentByEmail(user.email);

    if (student == null || !context.mounted) return;

    portal.setCurrentStudent(
      student.toPortalStudent(classLabel: studentProvider.classLabel(student)),
    );

    if (student.id != null) {
      final attendanceProvider = context.read<AttendanceProvider>();
      final feeProvider = context.read<SchoolFeeProvider>();
      final timetableProvider = context.read<TimetableProvider>();

      await attendanceProvider.fetchStudentAttendance(student.id!);
      if (!context.mounted) return;

      portal.setAttendanceRecords(
        attendanceProvider.attendanceList
            .map(
              (record) => AttendanceRecord(
                id: record.id?.toString() ?? '',
                studentId: student.id.toString(),
                studentName: studentProvider.fullName(student),
                className: studentProvider.classLabel(student),
                section: '',
                date: DateTime.tryParse(record.date) ?? DateTime.now(),
                status: record.status,
              ),
            )
            .toList(),
      );

      await feeProvider.fetchFeesByStudent(student.id!);
      if (!context.mounted) return;

      if (student.classId != null) {
        await timetableProvider.fetchTimetableByClass(student.classId!);
      }
    }
  }

  static Future<void> _hydrateParentPortal(
    BuildContext context,
    User user,
  ) async {
    final studentProvider = context.read<StudentProvider>();
    final parent = await ParentRepository().getParentByEmail(user.email);
    if (parent?.id == null) return;
    final children = await StudentRepository().getStudentsByParentId(
      parent!.id!,
    );
    if (children.isNotEmpty && context.mounted) {
      final portal = context.read<ParentPortalProvider>();
      portal.setChildren(
        children
            .map(
              (s) =>
                  s.toPortalStudent(classLabel: studentProvider.classLabel(s)),
            )
            .toList(),
      );
      final child = children.first;
      if (child.id != null) {
        final attendanceProvider = context.read<AttendanceProvider>();
        await attendanceProvider.fetchStudentAttendance(child.id!);
        if (!context.mounted) return;

        portal.setAttendanceRecords(
          attendanceProvider.attendanceList
              .map(
                (record) => AttendanceRecord(
                  id: record.id?.toString() ?? '',
                  studentId: child.id.toString(),
                  studentName: studentProvider.fullName(child),
                  className: studentProvider.classLabel(child),
                  section: '',
                  date: DateTime.tryParse(record.date) ?? DateTime.now(),
                  status: record.status,
                ),
              )
              .toList(),
        );
      }
    }
  }

  static Future<void> _hydrateTeacherPortal(
    BuildContext context,
    User user,
  ) async {
    final studentProvider = context.read<StudentProvider>();
    final teacher = await TeacherRepository().getTeacherByEmail(user.email);
    if (teacher == null || !context.mounted) return;

    final assignedClassIds = context
        .read<ClassProvider>()
        .classes
        .where((classModel) {
          final assigned = classModel.classTeacher?.trim().toLowerCase();
          return assigned == teacher.name.trim().toLowerCase() ||
              assigned == teacher.teacherId?.trim().toLowerCase() ||
              assigned == teacher.employeeId?.trim().toLowerCase() ||
              assigned == teacher.email?.trim().toLowerCase();
        })
        .map((classModel) => classModel.id)
        .whereType<int>()
        .toSet();

    final students = <StudentModel>[];
    for (final classId in assignedClassIds) {
      students.addAll(await StudentRepository().getStudentsByClass(classId));
    }

    if (context.mounted) {
      context.read<TeacherPortalProvider>().setMyStudents(
        students
            .map(
              (s) =>
                  s.toPortalStudent(classLabel: studentProvider.classLabel(s)),
            )
            .toList(),
      );
    }
  }
}
