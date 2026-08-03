import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../providers/providers.dart';
import '../providers/attendance_provider.dart';
import '../providers/class_provider.dart';
import '../providers/student_provider.dart';
import '../themes/app_theme.dart';
import '../utils/utils.dart';
import '../widgets/widgets.dart';

class AttendanceScreen extends StatefulWidget {
  const AttendanceScreen({super.key});

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  int? _selectedClassId;
  DateTime _selectedDate = DateTime.now();
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _initData());
  }

  Future<void> _initData() async {
    final classProvider = context.read<ClassProvider>();
    if (classProvider.classes.isEmpty) {
      await classProvider.fetchClasses();
    }
    if (!mounted) return;
    if (classProvider.classes.isNotEmpty) {
      _selectedClassId = classProvider.classes.first.id;
      await _loadAttendance();
    }
    if (mounted) setState(() => _loaded = true);
  }

  Future<void> _loadAttendance() async {
    if (_selectedClassId == null) return;
    final date = DateTimeHelper.formatDate(_selectedDate);
    await context.read<AttendanceProvider>().loadClassAttendance(date, _selectedClassId!);
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserProvider>().currentUser;
    final isAdmin = user?.role == 'Admin';

    if (!_loaded) {
      return const Center(child: LoadingWidget());
    }

    return Scaffold(
      appBar: const CustomAppBar(title: 'Attendance'),
      body: isAdmin ? _buildAdminView(context) : _buildTeacherDashboard(context),
    );
  }

  Widget _buildAdminView(BuildContext context) {
    final classProvider = context.watch<ClassProvider>();
    final attendanceProvider = context.watch<AttendanceProvider>();
    final studentProvider = context.watch<StudentProvider>();

    final total = attendanceProvider.classStudents.length;
    final present = attendanceProvider.attendanceList
        .where((a) => a.status.toLowerCase() == 'present')
        .length;
    final absent = attendanceProvider.attendanceList
        .where((a) => a.status.toLowerCase() == 'absent')
        .length;
    final pct = total == 0 ? 0.0 : (present / total) * 100;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ModuleHeader(
            title: 'Attendance Management',
            subtitle: 'Track student attendance across all classes.',
            showBackButton: false,
          ),
          const SizedBox(height: AppSpacing.lg),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: AdaptiveFormGrid(
                children: [
                  CustomDropdown<int?>(
                    label: 'Class',
                    value: _selectedClassId,
                    items: classProvider.classes
                        .where((c) => c.id != null)
                        .map((c) => c.id!)
                        .toList(),
                    itemLabelBuilder: (id) {
                      if (id == null) return 'Select class';
                      final cls = classProvider.classes.firstWhere((c) => c.id == id);
                      return classProvider.classLabel(cls);
                    },
                    onChanged: (v) async {
                      setState(() => _selectedClassId = v);
                      await _loadAttendance();
                    },
                  ),
                  CustomDatePicker(
                    label: 'Date',
                    selectedDate: _selectedDate,
                    onDateSelected: (v) async {
                      setState(() => _selectedDate = v);
                      await _loadAttendance();
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          AdaptiveFormGrid(
            crossAxisCount: ResponsiveSize.isMobile(context) ? 2 : 4,
            children: [
              InfoCard(label: 'TOTAL STUDENTS', value: '$total', color: AppTheme.primaryBlue),
              InfoCard(label: 'PRESENT', value: '$present', color: AppTheme.success),
              InfoCard(label: 'ABSENT', value: '$absent', color: AppTheme.danger),
              InfoCard(label: 'ATTENDANCE %', value: '${pct.toStringAsFixed(1)}%', color: AppTheme.warning),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.md,
            children: [
              PrimaryButton(
                label: 'Mark Attendance',
                icon: Icons.how_to_reg_rounded,
                onPressed: () => context.go('/administrator/add-attendance'),
              ),
              OutlinedButton(
                onPressed: () => context.go('/fees'),
                child: const Text('View Fees'),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          if (attendanceProvider.isLoading)
            const LoadingWidget()
          else if (attendanceProvider.classStudents.isEmpty)
            const EmptyState(
              icon: Icons.people_outline,
              title: 'No students',
              message: 'No students found for this class',
            )
          else
            _buildAttendanceTable(context, attendanceProvider, studentProvider),
        ],
      ),
    );
  }

  Widget _buildAttendanceTable(
    BuildContext context,
    AttendanceProvider attendanceProvider,
    StudentProvider studentProvider,
  ) {
    return Card(
      child: OverflowFix.scrollableTable(
        context: context,
        child: Column(
          children: [
            const DataTableHeader(columns: ['Roll No', 'Student', 'Status']),
            ...attendanceProvider.classStudents.asMap().entries.map((entry) {
              final student = entry.value;
              final status = attendanceProvider.statusForStudent(student.id!);
              return DataTableRow(
                isEven: entry.key.isOdd,
                values: [
                  student.rollNo ?? '-',
                  studentProvider.fullName(student),
                  status,
                ],
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildTeacherDashboard(BuildContext context) {
    final classProvider = context.watch<ClassProvider>();
    final classes = classProvider.classes.take(6).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ModuleHeader(
            title: 'Teacher Attendance Dashboard',
            subtitle: 'Manage today\'s attendance for your assigned classes.',
            showBackButton: false,
          ),
          const SizedBox(height: AppSpacing.lg),
          InfoCard(
            label: 'Current Date',
            value: DateTimeHelper.formatDate(DateTime.now()),
            icon: Icons.calendar_today,
          ),
          const SizedBox(height: AppSpacing.lg),
          if (classes.isEmpty)
            const EmptyState(
              icon: Icons.class_,
              title: 'No classes',
              message: 'No classes found in the database',
            )
          else
            ...classes.map((cls) {
              final count = classProvider.studentCountFor(cls.id);
              return Card(
                margin: const EdgeInsets.only(bottom: AppSpacing.md),
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            classProvider.classLabel(cls),
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          _buildStatusBadge('Pending', Colors.orange),
                        ],
                      ),
                      const SizedBox(height: 16),
                      _buildDetailRow('Total Students', '$count'),
                      const SizedBox(height: 16),
                      PrimaryButton(
                        label: 'Mark Attendance',
                        onPressed: () => context.go('/teacher-attendance'),
                        width: ResponsiveSize.isMobile(context) ? double.infinity : 200,
                      ),
                    ],
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Text(
        label,
        style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12, fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
      ],
    );
  }
}
