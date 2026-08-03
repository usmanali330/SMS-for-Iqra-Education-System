import 'package:flutter/material.dart';
import '../admin/add_attendance_screen.dart';

/// Teacher-facing entry point for the shared SQLite attendance workflow.
class TeacherAttendanceScreen extends StatelessWidget {
  const TeacherAttendanceScreen({super.key});

  @override
  Widget build(BuildContext context) => const AddAttendanceScreen();
}
