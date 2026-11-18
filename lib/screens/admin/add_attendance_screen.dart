import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../models/student_model.dart';
import '../../providers/attendance_provider.dart';
import '../../providers/class_provider.dart';
import '../../utils/utils.dart';
import '../../widgets/widgets.dart';
import '../../themes/app_tokens.dart';

class AddAttendanceScreen extends StatefulWidget {
  const AddAttendanceScreen({super.key});

  @override
  State<AddAttendanceScreen> createState() => _AddAttendanceScreenState();
}

class _AddAttendanceScreenState extends State<AddAttendanceScreen> {
  DateTime _selectedDate = DateTime.now();
  int? _selectedClassId;
  String? _selectedQuickStatus;
  final _statuses = ['Present', 'Absent', 'Leave', 'Late'];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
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
    setState(() => _selectedQuickStatus = null);
    final date = _selectedDate.toIso8601String().split('T').first;
    final attendanceProvider = context.read<AttendanceProvider>();
    await attendanceProvider.loadClassAttendance(date, _selectedClassId!);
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
          success
              ? 'Attendance saved successfully'
              : provider.errorMessage ?? 'Save failed',
        ),
        backgroundColor: success ? AppTokens.success : null,
      ),
    );
    if (success) context.go('/administrator');
  }

  void _markAll(String status) {
    final provider = context.read<AttendanceProvider>();
    final studentIds = provider.classStudents
        .map((student) => student.id)
        .whereType<int>();
    provider.setAllStudentStatuses(studentIds, status);
    setState(() => _selectedQuickStatus = status);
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
                  .firstOrNull ??
              'Class';

    return Scaffold(
      appBar: const CustomAppBar(title: 'Mark Attendance'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ModuleHeader(
              title: 'Mark Attendance',
              subtitle: classLabel,
              showBackButton: false,
              onBackTap: () => context.go('/administrator'),
            ),
          const SizedBox(height: AppSpacing.lg),
          _AttendanceControlsCard(
            selectedDate: _selectedDate,
            selectedClassId: _selectedClassId,
            classProvider: classProvider,
            onDateSelected: (date) async {
              setState(() => _selectedDate = date);
              await _loadAttendance();
            },
            onClassChanged: (id) async {
              setState(() => _selectedClassId = id);
              await _loadAttendance();
            },
          ),
          const SizedBox(height: AppSpacing.lg),
          if (attendanceProvider.isLoading)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(AppTokens.space32),
                child: CircularProgressIndicator(),
              ),
            )
          else if (attendanceProvider.errorMessage != null)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Could not load attendance',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(attendanceProvider.errorMessage!),
                    const SizedBox(height: AppSpacing.md),
                    OutlinedButton.icon(
                      onPressed: _loadAttendance,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            )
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
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Quick status',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.sm,
                      children: _statuses
                          .map(
                            (status) => ChoiceChip(
                              label: Text('Mark All $status'),
                              selected: _selectedQuickStatus == status,
                              onSelected: (_) => _markAll(status),
                              avatar: Icon(_statusIcon(status), size: 18),
                            ),
                          )
                          .toList(),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    ...students.map((student) {
                      final studentId = student.id;
                      if (studentId == null) return const SizedBox.shrink();
                      final status = attendanceProvider.statusForStudent(
                        studentId,
                      );
                      return _AttendanceStudentStatusTile(
                        student: student,
                        studentName: _fullName(student),
                        statuses: _statuses,
                        status: _statuses.contains(status) ? status : 'Present',
                        onChanged: (value) {
                          if (value == null) return;
                          attendanceProvider.setStudentStatus(studentId, value);
                          setState(() => _selectedQuickStatus = null);
                        },
                      );
                    }),
                    const SizedBox(height: AppSpacing.lg),
                    Wrap(
                      spacing: 12,
                      children: [
                        PrimaryButton(
                          label: 'Save Attendance',
                          isLoading: attendanceProvider.isLoading,
                          onPressed: students.isEmpty ? null : _submit,
                        ),
                        OutlinedButton(
                          onPressed: () => context.go('/administrator'),
                          child: const Text('Cancel'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

IconData _statusIcon(String status) {
  switch (status) {
    case 'Absent':
      return Icons.cancel_outlined;
    case 'Leave':
      return Icons.event_busy_outlined;
    case 'Late':
      return Icons.schedule_outlined;
    case 'Present':
    default:
      return Icons.check_circle_outline;
  }
}

class _AttendanceStudentStatusTile extends StatelessWidget {
  final StudentModel student;
  final String studentName;
  final List<String> statuses;
  final String status;
  final ValueChanged<String?> onChanged;

  const _AttendanceStudentStatusTile({
    required this.student,
    required this.studentName,
    required this.statuses,
    required this.status,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final subtitle =
        'Roll: ${student.rollNo ?? '-'} · Adm: ${student.admissionNo ?? '-'}';
    final dropdown = DropdownButtonFormField<String>(
      initialValue: statuses.contains(status) ? status : 'Present',
      isExpanded: true,
      decoration: const InputDecoration(labelText: 'Status', isDense: true),
      items: statuses
          .map((item) => DropdownMenuItem(value: item, child: Text(item)))
          .toList(),
      onChanged: onChanged,
    );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth < 560) {
            return Card(
              margin: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        _StudentAvatar(student: student),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                studentName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.titleSmall,
                              ),
                              Text(
                                subtitle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    dropdown,
                  ],
                ),
              ),
            );
          }

          return ListTile(
            contentPadding: EdgeInsets.zero,
            leading: _StudentAvatar(student: student),
            title: Text(
              studentName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            subtitle: Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            trailing: SizedBox(width: 180, child: dropdown),
          );
        },
      ),
    );
  }
}

class _StudentAvatar extends StatelessWidget {
  final StudentModel student;

  const _StudentAvatar({required this.student});

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      child: Text(
        student.firstName.isEmpty
            ? '?'
            : student.firstName.substring(0, 1).toUpperCase(),
      ),
    );
  }
}

class _AttendanceControlsCard extends StatelessWidget {
  final DateTime selectedDate;
  final int? selectedClassId;
  final ClassProvider classProvider;
  final ValueChanged<DateTime> onDateSelected;
  final ValueChanged<int?> onClassChanged;

  const _AttendanceControlsCard({
    required this.selectedDate,
    required this.selectedClassId,
    required this.classProvider,
    required this.onDateSelected,
    required this.onClassChanged,
  });

  @override
  Widget build(BuildContext context) {
    final controls = _AttendanceControlFields(
      selectedDate: selectedDate,
      selectedClassId: selectedClassId,
      classProvider: classProvider,
      onDateSelected: onDateSelected,
      onClassChanged: onClassChanged,
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth >= 900) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 2, child: controls.dateField),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(flex: 3, child: controls.classField),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(flex: 2, child: controls.sectionField),
                ],
              );
            }

            if (constraints.maxWidth >= 620) {
              final halfWidth = (constraints.maxWidth - AppSpacing.md) / 2;
              return Wrap(
                spacing: AppSpacing.md,
                runSpacing: AppSpacing.md,
                children: [
                  SizedBox(width: halfWidth, child: controls.dateField),
                  SizedBox(width: halfWidth, child: controls.classField),
                  SizedBox(
                    width: constraints.maxWidth,
                    child: controls.sectionField,
                  ),
                ],
              );
            }

            return Column(
              children: [
                controls.dateField,
                const SizedBox(height: AppSpacing.md),
                controls.classField,
                const SizedBox(height: AppSpacing.md),
                controls.sectionField,
              ],
            );
          },
        ),
      ),
    );
  }
}

class _AttendanceControlFields {
  final DateTime selectedDate;
  final int? selectedClassId;
  final ClassProvider classProvider;
  final ValueChanged<DateTime> onDateSelected;
  final ValueChanged<int?> onClassChanged;

  const _AttendanceControlFields({
    required this.selectedDate,
    required this.selectedClassId,
    required this.classProvider,
    required this.onDateSelected,
    required this.onClassChanged,
  });

  Widget get dateField => CustomDatePicker(
    label: 'Date',
    selectedDate: selectedDate,
    onDateSelected: onDateSelected,
  );

  Widget get classField {
    final classIds = classProvider.classes
        .where((classItem) => classItem.id != null)
        .map((classItem) => classItem.id!)
        .toList();

    return CustomDropdown<int>(
      label: 'Class',
      value: classIds.contains(selectedClassId) ? selectedClassId : null,
      items: classIds,
      itemLabelBuilder: (id) => classProvider.classes
          .firstWhere((classItem) => classItem.id == id)
          .let(classProvider.classLabel),
      onChanged: onClassChanged,
    );
  }

  Widget get sectionField => InputDecorator(
    decoration: const InputDecoration(labelText: 'Section'),
    child: Text(
      selectedClassId == null
          ? 'Select class first'
          : classProvider.classes
                    .where((classItem) => classItem.id == selectedClassId)
                    .map((classItem) => classItem.section)
                    .firstOrNull ??
                'Not specified',
      overflow: TextOverflow.ellipsis,
    ),
  );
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
