import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../models/student_model.dart';
import '../../providers/attendance_provider.dart';
import '../../providers/class_provider.dart';
import '../../themes/app_theme.dart';
import '../../utils/utils.dart';
import '../../widgets/widgets.dart';

class AddAttendanceScreen extends StatefulWidget {
  const AddAttendanceScreen({super.key});

  @override
  State<AddAttendanceScreen> createState() => _AddAttendanceScreenState();
}

class _AddAttendanceScreenState extends State<AddAttendanceScreen> {
  DateTime _selectedDate = DateTime.now();
  int? _selectedClassId;
  final _statuses = ['Present', 'Absent', 'Late', 'Leave'];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final classProvider = context.read<ClassProvider>();
      if (classProvider.classes.isEmpty) {
        await classProvider.fetchClasses();
      }
      if (classProvider.classes.isNotEmpty && mounted) {
        setState(() => _selectedClassId = classProvider.classes.first.id);
        await _loadAttendance();
      }
    });
  }

  Future<void> _loadAttendance() async {
    if (_selectedClassId == null) return;
    final date = _selectedDate.toIso8601String().split('T').first;
    await context.read<AttendanceProvider>().loadClassAttendance(date, _selectedClassId!);
  }

  String _fullName(StudentModel student) {
    final last = student.lastName?.trim();
    return last == null || last.isEmpty
        ? student.firstName
        : '${student.firstName} $last';
  }

  Future<void> _submit() async {
    final provider = context.read<AttendanceProvider>();
    final success = await provider.saveClassAttendance();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success ? 'Attendance saved successfully' : provider.errorMessage ?? 'Save failed',
        ),
        backgroundColor: success ? Colors.green : null,
      ),
    );
    if (success) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final classProvider = context.watch<ClassProvider>();
    final attendanceProvider = context.watch<AttendanceProvider>();
    final students = attendanceProvider.classStudents;
    final classLabel = _selectedClassId == null
        ? 'Select class'
        : classProvider.classes
            .where((c) => c.id == _selectedClassId)
            .map(classProvider.classLabel)
            .firstOrNull ?? 'Class';

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ModuleHeader(
            title: 'Mark Attendance',
            subtitle: classLabel,
            showBackButton: true,
          ),
          const SizedBox(height: AppSpacing.lg),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Wrap(
                spacing: AppSpacing.md,
                runSpacing: AppSpacing.md,
                children: [
                  SizedBox(
                    width: ResponsiveSize.isMobile(context) ? double.infinity : 200,
                    child: CustomDatePicker(
                      label: 'Date',
                      selectedDate: _selectedDate,
                      onDateSelected: (date) async {
                        setState(() => _selectedDate = date);
                        await _loadAttendance();
                      },
                    ),
                  ),
                  SizedBox(
                    width: ResponsiveSize.isMobile(context) ? double.infinity : 220,
                    child: CustomDropdown<int>(
                      label: 'Class',
                      value: _selectedClassId,
                      items: classProvider.classes
                          .where((c) => c.id != null)
                          .map((c) => c.id!)
                          .toList(),
                      itemLabelBuilder: (id) => classProvider.classes
                          .firstWhere((c) => c.id == id)
                          .let(classProvider.classLabel),
                      onChanged: (id) async {
                        setState(() => _selectedClassId = id);
                        await _loadAttendance();
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          if (attendanceProvider.isLoading)
            const Center(child: Padding(padding: EdgeInsets.all(32), child: CircularProgressIndicator()))
          else if (students.isEmpty)
            const EmptyState(
              icon: Icons.people_outline,
              title: 'No students in this class',
              message: 'Select another class or add students first',
            )
          else
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  children: [
                    ...students.map((student) {
                      final status = attendanceProvider.statusForStudent(student.id!);
                      return ListTile(
                        title: Text(_fullName(student)),
                        subtitle: Text('Roll: ${student.rollNo ?? '-'} · Adm: ${student.admissionNo ?? '-'}'),
                        trailing: DropdownButton<String>(
                          value: _statuses.contains(status) ? status : 'Present',
                          items: _statuses
                              .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                              .toList(),
                          onChanged: (value) {
                            if (value != null) {
                              attendanceProvider.setStudentStatus(student.id!, value);
                            }
                          },
                        ),
                      );
                    }),
                    const SizedBox(height: AppSpacing.lg),
                    Wrap(
                      spacing: 12,
                      children: [
                        PrimaryButton(label: 'Save Attendance', onPressed: _submit),
                        OutlinedButton(onPressed: () => context.pop(), child: const Text('Cancel')),
                      ],
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

extension _Let<T> on T {
  R let<R>(R Function(T) fn) => fn(this);
}

extension _FirstOrNull<E> on Iterable<E> {
  E? get firstOrNull {
    final iterator = this.iterator;
    if (iterator.moveNext()) return iterator.current;
    return null;
  }
}
