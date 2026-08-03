import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../utils/utils.dart';
import '../widgets/widgets.dart';
import '../providers/providers.dart' hide TimetableProvider;
import '../providers/class_provider.dart';
import '../providers/subject_provider.dart';
import '../providers/teacher_provider.dart';
import '../providers/timetable_provider.dart';
import '../models/timetable_model.dart';
import '../services/pdf_service.dart';

class TimetableScreen extends StatefulWidget {
  const TimetableScreen({super.key});

  @override
  State<TimetableScreen> createState() => _TimetableScreenState();
}

class _TimetableScreenState extends State<TimetableScreen> {
  int? _selectedClassId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadTimetable());
  }

  Future<void> _loadTimetable() async {
    final classProvider = context.read<ClassProvider>();
    if (classProvider.classes.isEmpty) {
      await classProvider.fetchClasses();
    }
    if (!mounted) return;

    final classes = classProvider.classes;
    if (classes.isNotEmpty && _selectedClassId == null) {
      setState(() => _selectedClassId = classes.first.id);
    }

    final timetableProvider = context.read<TimetableProvider>();
    if (_selectedClassId != null) {
      await timetableProvider.fetchTimetableByClass(_selectedClassId!);
    } else {
      await timetableProvider.fetchAllTimetable();
    }
  }

  Future<void> _printTimetable() async {
    final entries = context.read<TimetableProvider>().timetable;
    if (entries.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No timetable data to print')),
      );
      return;
    }
    final settings = context.read<SchoolSettingsProvider>();
    await PdfService.generateTimetable(
      className: _selectedClassId == null
          ? 'All Classes'
          : _className(_selectedClassId!),
      entries: entries
          .map(
            (entry) => {
              'day': entry.day,
              'time': '${entry.startTime} - ${entry.endTime}',
              'subject': _subjectName(entry.subjectId),
              'teacher': _teacherName(entry.teacherId),
              'room': entry.roomNo ?? '-',
            },
          )
          .toList(),
      schoolName: settings.schoolName,
      schoolAddress: settings.schoolAddress,
      schoolPhone: settings.schoolPhone,
      logoBytes: settings.schoolLogoBytes,
    );
  }

  String _subjectName(int subjectId) {
    final subjects = context.read<SubjectProvider>().subjects.where(
      (s) => s.id == subjectId,
    );
    if (subjects.isEmpty) return 'Subject $subjectId';
    return subjects.first.subjectName;
  }

  String _teacherName(int? teacherId) {
    if (teacherId == null) return '-';
    final teachers = context.read<TeacherProvider>().teachers.where(
      (t) => t.id == teacherId,
    );
    if (teachers.isEmpty) return '-';
    return teachers.first.name;
  }

  String _className(int classId) {
    final matches = context.read<ClassProvider>().classes.where(
      (c) => c.id == classId,
    );
    if (matches.isEmpty) return 'Class $classId';
    final match = matches.first;
    final section = match.section;
    return section != null && section.isNotEmpty
        ? '${match.className} ($section)'
        : match.className;
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = ResponsiveSize.isMobile(context);
    final user = context.watch<UserProvider>().currentUser;
    final isAdmin = user?.role == 'Admin';
    final classes = context.watch<ClassProvider>().classes;
    final timetableProvider = context.watch<TimetableProvider>();

    var entries = timetableProvider.timetable;
    if (user?.role == 'Teacher' && user?.name != null) {
      final teacherMatches = context.watch<TeacherProvider>().teachers.where(
        (t) => t.name == user!.name || t.teacherId == user.username,
      );
      final teacher = teacherMatches.isEmpty ? null : teacherMatches.first;
      if (teacher?.id != null) {
        final filtered = entries
            .where((e) => e.teacherId == teacher!.id)
            .toList();
        if (filtered.isNotEmpty) entries = filtered;
      }
    }

    return Scaffold(
      appBar: const CustomAppBar(title: 'Timetable'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const ModuleHeader(
              title: 'Timetable',
              subtitle: 'Academic schedule management',
              showBackButton: false,
            ),
            const SizedBox(height: AppSpacing.xl),
            Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: AdaptiveFormGrid(
                crossAxisCount: isAdmin ? 2 : 1,
                children: [
                  CustomDropdown<int?>(
                    label: isAdmin ? 'Class' : 'Filter by Class',
                    value: _selectedClassId,
                    items: classes
                        .where((c) => c.id != null)
                        .map((c) => c.id!)
                        .toList(),
                    itemLabelBuilder: (id) =>
                        id == null ? 'All Classes' : _className(id),
                    onChanged: (value) async {
                      setState(() => _selectedClassId = value);
                      if (!mounted) return;
                      if (value != null) {
                        await context
                            .read<TimetableProvider>()
                            .fetchTimetableByClass(value);
                      } else {
                        await context
                            .read<TimetableProvider>()
                            .fetchAllTimetable();
                      }
                    },
                  ),
                  PrimaryButton(
                    label: 'Print Timetable',
                    onPressed: _printTimetable,
                    width: isMobile ? double.infinity : 200,
                    icon: Icons.print,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          if (timetableProvider.isLoading)
            const LoadingWidget()
          else if (entries.isEmpty)
            EmptyState(
              icon: Icons.schedule,
              title: 'No Timetable',
              message: isAdmin
                  ? 'No schedule found for the selected class'
                  : 'No schedule assigned for the selected class',
            )
          else
            _buildTable(context, entries, isMobile),
        ],
      ),
    ),
  );
}

  Widget _buildTable(
    BuildContext context,
    List<TimetableModel> entries,
    bool isMobile,
  ) {
    return OverflowFix.scrollableTable(
      context: context,
      child: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Theme.of(context).dividerColor),
        ),
        child: Column(
          children: [
            const DataTableHeader(
              columns: ['Class', 'Day', 'Time', 'Subject', 'Teacher', 'Room'],
            ),
            ...entries.asMap().entries.map((entry) {
              final row = entry.value;
              return DataTableRow(
                isEven: entry.key.isOdd,
                values: [
                  _className(row.classId),
                  row.day,
                  '${row.startTime} - ${row.endTime}',
                  _subjectName(row.subjectId),
                  _teacherName(row.teacherId),
                  row.roomNo ?? '-',
                ],
              );
            }),
          ],
        ),
      ),
    );
  }
}
