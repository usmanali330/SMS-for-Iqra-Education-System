import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../utils/utils.dart';
import '../../widgets/widgets.dart';
import '../../providers/class_provider.dart';
import '../../providers/subject_provider.dart';
import '../../providers/teacher_provider.dart';
import '../../providers/timetable_provider.dart';
import '../../models/timetable_model.dart';

class AddTimetableScreen extends StatefulWidget {
  final TimetableModel? timetable;
  const AddTimetableScreen({super.key, this.timetable});

  @override
  State<AddTimetableScreen> createState() => _AddTimetableScreenState();
}

class _AddTimetableScreenState extends State<AddTimetableScreen> {
  final _formKey = GlobalKey<FormState>();
  int? _selectedClassId;
  int? _selectedSubjectId;
  int? _selectedTeacherId;
  String? _selectedDay;
  String _selectedSeason = 'Summer';
  final _startTimeController = TextEditingController();
  final _endTimeController = TextEditingController();
  final _roomNoController = TextEditingController();

  final List<String> _days = [
    'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'
  ];

  @override
  void initState() {
    super.initState();
    if (widget.timetable != null) {
      _selectedClassId = widget.timetable!.classId;
      _selectedSubjectId = widget.timetable!.subjectId;
      _selectedTeacherId = widget.timetable!.teacherId;
      _selectedDay = widget.timetable!.day;
      _selectedSeason = widget.timetable!.season;
      _startTimeController.text = widget.timetable!.startTime;
      _endTimeController.text = widget.timetable!.endTime;
      _roomNoController.text = widget.timetable!.roomNo ?? '';
    }
  }

  @override
  void dispose() {
    _startTimeController.dispose();
    _endTimeController.dispose();
    _roomNoController.dispose();
    super.dispose();
  }

  Future<void> _selectTime(TextEditingController controller) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (picked != null) {
      setState(() {
        controller.text = picked.format(context);
      });
    }
  }

  void _saveTimetable() async {
    if (_formKey.currentState!.validate()) {
      final timetable = TimetableModel(
        id: widget.timetable?.id,
        classId: _selectedClassId!,
        subjectId: _selectedSubjectId!,
        teacherId: _selectedTeacherId!,
        day: _selectedDay!,
        startTime: _startTimeController.text,
        endTime: _endTimeController.text,
        roomNo: _roomNoController.text,
        season: _selectedSeason,
      );

      final provider = context.read<TimetableProvider>();
      bool success;
      if (widget.timetable == null) {
        success = await provider.addTimetable(timetable);
      } else {
        success = await provider.updateTimetable(timetable);
      }

      if (mounted) {
        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Timetable saved successfully')),
          );
          Navigator.of(context).pop();
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Failed to save timetable')),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final classes = context.watch<ClassProvider>().classes;
    final subjects = context.watch<SubjectProvider>().subjects;
    final teachers = context.watch<TeacherProvider>().teachers;

    return Scaffold(
      appBar: CustomAppBar(
        title: widget.timetable == null ? 'Add Timetable' : 'Edit Timetable',
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Column(
                    children: [
                      CustomDropdown<int>(
                        label: 'Class',
                        value: _selectedClassId,
                        items: classes.map((c) => c.id!).toList(),
                        itemLabelBuilder: (id) {
                          final c = classes.firstWhere((c) => c.id == id);
                          return c.section != null ? '${c.className} (${c.section})' : c.className;
                        },
                        onChanged: (val) => setState(() => _selectedClassId = val),
                        validator: (val) => val == null ? 'Please select a class' : null,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      CustomDropdown<int>(
                        label: 'Subject',
                        value: _selectedSubjectId,
                        items: subjects.map((s) => s.id!).toList(),
                        itemLabelBuilder: (id) => subjects.firstWhere((s) => s.id == id).subjectName,
                        onChanged: (val) => setState(() => _selectedSubjectId = val),
                        validator: (val) => val == null ? 'Please select a subject' : null,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      CustomDropdown<int>(
                        label: 'Teacher',
                        value: _selectedTeacherId,
                        items: teachers.map((t) => t.id!).toList(),
                        itemLabelBuilder: (id) => teachers.firstWhere((t) => t.id == id).name,
                        onChanged: (val) => setState(() => _selectedTeacherId = val),
                        validator: (val) => val == null ? 'Please select a teacher' : null,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      CustomDropdown<String>(
                        label: 'Season',
                        value: _selectedSeason,
                        items: const ['Summer', 'Winter'],
                        itemLabelBuilder: (season) => season,
                        onChanged: (val) => setState(() => _selectedSeason = val ?? 'Summer'),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      CustomDropdown<String>(
                        label: 'Day',
                        value: _selectedDay,
                        items: _days,
                        itemLabelBuilder: (day) => day,
                        onChanged: (val) => setState(() => _selectedDay = val),
                        validator: (val) => val == null ? 'Please select a day' : null,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Row(
                        children: [
                          Expanded(
                            child: CustomTextField(
                              label: 'Start Time',
                              controller: _startTimeController,
                              readOnly: true,
                              onTap: () => _selectTime(_startTimeController),
                              validator: (val) => val == null || val.isEmpty ? 'Required' : null,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: CustomTextField(
                              label: 'End Time',
                              controller: _endTimeController,
                              readOnly: true,
                              onTap: () => _selectTime(_endTimeController),
                              validator: (val) => val == null || val.isEmpty ? 'Required' : null,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),
                      CustomTextField(
                        label: 'Room No (Optional)',
                        controller: _roomNoController,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              PrimaryButton(
                label: widget.timetable == null ? 'Add Entry' : 'Update Entry',
                onPressed: _saveTimetable,
                width: double.infinity,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
