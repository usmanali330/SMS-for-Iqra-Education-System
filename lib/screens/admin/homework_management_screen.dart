import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import '../../models/class_model.dart';
import '../../models/homework_model.dart';
import '../../models/teacher_model.dart';
import '../../repositories/class_repository.dart';
import '../../repositories/subject_repository.dart';
import '../../repositories/teacher_repository.dart';
import '../../services/homework_pdf_service.dart';
import '../../services/homework_service.dart';
import '../../services/pdf_output_service.dart';

class HomeworkManagementScreen extends StatefulWidget {
  const HomeworkManagementScreen({super.key});
  @override
  State<HomeworkManagementScreen> createState() =>
      _HomeworkManagementScreenState();
}

class _HomeworkManagementScreenState extends State<HomeworkManagementScreen> {
  final _service = HomeworkService();
  final _classes = ClassRepository();
  final _subjects = SubjectRepository();
  final _teachers = TeacherRepository();
  List<ClassModel> _classRows = [];
  List<TeacherModel> _teacherRows = [];
  List<HomeworkModel> _entries = [];
  int? _classId;
  String? _section;
  DateTime _day = DateTime.now();
  bool _loading = true;
  String? _error;
  String _date(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  String get _className =>
      _classRows.where((c) => c.id == _classId).firstOrNull?.className ?? '';
  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      _classRows = await _classes.getAllClasses();
      _teacherRows = await _teachers.getTeachersPage(status: 1, limit: 500);
      if (_classRows.isNotEmpty) {
        _classId ??= _classRows.first.id;
        final c = _classRows.firstWhere((c) => c.id == _classId);
        _section ??= c.section ?? '';
        await _refresh();
      }
      _error = null;
    } catch (_) {
      _error = 'Could not load the homework diary. Please retry.';
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _refresh() async {
    if (_classId == null) return;
    _entries = await _service.diary(
      date: _date(_day),
      classId: _classId,
      section: _section,
    );
    if (mounted) setState(() {});
  }

  void _message(String s) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(s)));
  Future<void> _edit({HomeworkModel? original}) async {
    if (_classRows.isEmpty || _teacherRows.isEmpty) {
      _message('Set up at least one class and active teacher first.');
      return;
    }
    var classId = original?.classId ?? _classId ?? _classRows.first.id!;
    var section =
        original?.section ??
        _classRows.firstWhere((c) => c.id == classId).section ??
        '';
    var subjects = await _subjects.getSubjectsByClass(classId);
    if (!mounted) return;
    int? subjectId =
        original?.subjectId ?? (subjects.isEmpty ? null : subjects.first.id);
    var teacherId = original?.teacherId ?? _teacherRows.first.id!;
    var assignedDate = original?.date ?? _date(_day),
        dueDate = original?.dueDate ?? _date(_day);
    final details = TextEditingController(text: original?.details ?? '');
    String? attachment = original?.attachmentPath;
    final formKey = GlobalKey<FormState>();
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialog) => AlertDialog(
          title: Text(original == null ? 'Assign homework' : 'Edit homework'),
          content: SizedBox(
            width: 460,
            child: SingleChildScrollView(
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    DropdownButtonFormField<int>(
                      initialValue: classId,
                      decoration: const InputDecoration(labelText: 'Class'),
                      items: _classRows
                          .map(
                            (c) => DropdownMenuItem(
                              value: c.id,
                              child: Text(c.className),
                            ),
                          )
                          .toList(),
                      onChanged: (value) async {
                        if (value == null) return;
                        classId = value;
                        subjects = await _subjects.getSubjectsByClass(value);
                        setDialog(
                          () => subjectId = subjects.isEmpty
                              ? null
                              : subjects.first.id,
                        );
                      },
                    ),
                    TextFormField(
                      initialValue: section,
                      decoration: const InputDecoration(labelText: 'Section'),
                      onChanged: (value) => section = value,
                      validator: (value) =>
                          value == null || value.trim().isEmpty
                          ? 'Enter a section'
                          : null,
                    ),
                    DropdownButtonFormField<int>(
                      key: ValueKey(classId),
                      initialValue: subjects.any((s) => s.id == subjectId)
                          ? subjectId
                          : null,
                      decoration: const InputDecoration(labelText: 'Subject'),
                      items: subjects
                          .map(
                            (s) => DropdownMenuItem(
                              value: s.id,
                              child: Text(s.subjectName),
                            ),
                          )
                          .toList(),
                      onChanged: (value) => setDialog(() => subjectId = value),
                      validator: (value) =>
                          value == null ? 'Select a subject' : null,
                    ),
                    DropdownButtonFormField<int>(
                      initialValue: teacherId,
                      decoration: const InputDecoration(labelText: 'Teacher'),
                      items: _teacherRows
                          .map(
                            (t) => DropdownMenuItem(
                              value: t.id,
                              child: Text(t.name),
                            ),
                          )
                          .toList(),
                      onChanged: (value) =>
                          setDialog(() => teacherId = value ?? teacherId),
                    ),
                    TextFormField(
                      initialValue: assignedDate,
                      decoration: const InputDecoration(
                        labelText: 'Date (YYYY-MM-DD)',
                      ),
                      onChanged: (value) => assignedDate = value,
                      validator: (value) =>
                          DateTime.tryParse(value ?? '') == null
                          ? 'Enter a valid date'
                          : null,
                    ),
                    TextFormField(
                      initialValue: dueDate,
                      decoration: const InputDecoration(
                        labelText: 'Due date (YYYY-MM-DD)',
                      ),
                      onChanged: (value) => dueDate = value,
                      validator: (value) =>
                          DateTime.tryParse(value ?? '') == null
                          ? 'Enter a valid due date'
                          : null,
                    ),
                    TextFormField(
                      controller: details,
                      decoration: const InputDecoration(
                        labelText: 'Homework details',
                      ),
                      maxLines: 4,
                      validator: (value) =>
                          value == null || value.trim().isEmpty
                          ? 'Enter homework details'
                          : null,
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            attachment == null
                                ? 'Optional attachment not selected'
                                : attachment!
                                      .split(Platform.pathSeparator)
                                      .last,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        TextButton.icon(
                          onPressed: () async {
                            final file = await FilePicker.platform.pickFiles();
                            if (file?.files.single.path != null)
                              setDialog(
                                () => attachment = file!.files.single.path,
                              );
                          },
                          icon: const Icon(Icons.attach_file),
                          label: const Text('Attach'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => formKey.currentState!.validate()
                  ? Navigator.pop(dialogContext, true)
                  : null,
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
    if (ok == true) {
      try {
        final selectedClass = _classRows.firstWhere((c) => c.id == classId);
        final selectedSubject = subjects.firstWhere((s) => s.id == subjectId);
        final teacher = _teacherRows.firstWhere((t) => t.id == teacherId);
        await _service.save(
          HomeworkModel(
            id: original?.id,
            classId: classId,
            className: selectedClass.className,
            section: section.trim(),
            subjectId: subjectId!,
            subjectName: selectedSubject.subjectName,
            teacherId: teacherId,
            teacherName: teacher.name,
            date: assignedDate,
            dueDate: dueDate,
            details: details.text.trim(),
            attachmentPath: attachment,
            status: original?.status ?? 'Assigned',
          ),
        );
        _day = DateTime.parse(assignedDate);
        _classId = classId;
        _section = section;
        await _refresh();
      } catch (_) {
        _message(
          'Could not save homework. Please check the class, subject, and teacher.',
        );
      }
    }
  }

  Future<void> _copy(HomeworkModel entry) async {
    final date = _date(_day);
    try {
      await _service.copy(entry, date: date, dueDate: date);
      await _refresh();
    } catch (_) {
      _message('Could not copy this homework entry. Please retry.');
    }
  }

  Future<void> _pdf() async {
    try {
      final data = await HomeworkPdfService.buildDiary(
        date: _date(_day),
        className: _className,
        section: _section ?? '',
        entries: _entries,
      );
      await PdfOutputService.previewThenDownload(
        data,
        'Homework_Diary_${_date(_day)}.pdf',
      );
    } catch (_) {
      _message('Could not create the diary PDF. Please retry.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Homework Management')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Wrap(
              spacing: 10,
              runSpacing: 8,
              children: [
                DropdownButton<int>(
                  value: _classId,
                  hint: const Text('Class'),
                  items: _classRows
                      .map(
                        (c) => DropdownMenuItem(
                          value: c.id,
                          child: Text(c.className),
                        ),
                      )
                      .toList(),
                  onChanged: (value) async {
                    if (value == null) return;
                    setState(() => _classId = value);
                    final cls = _classRows.firstWhere((c) => c.id == value);
                    _section = cls.section ?? '';
                    await _refresh();
                  },
                ),
                DropdownButton<String>(
                  value: _section,
                  hint: const Text('Section'),
                  items: _classRows
                      .where((c) => c.id == _classId)
                      .map(
                        (c) => DropdownMenuItem(
                          value: c.section ?? '',
                          child: Text(c.section ?? ''),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    _section = value;
                    _refresh();
                  },
                ),
                OutlinedButton.icon(
                  onPressed: () async {
                    final d = await showDatePicker(
                      context: context,
                      initialDate: _day,
                      firstDate: DateTime(2000),
                      lastDate: DateTime.now().add(const Duration(days: 3650)),
                    );
                    if (d != null) {
                      _day = d;
                      await _refresh();
                    }
                  },
                  icon: const Icon(Icons.calendar_month),
                  label: Text(_date(_day)),
                ),
                FilledButton.icon(
                  onPressed: () => _edit(),
                  icon: const Icon(Icons.add),
                  label: const Text('Assign homework'),
                ),
                OutlinedButton.icon(
                  onPressed: _pdf,
                  icon: const Icon(Icons.picture_as_pdf),
                  label: const Text('Print / Share PDF'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : _error != null
                  ? Center(child: Text(_error!))
                  : _classRows.isEmpty
                  ? const Center(
                      child: Text('Add classes before creating homework.'),
                    )
                  : _entries.isEmpty
                  ? const Center(
                      child: Text(
                        'No homework assigned for this class and date.',
                      ),
                    )
                  : ListView.builder(
                      itemCount: _entries.length,
                      itemBuilder: (ctx, i) {
                        final entry = _entries[i];
                        return Card(
                          child: ListTile(
                            title: Text(entry.subjectName),
                            subtitle: Text(
                              'Teacher: ${entry.teacherName} · Due: ${entry.dueDate}\n${entry.details}\n${entry.status}',
                            ),
                            isThreeLine: true,
                            leading: const Icon(Icons.menu_book),
                            onTap: entry.attachmentPath == null
                                ? null
                                : () => _openAttachment(entry.attachmentPath!),
                            trailing: PopupMenuButton<String>(
                              onSelected: (value) {
                                if (value == 'copy') _copy(entry);
                                if (value == 'edit') _edit(original: entry);
                                if (value == 'checked')
                                  _service
                                      .markChecked(entry.id!)
                                      .then((_) => _refresh());
                              },
                              itemBuilder: (_) => [
                                const PopupMenuItem(
                                  value: 'copy',
                                  child: Text('Copy to selected date'),
                                ),
                                if (entry.status == 'Assigned')
                                  const PopupMenuItem(
                                    value: 'checked',
                                    child: Text('Mark checked'),
                                  ),
                                const PopupMenuItem(
                                  value: 'edit',
                                  child: Text('Edit'),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openAttachment(String path) async {
    try {
      await PdfOutputService.openFile(path);
    } catch (_) {
      _message(
        'Could not open this attachment. Check that the file is available.',
      );
    }
  }
}
