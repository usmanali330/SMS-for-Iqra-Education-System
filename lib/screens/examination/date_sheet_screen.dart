import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/class_provider.dart';
import '../../providers/exam_provider.dart';
import '../../providers/subject_provider.dart';
import '../../providers/providers.dart' show SchoolSettingsProvider;
import '../../models/date_sheet_model.dart';
import '../../services/pdf_service.dart';
import '../../utils/utils.dart';
import '../../widgets/widgets.dart';
import '../../themes/app_theme.dart';

class DateSheetScreen extends StatefulWidget {
  const DateSheetScreen({super.key});

  @override
  State<DateSheetScreen> createState() => _DateSheetScreenState();
}

class _DateSheetScreenState extends State<DateSheetScreen> {
  int? _selectedExamId;
  int? _selectedClassId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ExamProvider>().fetchExams();
      context.read<ClassProvider>().fetchClasses();
    });
  }

  void _onExamChanged(int? examId) {
    setState(() {
      _selectedExamId = examId;
    });
    if (examId != null) {
      context.read<ExamProvider>().fetchDateSheets(examId);
    }
  }

  void _printDateSheet() {
    final examProvider = context.read<ExamProvider>();
    final classProvider = context.read<ClassProvider>();
    final subjectProvider = context.read<SubjectProvider>();
    final settings = context.read<SchoolSettingsProvider>();

    final exam = examProvider.exams
        .where((e) => e.id == _selectedExamId)
        .firstOrNull;
    final cls = classProvider.classes
        .where((c) => c.id == _selectedClassId)
        .firstOrNull;

    if (exam == null || cls == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select an examination and a class'),
        ),
      );
      return;
    }

    final scheduleData = examProvider.dateSheets.map((ds) {
      final subject = subjectProvider.subjects
          .where((s) => s.id == ds.subjectId)
          .firstOrNull;
      return {
        'date': ds.date,
        'day': DateTime.tryParse(ds.date) != null
            ? [
                'Monday',
                'Tuesday',
                'Wednesday',
                'Thursday',
                'Friday',
                'Saturday',
                'Sunday',
              ][DateTime.parse(ds.date).weekday - 1]
            : '',
        'subject': subject?.subjectName ?? 'Unknown',
        'time': '${ds.startTime} - ${ds.endTime}',
      };
    }).toList();

    PdfService.generateDateSheet(
      examName: exam.examName,
      className: classProvider.classLabel(cls),
      schedule: scheduleData,
      schoolName: settings.documentSchoolName,
      schoolAddress: settings.schoolAddress,
      schoolPhone: settings.schoolPhone,
      logoBytes: settings.schoolLogoBytes,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(title: 'Date Sheet Management'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ModuleHeader(
              title: 'Date Sheet Management',
              subtitle: 'Generate and manage examination schedules',
              showBackButton: false,
              actions: [
                PrimaryButton(
                  label: 'Add Entry',
                  onPressed: _selectedExamId == null
                      ? null
                      : () => _showAddEntryDialog(context),
                  icon: Icons.add,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),
            _buildFilters(),
            const SizedBox(height: AppSpacing.lg),
            _buildDateSheetTable(),
            const SizedBox(height: AppSpacing.xl),
            _buildActionButtons(),
          ],
        ),
      ),
    );
  }

  Widget _buildFilters() {
    final bool isMobile = ResponsiveSize.isMobile(context);
    final exams = context.watch<ExamProvider>().exams;
    final classes = context.watch<ClassProvider>().classes;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.md,
          crossAxisAlignment: WrapCrossAlignment.end,
          children: [
            SizedBox(
              width: isMobile ? double.infinity : 250,
              child: CustomDropdown<int?>(
                label: 'Examination',
                value: _selectedExamId,
                items: exams.map((e) => e.id).toList(),
                itemLabelBuilder: (id) =>
                    exams.firstWhere((e) => e.id == id).examName,
                onChanged: _onExamChanged,
              ),
            ),
            SizedBox(
              width: isMobile ? double.infinity : 200,
              child: CustomDropdown<int?>(
                label: 'Class',
                value: _selectedClassId,
                items: classes.map((c) => c.id).toList(),
                itemLabelBuilder: (id) => context
                    .read<ClassProvider>()
                    .classLabel(classes.firstWhere((c) => c.id == id)),
                onChanged: (v) {
                  setState(() => _selectedClassId = v);
                  if (v != null) {
                    context.read<SubjectProvider>().fetchSubjectsByClass(v);
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDateSheetTable() {
    return Consumer<ExamProvider>(
      builder: (context, provider, child) {
        final cls = context
            .read<ClassProvider>()
            .classes
            .where((c) => c.id == _selectedClassId)
            .firstOrNull;
        final exam = provider.exams
            .where((e) => e.id == _selectedExamId)
            .firstOrNull;

        if (_selectedExamId == null) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(20.0),
              child: Text('Select an examination to view its date sheet'),
            ),
          );
        }

        if (provider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        final headerText = (cls != null && exam != null)
            ? 'Date Sheet: ${exam.examName} (${context.read<ClassProvider>().classLabel(cls)})'
            : 'Date Sheet: ${exam?.examName ?? ""}';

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
                minWidth: MediaQuery.of(context).size.width - 48,
              ),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    width: MediaQuery.of(context).size.width - 48,
                    decoration: BoxDecoration(
                      color: AppTheme.primaryBlue.withValues(alpha: 0.05),
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(12),
                      ),
                    ),
                    child: Center(
                      child: Text(
                        headerText,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: AppTheme.primaryBlue,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const DataTableHeader(
                    columns: [
                      'Date',
                      'Subject',
                      'Start Time',
                      'End Time',
                      'Room',
                    ],
                    columnWidths: [150, 200, 150, 150, 150],
                    showActions: true,
                  ),
                  ...provider.dateSheets.asMap().entries.map((entry) {
                    final index = entry.key;
                    final ds = entry.value;
                    final subject = context
                        .read<SubjectProvider>()
                        .subjects
                        .where((s) => s.id == ds.subjectId)
                        .firstOrNull;

                    return DataTableRow(
                      isEven: index % 2 != 0,
                      values: [
                        ds.date,
                        subject?.subjectName ?? 'Subject ${ds.subjectId}',
                        ds.startTime,
                        ds.endTime,
                        ds.roomNo ?? '-',
                      ],
                      columnWidths: const [150, 200, 150, 150, 150],
                      onEdit: () => _showAddEntryDialog(context, dateSheet: ds),
                      onDelete: () => _confirmDelete(ds),
                    );
                  }),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildActionButtons() {
    final bool isMobile = ResponsiveSize.isMobile(context);
    return Wrap(
      spacing: AppSpacing.md,
      runSpacing: AppSpacing.md,
      alignment: WrapAlignment.center,
      children: [
        PrimaryButton(
          label: 'Print Date Sheet',
          onPressed: _printDateSheet,
          icon: Icons.print,
          width: isMobile ? double.infinity : null,
        ),
      ],
    );
  }

  Future<void> _confirmDelete(DateSheetModel ds) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Entry'),
        content: const Text(
          'Are you sure you want to delete this date sheet entry?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: AppTheme.error),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true && ds.id != null) {
      if (!mounted) return;
      await context.read<ExamProvider>().deleteDateSheet(ds.id!, ds.examId);
    }
  }

  void _showAddEntryDialog(BuildContext context, {DateSheetModel? dateSheet}) {
    if (_selectedExamId == null) return;
    showDialog(
      context: context,
      builder: (context) => DateSheetEntryDialog(
        examId: _selectedExamId!,
        classId: _selectedClassId,
        dateSheet: dateSheet,
      ),
    );
  }
}

class DateSheetEntryDialog extends StatefulWidget {
  final int examId;
  final int? classId;
  final DateSheetModel? dateSheet;
  const DateSheetEntryDialog({
    super.key,
    required this.examId,
    this.classId,
    this.dateSheet,
  });

  @override
  State<DateSheetEntryDialog> createState() => _DateSheetEntryDialogState();
}

class _DateSheetEntryDialogState extends State<DateSheetEntryDialog> {
  final _formKey = GlobalKey<FormState>();
  int? _subjectId;
  DateTime? _date;
  TimeOfDay? _startTime;
  TimeOfDay? _endTime;
  final _roomController = TextEditingController();
  final _invigilatorController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.dateSheet != null) {
      _subjectId = widget.dateSheet!.subjectId;
      _date = DateTime.tryParse(widget.dateSheet!.date);
      _roomController.text = widget.dateSheet!.roomNo ?? '';
      _invigilatorController.text = widget.dateSheet!.invigilator ?? '';
      // Time parsing would be needed here for full edit support
    }
  }

  @override
  Widget build(BuildContext context) {
    final subjectsById = {
      for (final subject in context.watch<SubjectProvider>().subjects)
        if (subject.id != null) subject.id!: subject,
    };
    final subjects = subjectsById.values.toList();
    final safeSubjectId = subjectsById.containsKey(_subjectId)
        ? _subjectId
        : null;

    return AlertDialog(
      title: Text(
        widget.dateSheet == null ? 'Add Date Sheet Entry' : 'Edit Entry',
      ),
      content: SizedBox(
        width: 400,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<int>(
                key: ValueKey(
                  'date-sheet-subject-$safeSubjectId-${subjectsById.keys.join(",")}',
                ),
                decoration: const InputDecoration(labelText: 'Subject'),
                initialValue: safeSubjectId,
                isExpanded: true,
                items: subjects
                    .map(
                      (s) => DropdownMenuItem<int>(
                        value: s.id,
                        child: Text(
                          s.subjectName,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    )
                    .toList(),
                onChanged: subjects.isEmpty
                    ? null
                    : (v) => setState(() => _subjectId = v),
                validator: (v) => v == null ? 'Required' : null,
              ),
              const SizedBox(height: AppSpacing.md),
              OutlinedButton.icon(
                onPressed: () async {
                  final d = await showDatePicker(
                    context: context,
                    initialDate: _date ?? DateTime.now(),
                    firstDate: DateTime(2020),
                    lastDate: DateTime(2030),
                  );
                  if (d != null) setState(() => _date = d);
                },
                icon: const Icon(Icons.calendar_today),
                label: Text(
                  _date == null
                      ? 'Select Date'
                      : _date!.toString().split(' ').first,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () async {
                        final t = await showTimePicker(
                          context: context,
                          initialTime: _startTime ?? TimeOfDay.now(),
                        );
                        if (t != null) setState(() => _startTime = t);
                      },
                      child: Text(
                        _startTime == null
                            ? 'Start'
                            : _startTime!.format(context),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () async {
                        final t = await showTimePicker(
                          context: context,
                          initialTime: _endTime ?? TimeOfDay.now(),
                        );
                        if (t != null) setState(() => _endTime = t);
                      },
                      child: Text(
                        _endTime == null ? 'End' : _endTime!.format(context),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                controller: _roomController,
                decoration: const InputDecoration(labelText: 'Room No'),
              ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                controller: _invigilatorController,
                decoration: const InputDecoration(labelText: 'Invigilator'),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _submit,
          child: Text(widget.dateSheet == null ? 'Add' : 'Update'),
        ),
      ],
    );
  }

  void _submit() async {
    if (_formKey.currentState?.validate() ?? false) {
      if (_date == null || _startTime == null || _endTime == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select date and times')),
        );
        return;
      }

      final ds = DateSheetModel(
        id: widget.dateSheet?.id,
        examId: widget.examId,
        subjectId: _subjectId!,
        date: _date!.toString().split(' ').first,
        startTime: _startTime!.format(context),
        endTime: _endTime!.format(context),
        roomNo: _roomController.text,
        invigilator: _invigilatorController.text,
      );

      bool success;
      if (widget.dateSheet == null) {
        success = await context.read<ExamProvider>().addDateSheet(ds);
      } else {
        success = await context.read<ExamProvider>().updateDateSheet(ds);
      }

      if (success && mounted) Navigator.pop(context);
    }
  }
}
