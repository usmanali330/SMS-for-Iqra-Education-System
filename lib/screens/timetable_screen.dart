import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../utils/utils.dart';
import '../../widgets/widgets.dart';
import '../../providers/providers.dart';
import '../../models/models.dart';
import '../../themes/app_theme.dart';

class TimetableScreen extends StatefulWidget {
  const TimetableScreen({super.key});

  @override
  State<TimetableScreen> createState() => _TimetableScreenState();
}

class _TimetableScreenState extends State<TimetableScreen> {
  String _selectedClass = 'All Classes';
  bool _isGenerating = false;

  void _generateTimetable() {
    setState(() {
      _isGenerating = true;
    });

    // Simulate API call
    Future.delayed(const Duration(seconds: 2), () {
      // Generate dummy timetable data
      final entries = _generateDummyTimetable();
      if (!mounted) return;
      context.read<TimetableProvider>().setEntries(entries);

      setState(() {
        _isGenerating = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Timetable generated successfully!')),
        );
      }
    });
  }

  List<TimetableEntry> _generateDummyTimetable() {
    final days = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday'];
    final periods = ['Period 1', 'Period 2', 'Period 3', 'Period 4'];
    final subjects = [
      'English',
      'Mathematics',
      'Science',
      'History',
      'Geography',
    ];
    final teachers = [
      'Mr. Smith',
      'Mrs. Johnson',
      'Mr. Williams',
      'Miss Brown',
    ];

    List<TimetableEntry> entries = [];
    int id = 1;

    for (var day in days) {
      for (var period in periods) {
        entries.add(
          TimetableEntry(
            id: id.toString(),
            className: _selectedClass,
            day: day,
            period: period,
            subject: subjects[id % subjects.length],
            teacher: teachers[id % teachers.length],
          ),
        );
        id++;
      }
    }

    return entries;
  }

  void _printTimetable() {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Timetable printing...')));
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = ResponsiveSize.isMobile(context);
    final user = context.watch<UserProvider>().currentUser;
    final isAdmin = user?.role == 'Admin';

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ModuleHeader(
            title: 'Timetable',
            subtitle: isAdmin
                ? 'Academic schedule and period management'
                : 'Your weekly teaching schedule',
          ),
          const SizedBox(height: AppSpacing.xl),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Consumer<TimetableProvider>(
                          builder: (context, provider, _) {
                            return CustomDropdown<String>(
                              label: isAdmin ? 'Class' : 'Filter by Class',
                              value: _selectedClass,
                              items: ['All Classes', ...provider.classes],
                              itemLabelBuilder: (item) => item,
                              onChanged: (value) {
                                setState(() {
                                  _selectedClass = value ?? 'All Classes';
                                });
                              },
                            );
                          },
                        ),
                      ),
                      if (!isMobile) ...[
                        const SizedBox(width: AppSpacing.lg),
                        if (isAdmin) ...[
                          PrimaryButton(
                            label: 'Auto Generate',
                            onPressed: _generateTimetable,
                            isLoading: _isGenerating,
                            width: 150,
                          ),
                          const SizedBox(width: AppSpacing.md),
                        ],
                        SizedBox(
                          height: 45,
                          width: 100,
                          child: OutlinedButton(
                            onPressed: _printTimetable,
                            style: OutlinedButton.styleFrom(
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(22),
                              ),
                              side: BorderSide(
                                color: Theme.of(context).dividerColor,
                              ),
                            ),
                            child: const Text('Print'),
                          ),
                        ),
                      ],
                    ],
                  ),
                  if (isMobile) ...[
                    const SizedBox(height: AppSpacing.lg),
                    if (isAdmin) ...[
                      PrimaryButton(
                        label: 'Auto Generate',
                        onPressed: _generateTimetable,
                        isLoading: _isGenerating,
                      ),
                      const SizedBox(height: AppSpacing.md),
                    ],
                    SizedBox(
                      width: double.infinity,
                      height: 45,
                      child: OutlinedButton(
                        onPressed: _printTimetable,
                        style: OutlinedButton.styleFrom(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(22),
                          ),
                          side: BorderSide(
                            color: Theme.of(context).dividerColor,
                          ),
                        ),
                        child: const Text('Print'),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          Consumer<TimetableProvider>(
            builder: (context, provider, _) {
              if (provider.isLoading) {
                return const LoadingWidget();
              }

              var filteredEntries = provider.entries;
              if (user?.role == 'Teacher') {
                // For teachers, filter the timetable to show their schedule primarily or highlight it
                // We'll filter to show only their assigned periods if possible
                final teacherName = user?.name ?? '';
                filteredEntries = provider.entries.where((e) => e.teacher.contains(teacherName)).toList();
                
                if (filteredEntries.isEmpty && provider.entries.isNotEmpty) {
                   return Column(
                     children: [
                       const WarningBox(message: 'Showing all class schedules as no specific assignment was found for you.'),
                       const SizedBox(height: AppSpacing.lg),
                       _buildTable(context, provider.entries, user?.name, isMobile),
                     ],
                   );
                }
              }

              if (filteredEntries.isEmpty) {
                return EmptyState(
                  icon: Icons.schedule,
                  title: 'No Timetable',
                  message: isAdmin
                      ? 'Click Auto Generate to create a timetable'
                      : 'No schedule assigned for the selected class',
                );
              }

              return _buildTable(context, filteredEntries, user?.name, isMobile);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildTable(BuildContext context, List<TimetableEntry> entries, String? teacherName, bool isMobile) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.border),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minWidth: isMobile ? 800 : MediaQuery.of(context).size.width - 48,
          ),
          child: Column(
            children: [
              const DataTableHeader(
                columns: [
                  'Class',
                  'Day',
                  'Period',
                  'Subject',
                  'Teacher',
                  'Override',
                ],
              ),
              ...entries.asMap().entries.map((entry) {
                final index = entry.key;
                final item = entry.value;
                final isMyClass = teacherName != null && item.teacher == teacherName;

                return DataTableRow(
                  values: [
                    item.className,
                    item.day,
                    item.period,
                    item.subject,
                    item.teacher,
                    item.override ?? '-',
                  ],
                  isEven: index % 2 == 0,
                  backgroundColor: isMyClass
                      ? AppTheme.primaryBlue.withValues(alpha: 0.08)
                      : null,
                );
              }),
            ],
          ),
        ),
      ),
    );
  }
}

class WarningBox extends StatelessWidget {
  final String message;
  const WarningBox({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: Colors.amber.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.amber.shade200),
      ),
      child: Row(
        children: [
          Icon(Icons.warning_amber_rounded, color: Colors.amber.shade900),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(
              message,
              style: TextStyle(color: Colors.amber.shade900, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}
