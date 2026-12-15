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
  String _selectedSeason = 'Summer';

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
      await timetableProvider.fetchTimetableByClass(
        _selectedClassId!,
        season: _selectedSeason,
      );
    } else {
      await timetableProvider.fetchAllTimetable(season: _selectedSeason);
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
      schoolName: settings.documentSchoolName,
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
    final classes = context.watch<ClassProvider>().classes;
    final timetableProvider = context.watch<TimetableProvider>();

    final entries = timetableProvider.timetable;

    return Scaffold(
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
                  crossAxisCount: 2,
                  children: [
                    CustomDropdown<int?>(
                      label: 'Class',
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
                              .fetchTimetableByClass(
                                value,
                                season: _selectedSeason,
                              );
                        } else {
                          await context
                              .read<TimetableProvider>()
                              .fetchAllTimetable(season: _selectedSeason);
                        }
                      },
                    ),
                    CustomDropdown<String>(
                      label: 'Season',
                      value: _selectedSeason,
                      items: const ['Summer', 'Winter'],
                      itemLabelBuilder: (season) => season,
                      onChanged: (value) async {
                        setState(() => _selectedSeason = value ?? 'Summer');
                        final provider = context.read<TimetableProvider>();
                        if (_selectedClassId == null) {
                          await provider.fetchAllTimetable(
                            season: _selectedSeason,
                          );
                        } else {
                          await provider.fetchTimetableByClass(
                            _selectedClassId!,
                            season: _selectedSeason,
                          );
                        }
                      },
                    ),
                    PrimaryButton(
                      label: 'Print Timetable',
                      onPressed: _printTimetable,
                      width: isMobile ? double.infinity : 200,
                      icon: Icons.print,
                    ),
                    OutlinedButton.icon(
                      onPressed: () async {
                        final count = await context
                            .read<TimetableProvider>()
                            .copySummerToWinter();
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              '$count Summer timetable entries copied to Winter',
                            ),
                          ),
                        );
                      },
                      icon: const Icon(Icons.copy),
                      label: const Text('Copy Summer to Winter'),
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
                message: 'No schedule found for the selected class',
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
