import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../../models/teacher_model.dart';
import '../../repositories/teacher_repository.dart';
import '../../services/duty_roster_pdf_service.dart';
import '../../services/pdf_output_service.dart';
import '../../services/task_inquiry_service.dart';

class TaskDutyManagementScreen extends StatefulWidget {
  const TaskDutyManagementScreen({super.key});
  @override
  State<TaskDutyManagementScreen> createState() =>
      _TaskDutyManagementScreenState();
}

class _TaskDutyManagementScreenState extends State<TaskDutyManagementScreen>
    with SingleTickerProviderStateMixin {
  final _service = TaskInquiryService();
  final _search = TextEditingController();
  late final TabController _tabs = TabController(length: 2, vsync: this)
    ..addListener(() {
      if (mounted) setState(() {});
    });
  List<TeacherModel> _staff = [];
  List<Map<String, Object?>> _tasks = [], _duties = [];
  String? _status;
  DateTime _week = DateTime.now();
  bool _loading = true;
  String? _error;
  static const _days = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];
  String _date(DateTime d) => d.toIso8601String().substring(0, 10);
  void _message(String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _search.dispose();
    _tabs.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      _staff = await TeacherRepository().getTeachersPage(status: 1, limit: 500);
      _tasks = await _service.tasks(query: _search.text, status: _status);
      _duties = await _service.duties();
    } catch (e) {
      _error = 'Could not load tasks and duties: $e';
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _editTask({Map<String, Object?>? task}) async {
    if (_staff.isEmpty) {
      _message('Add an active staff member before assigning a task.');
      return;
    }
    final form = GlobalKey<FormState>();
    final title = TextEditingController(text: task?['title'] as String? ?? '');
    final details = TextEditingController(
      text: task?['details'] as String? ?? '',
    );
    final remarks = TextEditingController(
      text: task?['remarks'] as String? ?? '',
    );
    var staffId =
        (task?['assigned_staff_id'] as num?)?.toInt() ?? _staff.first.id!;
    var priority = task?['priority'] as String? ?? 'Normal';
    var status = task?['status'] as String? ?? 'Open';
    var due =
        DateTime.tryParse(task?['due_date'] as String? ?? '') ?? DateTime.now();
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, refresh) => AlertDialog(
          title: Text(task == null ? 'New task' : 'Edit task'),
          content: SizedBox(
            width: 440,
            child: Form(
              key: form,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextFormField(
                      controller: title,
                      decoration: const InputDecoration(labelText: 'Title'),
                      validator: (v) => v == null || v.trim().isEmpty
                          ? 'Enter a title'
                          : null,
                    ),
                    TextFormField(
                      controller: details,
                      decoration: const InputDecoration(labelText: 'Details'),
                      maxLines: 2,
                    ),
                    DropdownButtonFormField<int>(
                      initialValue: staffId,
                      decoration: const InputDecoration(
                        labelText: 'Assigned staff',
                      ),
                      items: _staff
                          .map(
                            (s) => DropdownMenuItem(
                              value: s.id,
                              child: Text(s.name),
                            ),
                          )
                          .toList(),
                      onChanged: (v) => refresh(() => staffId = v ?? staffId),
                    ),
                    DropdownButtonFormField<String>(
                      initialValue: priority,
                      decoration: const InputDecoration(labelText: 'Priority'),
                      items: ['Low', 'Normal', 'High', 'Urgent']
                          .map(
                            (s) => DropdownMenuItem(value: s, child: Text(s)),
                          )
                          .toList(),
                      onChanged: (v) => refresh(() => priority = v ?? priority),
                    ),
                    DropdownButtonFormField<String>(
                      initialValue: status,
                      decoration: const InputDecoration(labelText: 'Status'),
                      items: ['Open', 'In Progress', 'Completed']
                          .map(
                            (s) => DropdownMenuItem(value: s, child: Text(s)),
                          )
                          .toList(),
                      onChanged: (v) => refresh(() => status = v ?? status),
                    ),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Due date'),
                      subtitle: Text(_date(due)),
                      trailing: const Icon(Icons.calendar_month),
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: ctx,
                          initialDate: due,
                          firstDate: DateTime(2000),
                          lastDate: DateTime(2100),
                        );
                        if (picked != null) refresh(() => due = picked);
                      },
                    ),
                    TextFormField(
                      controller: remarks,
                      decoration: const InputDecoration(labelText: 'Remarks'),
                    ),
                  ],
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                if (form.currentState!.validate()) Navigator.pop(ctx, true);
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
    if (saved != true) return;
    try {
      await _service.saveTask({
        'title': title.text.trim(),
        'details': details.text.trim(),
        'assigned_staff_id': staffId,
        'priority': priority,
        'due_date': _date(due),
        'status': status,
        'remarks': remarks.text.trim(),
      }, id: (task?['id'] as num?)?.toInt());
      await _load();
    } catch (e) {
      _message('Could not save task: $e');
    }
  }

  Future<void> _editDuty({Map<String, Object?>? duty}) async {
    if (_staff.isEmpty) {
      _message('Add an active staff member before assigning a duty.');
      return;
    }
    final title = TextEditingController(text: duty?['title'] as String? ?? '');
    final remarks = TextEditingController(
      text: duty?['remarks'] as String? ?? '',
    );
    var staffId =
        (duty?['assigned_staff_id'] as num?)?.toInt() ?? _staff.first.id!;
    var type = duty?['duty_type'] as String? ?? 'Gate';
    var recurrence = duty?['recurrence'] as String? ?? 'Weekly';
    var weekday = (duty?['weekday'] as num?)?.toInt() ?? 1;
    var start = duty?['start_time'] as String? ?? '08:00';
    var end = duty?['end_time'] as String? ?? '08:30';
    final form = GlobalKey<FormState>();
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, refresh) => AlertDialog(
          title: Text(
            duty == null ? 'Add recurring duty' : 'Edit recurring duty',
          ),
          content: SizedBox(
            width: 440,
            child: Form(
              key: form,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextFormField(
                      controller: title,
                      decoration: const InputDecoration(
                        labelText: 'Duty title',
                      ),
                      validator: (v) => v == null || v.trim().isEmpty
                          ? 'Enter a title'
                          : null,
                    ),
                    DropdownButtonFormField<String>(
                      initialValue: type,
                      decoration: const InputDecoration(labelText: 'Type'),
                      items: ['Gate', 'Break', 'Assembly', 'Exam', 'Other']
                          .map(
                            (s) => DropdownMenuItem(value: s, child: Text(s)),
                          )
                          .toList(),
                      onChanged: (v) => refresh(() => type = v ?? type),
                    ),
                    DropdownButtonFormField<int>(
                      initialValue: staffId,
                      decoration: const InputDecoration(
                        labelText: 'Assigned staff',
                      ),
                      items: _staff
                          .map(
                            (s) => DropdownMenuItem(
                              value: s.id,
                              child: Text(s.name),
                            ),
                          )
                          .toList(),
                      onChanged: (v) => refresh(() => staffId = v ?? staffId),
                    ),
                    DropdownButtonFormField<String>(
                      initialValue: recurrence,
                      decoration: const InputDecoration(labelText: 'Repeat'),
                      items: ['Daily', 'Weekly']
                          .map(
                            (s) => DropdownMenuItem(value: s, child: Text(s)),
                          )
                          .toList(),
                      onChanged: (v) =>
                          refresh(() => recurrence = v ?? recurrence),
                    ),
                    if (recurrence == 'Weekly')
                      DropdownButtonFormField<int>(
                        initialValue: weekday,
                        decoration: const InputDecoration(labelText: 'Weekday'),
                        items: List.generate(
                          7,
                          (i) => DropdownMenuItem(
                            value: i + 1,
                            child: Text(_days[i]),
                          ),
                        ),
                        onChanged: (v) => refresh(() => weekday = v ?? weekday),
                      ),
                    TextFormField(
                      initialValue: start,
                      decoration: const InputDecoration(
                        labelText: 'Start time (HH:MM)',
                      ),
                      validator: _validTime,
                      onChanged: (v) => start = v,
                    ),
                    TextFormField(
                      initialValue: end,
                      decoration: const InputDecoration(
                        labelText: 'End time (HH:MM)',
                      ),
                      validator: _validTime,
                      onChanged: (v) => end = v,
                    ),
                    TextFormField(
                      controller: remarks,
                      decoration: const InputDecoration(labelText: 'Remarks'),
                    ),
                  ],
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                if (form.currentState!.validate()) Navigator.pop(ctx, true);
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
    if (saved != true) return;
    try {
      await _service.saveDuty({
        'title': title.text.trim(),
        'duty_type': type,
        'assigned_staff_id': staffId,
        'recurrence': recurrence,
        'weekday': recurrence == 'Daily' ? null : weekday,
        'start_time': start,
        'end_time': end,
        'active': 1,
        'remarks': remarks.text.trim(),
      }, id: (duty?['id'] as num?)?.toInt());
      await _load();
    } catch (e) {
      _message(e.toString().replaceFirst('Bad state: ', ''));
    }
  }

  String? _validTime(String? value) =>
      value != null && RegExp(r'^([01]\d|2[0-3]):[0-5]\d$').hasMatch(value)
      ? null
      : 'Use 24-hour HH:MM';
  Future<void> _printRoster() async {
    try {
      final bytes = Uint8List.fromList(
        await DutyRosterPdfService.build(_week, _duties),
      );
      await PdfOutputService.previewThenDownload(
        bytes,
        'Weekly_Duty_Roster_${_date(_week)}.pdf',
      );
    } catch (e) {
      _message('Could not print roster: $e');
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Tasks & Duties'),
      bottom: TabBar(
        controller: _tabs,
        tabs: const [
          Tab(text: 'Tasks'),
          Tab(text: 'Duty roster'),
        ],
      ),
    ),
    body: _loading
        ? const Center(child: CircularProgressIndicator())
        : _error != null
        ? Center(child: Text(_error!))
        : TabBarView(
            controller: _tabs,
            children: [_tasksView(), _dutiesView()],
          ),
  );

  Widget _tasksView() => Column(
    children: [
      Padding(
        padding: const EdgeInsets.all(16),
        child: Wrap(
          spacing: 10,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            SizedBox(
              width: 260,
              child: TextField(
                controller: _search,
                decoration: const InputDecoration(
                  labelText: 'Search tasks',
                  prefixIcon: Icon(Icons.search),
                ),
                onChanged: (_) => _load(),
              ),
            ),
            DropdownButton<String?>(
              value: _status,
              hint: const Text('All statuses'),
              items: [
                const DropdownMenuItem<String?>(
                  value: null,
                  child: Text('All statuses'),
                ),
                ...['Open', 'In Progress', 'Completed'].map(
                  (s) => DropdownMenuItem<String?>(value: s, child: Text(s)),
                ),
              ],
              onChanged: (v) {
                _status = v;
                _load();
              },
            ),
            FilledButton.icon(
              onPressed: () => _editTask(),
              icon: const Icon(Icons.add),
              label: const Text('Add task'),
            ),
          ],
        ),
      ),
      Expanded(
        child: _tasks.isEmpty
            ? const Center(child: Text('No tasks match these filters.'))
            : ListView(
                children: _tasks.map((t) {
                  final overdue =
                      t['status'] != 'Completed' &&
                      (t['due_date'] as String).compareTo(
                            _date(DateTime.now()),
                          ) <
                          0;
                  return Card(
                    color: overdue
                        ? Theme.of(context).colorScheme.errorContainer
                        : null,
                    child: ListTile(
                      leading: Icon(
                        overdue ? Icons.warning_amber_rounded : Icons.task_alt,
                      ),
                      title: Text(t['title'] as String),
                      subtitle: Text(
                        '${t['staff_name'] ?? 'Unassigned'} · ${t['priority']} · Due ${t['due_date']} · ${t['status']}\n${t['details'] ?? ''}${t['remarks'] == null ? '' : '\n${t['remarks']}'}',
                      ),
                      isThreeLine: true,
                      onTap: () => _editTask(task: t),
                      trailing: PopupMenuButton<String>(
                        onSelected: (v) async {
                          if (v == 'edit') {
                            await _editTask(task: t);
                          } else {
                            await _service.setTaskStatus(
                              (t['id'] as num).toInt(),
                              v,
                            );
                            await _load();
                          }
                        },
                        itemBuilder: (_) => [
                          const PopupMenuItem(
                            value: 'edit',
                            child: Text('Edit'),
                          ),
                          ...['Open', 'In Progress', 'Completed'].map(
                            (s) =>
                                PopupMenuItem(value: s, child: Text('Mark $s')),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
      ),
    ],
  );

  Widget _dutiesView() {
    final monday = DateTime(
      _week.year,
      _week.month,
      _week.day,
    ).subtract(Duration(days: _week.weekday - 1));
    final sunday = monday.add(const Duration(days: 6));
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Wrap(
            spacing: 10,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              OutlinedButton.icon(
                onPressed: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: _week,
                    firstDate: DateTime(2000),
                    lastDate: DateTime(2100),
                  );
                  if (picked != null) setState(() => _week = picked);
                },
                icon: const Icon(Icons.calendar_month),
                label: Text('${_date(monday)} — ${_date(sunday)}'),
              ),
              FilledButton.icon(
                onPressed: () => _editDuty(),
                icon: const Icon(Icons.add),
                label: const Text('Add duty'),
              ),
              OutlinedButton.icon(
                onPressed: _printRoster,
                icon: const Icon(Icons.print),
                label: const Text('Print weekly roster'),
              ),
            ],
          ),
        ),
        Expanded(
          child: _duties.isEmpty
              ? const Center(child: Text('No recurring duties configured.'))
              : ListView(
                  children: [
                    for (var day = 1; day <= 7; day++) ...[
                      if (_duties.any(
                        (d) =>
                            d['recurrence'] == 'Daily' || d['weekday'] == day,
                      )) ...[
                        ListTile(
                          title: Text(
                            _days[day - 1],
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                        ..._duties
                            .where(
                              (d) =>
                                  d['recurrence'] == 'Daily' ||
                                  d['weekday'] == day,
                            )
                            .map(
                              (d) => Card(
                                child: ListTile(
                                  leading: const Icon(Icons.event_available),
                                  title: Text(
                                    '${d['title']} · ${d['duty_type']}',
                                  ),
                                  subtitle: Text(
                                    '${d['start_time']}–${d['end_time']} · ${d['staff_name']}${d['recurrence'] == 'Daily' ? ' · Daily' : ''}\n${d['remarks'] ?? ''}',
                                  ),
                                  isThreeLine: true,
                                  onTap: () => _editDuty(duty: d),
                                  trailing: IconButton(
                                    tooltip: 'Stop recurring duty',
                                    icon: const Icon(Icons.archive_outlined),
                                    onPressed: () async {
                                      await _service.archiveDuty(
                                        (d['id'] as num).toInt(),
                                      );
                                      await _load();
                                    },
                                  ),
                                ),
                              ),
                            ),
                      ],
                    ],
                  ],
                ),
        ),
      ],
    );
  }
}
