import 'package:flutter/material.dart';
import '../../models/class_model.dart';
import '../../models/discipline_incident_model.dart';
import '../../models/student_model.dart';
import '../../models/subject_model.dart';
import '../../models/syllabus_topic_model.dart';
import '../../models/teacher_model.dart';
import '../../repositories/class_repository.dart';
import '../../repositories/student_repository.dart';
import '../../repositories/subject_repository.dart';
import '../../repositories/teacher_repository.dart';
import '../../services/pdf_output_service.dart';
import '../../services/student_development_pdf_service.dart';
import '../../services/student_development_service.dart';

class StudentDevelopmentScreen extends StatefulWidget {
  final String initialTab;
  const StudentDevelopmentScreen({super.key, this.initialTab = 'syllabus'});
  @override
  State<StudentDevelopmentScreen> createState() =>
      _StudentDevelopmentScreenState();
}

class _StudentDevelopmentScreenState extends State<StudentDevelopmentScreen>
    with SingleTickerProviderStateMixin {
  final _service = StudentDevelopmentService();
  final _classRepo = ClassRepository();
  final _subjectRepo = SubjectRepository();
  final _teacherRepo = TeacherRepository();
  final _studentRepo = StudentRepository();
  late final TabController _tabs;
  List<ClassModel> classes = [];
  List<SubjectModel> subjects = [];
  List<TeacherModel> teachers = [];
  List<StudentModel> students = [];
  List<SyllabusTopic> topics = [];
  List<DisciplineIncident> incidents = [];
  List<Map<String, Object?>> criteria = [];
  List<Map<String, Object?>> history = [];
  int? classId, subjectId, teacherId;
  String session = '2026-2027';
  bool loading = true;
  String? error;
  String _date(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  @override
  void initState() {
    super.initState();
    final initial = widget.initialTab == 'discipline'
        ? 1
        : widget.initialTab == 'performance'
        ? 2
        : 0;
    _tabs = TabController(length: 3, vsync: this, initialIndex: initial);
    _load();
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => loading = true);
    try {
      classes = await _classRepo.getAllClasses();
      teachers = await _teacherRepo.getTeachersPage(status: 1, limit: 500);
      students = await _studentRepo.getStudentsPage(limit: 500);
      criteria = await _service.criteria();
      classId ??= classes.firstOrNull?.id;
      teacherId ??= teachers.firstOrNull?.id;
      if (classId != null) {
        subjects = await _subjectRepo.getSubjectsByClass(classId!);
        subjectId ??= subjects.firstOrNull?.id;
      }
      await _refresh();
      error = null;
    } catch (e) {
      error = 'Could not load records: $e';
    }
    if (mounted) setState(() => loading = false);
  }

  Future<void> _refresh() async {
    topics = await _service.topics(
      session: session,
      classId: classId,
      subjectId: subjectId,
    );
    incidents = await _service.incidents(classId: classId);
    if (teacherId != null)
      history = await _service.performanceHistory(teacherId!);
    if (mounted) setState(() {});
  }

  void _message(String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  Future<void> _addTopic() async {
    if (classes.isEmpty || subjects.isEmpty) {
      _message('Create a class and subject first.');
      return;
    }
    final chapter = TextEditingController(),
        topic = TextEditingController(),
        term = TextEditingController(text: 'Term 1'),
        planned = TextEditingController(text: _date(DateTime.now())),
        remarks = TextEditingController();
    int? selectedSubject = subjectId ?? subjects.first.id;
    int? selectedTeacher = teachers.firstOrNull?.id;
    final ok = await showDialog<bool>(
      context: context,
      builder: (d) => StatefulBuilder(
        builder: (d, setD) => AlertDialog(
          title: const Text('Add syllabus topic'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  decoration: InputDecoration(
                    labelText: 'Session',
                    hintText: session,
                  ),
                  onChanged: (v) => session = v,
                ),
                TextField(
                  controller: term,
                  decoration: const InputDecoration(labelText: 'Term'),
                ),
                TextField(
                  controller: chapter,
                  decoration: const InputDecoration(labelText: 'Chapter'),
                ),
                TextField(
                  controller: topic,
                  decoration: const InputDecoration(labelText: 'Topic'),
                ),
                DropdownButton<int?>(
                  value: selectedSubject,
                  items: subjects
                      .map(
                        (s) => DropdownMenuItem<int?>(
                          value: s.id,
                          child: Text(s.subjectName),
                        ),
                      )
                      .toList(),
                  onChanged: (v) => setD(() => selectedSubject = v),
                ),
                DropdownButton<int?>(
                  value: selectedTeacher,
                  items: [
                    const DropdownMenuItem<int?>(
                      value: null,
                      child: Text('Unassigned'),
                    ),
                    ...teachers.map(
                      (t) => DropdownMenuItem<int?>(
                        value: t.id,
                        child: Text(t.name),
                      ),
                    ),
                  ],
                  onChanged: (v) => setD(() => selectedTeacher = v),
                ),
                TextField(
                  controller: planned,
                  decoration: const InputDecoration(
                    labelText: 'Planned date (YYYY-MM-DD)',
                  ),
                ),
                TextField(
                  controller: remarks,
                  decoration: const InputDecoration(labelText: 'Remarks'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(d, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(d, true),
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
    if (ok != true || selectedSubject == null || classId == null) return;
    try {
      final cls = classes.firstWhere((c) => c.id == classId);
      final subj = subjects.firstWhere((s) => s.id == selectedSubject);
      final teacher = teachers
          .where((t) => t.id == selectedTeacher)
          .firstOrNull;
      await _service.saveTopic(
        SyllabusTopic(
          session: session,
          classId: classId!,
          subjectId: selectedSubject!,
          term: term.text,
          chapter: chapter.text,
          topic: topic.text,
          teacherId: selectedTeacher,
          plannedDate: planned.text,
          remarks: remarks.text,
          className: cls.className,
          subjectName: subj.subjectName,
          teacherName: teacher?.name,
        ),
      );
      await _refresh();
    } catch (e) {
      _message('Could not save topic: $e');
    }
  }

  Future<void> _copySession() async {
    final source = TextEditingController(text: session),
        target = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (d) => AlertDialog(
        title: const Text('Copy syllabus to new session'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: source,
              decoration: const InputDecoration(labelText: 'Source session'),
            ),
            TextField(
              controller: target,
              decoration: const InputDecoration(labelText: 'New session'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(d, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(d, true),
            child: const Text('Copy'),
          ),
        ],
      ),
    );
    if (ok == true) {
      try {
        final n = await _service.copySession(source.text, target.text);
        session = target.text;
        await _refresh();
        _message('Copied $n topics with statuses reset.');
      } catch (e) {
        _message('Could not copy syllabus: $e');
      }
    }
  }

  Future<void> _recordIncident() async {
    if (students.isEmpty) {
      _message('Add students first.');
      return;
    }
    int studentId = students.first.id!;
    String type = 'Behaviour',
        severity = 'Low',
        action = 'Warning',
        reporter = 'Admin';
    final date = TextEditingController(text: _date(DateTime.now())),
        description = TextEditingController(),
        fine = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (d) => StatefulBuilder(
        builder: (d, setD) => AlertDialog(
          title: const Text('Record discipline incident'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButton<int>(
                  value: studentId,
                  items: students
                      .map(
                        (s) => DropdownMenuItem(
                          value: s.id,
                          child: Text('${s.firstName} ${s.lastName ?? ''}'),
                        ),
                      )
                      .toList(),
                  onChanged: (v) => setD(() => studentId = v!),
                ),
                TextField(
                  controller: date,
                  decoration: const InputDecoration(
                    labelText: 'Date (YYYY-MM-DD)',
                  ),
                ),
                DropdownButton<String>(
                  value: type,
                  items:
                      [
                            'Behaviour',
                            'Academic',
                            'Attendance',
                            'Property',
                            'Other',
                          ]
                          .map(
                            (v) => DropdownMenuItem(value: v, child: Text(v)),
                          )
                          .toList(),
                  onChanged: (v) => setD(() => type = v!),
                ),
                DropdownButton<String>(
                  value: severity,
                  items: ['Low', 'Medium', 'High', 'Critical']
                      .map((v) => DropdownMenuItem(value: v, child: Text(v)))
                      .toList(),
                  onChanged: (v) => setD(() => severity = v!),
                ),
                TextField(
                  controller: description,
                  decoration: const InputDecoration(labelText: 'Description'),
                ),
                DropdownButton<String>(
                  value: action,
                  items: ['Warning', 'Fine', 'Parent meeting', 'Suspension']
                      .map((v) => DropdownMenuItem(value: v, child: Text(v)))
                      .toList(),
                  onChanged: (v) => setD(() => action = v!),
                ),
                if (action == 'Fine')
                  TextField(
                    controller: fine,
                    decoration: const InputDecoration(labelText: 'Fine amount'),
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                  ),
                TextField(
                  decoration: const InputDecoration(labelText: 'Reported by'),
                  onChanged: (v) => reporter = v,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(d, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(d, true),
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
    if (ok == true) {
      try {
        final s = students.firstWhere((x) => x.id == studentId);
        await _service.saveIncident(
          studentId: studentId,
          classId: s.classId,
          date: date.text,
          type: type,
          severity: severity,
          description: description.text,
          action: action,
          reportedBy: reporter,
          fineAmount: action == 'Fine'
              ? ((double.tryParse(fine.text) ?? 0) * 100).round()
              : 0,
        );
        await _refresh();
      } catch (e) {
        _message('Could not save incident: $e');
      }
    }
  }

  Future<void> _confirmFine(DisciplineIncident i) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (d) => AlertDialog(
        title: const Text('Confirm fine fee charge'),
        content: Text(
          'Create a pending fee of ${(i.fineAmount / 100).toStringAsFixed(2)} for ${i.studentName}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(d, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(d, true),
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
    if (ok == true) {
      try {
        await _service.confirmFine(i);
        await _refresh();
      } catch (e) {
        _message('Could not create fee: $e');
      }
    }
  }

  Future<void> _evaluate() async {
    if (teacherId == null) return;
    String periodType = 'Monthly',
        period = _date(DateTime.now()).substring(0, 7);
    final periodController = TextEditingController(text: period);
    final remarks = TextEditingController();
    final scores = <String, double?>{};
    final ctrls = <String, TextEditingController>{};
    final auto = await _service.performanceData(teacherId!, periodType, period);
    for (final c in criteria) {
      final name = c['name'] as String;
      final v = _autoScore(name, auto);
      scores[name] = v;
      ctrls[name] = TextEditingController(text: v?.toStringAsFixed(1) ?? '');
    }
    final ok = await showDialog<bool>(
      context: context,
      builder: (d) => StatefulBuilder(
        builder: (d, setD) => AlertDialog(
          title: const Text('Teacher evaluation'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButton<String>(
                  value: periodType,
                  items: ['Monthly', 'Term']
                      .map((v) => DropdownMenuItem(value: v, child: Text(v)))
                      .toList(),
                  onChanged: (v) => setD(() => periodType = v!),
                ),
                TextField(
                  controller: periodController,
                  decoration: const InputDecoration(labelText: 'Period'),
                  onChanged: (value) => period = value.trim(),
                ),
                ...criteria.map((c) {
                  final n = c['name'] as String;
                  return TextField(
                    controller: ctrls[n],
                    decoration: InputDecoration(
                      labelText: '${n} (${c['weight']}%)',
                      hintText: scores[n] == null ? 'No data' : null,
                    ),
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    onChanged: (v) => scores[n] = double.tryParse(v),
                  );
                }),
                TextField(
                  controller: remarks,
                  decoration: const InputDecoration(labelText: 'Remarks'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(d, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(d, true),
              child: const Text('Save evaluation'),
            ),
          ],
        ),
      ),
    );
    if (ok == true) {
      try {
        await _service.saveEvaluation(
          teacherId: teacherId!,
          periodType: periodType,
          period: period,
          remarks: remarks.text,
          scores: scores,
          criteria: criteria,
          autoData: auto,
        );
        await _refresh();
      } catch (e) {
        _message('Could not save evaluation: $e');
      }
    }
  }

  double? _autoScore(String name, Map<String, Object?> data) {
    if (name.toLowerCase().contains('attendance')) {
      final r = data['attendance'] as Map<String, Object?>?;
      final n = r?['total'] as int? ?? 0;
      return n == 0 ? null : ((r?['present'] as num? ?? 0) / n) * 100;
    }
    if (name.toLowerCase().contains('syllabus')) {
      final r = data['syllabus'] as Map<String, Object?>?;
      final n = r?['total'] as int? ?? 0;
      return n == 0 ? null : ((r?['completed'] as num? ?? 0) / n) * 100;
    }
    if (name.toLowerCase().contains('result'))
      return ((data['results'] as Map<String, Object?>?)?['average'] as num?)
          ?.toDouble();
    return null;
  }

  Future<void> _printClass() async {
    final bytes = await StudentDevelopmentPdfService.classReport(
      'Class discipline report',
      incidents,
    );
    await PdfOutputService.previewThenDownload(bytes, 'Discipline_Report.pdf');
  }

  Future<void> _printWarning(DisciplineIncident i) async {
    final bytes = await StudentDevelopmentPdfService.warningLetter(i);
    await PdfOutputService.previewThenDownload(
      bytes,
      'Warning_${i.studentId}_${i.date}.pdf',
    );
  }

  Future<void> _printSyllabus() async {
    final bytes = await StudentDevelopmentPdfService.syllabusReport(
      'Syllabus · $session',
      topics,
    );
    await PdfOutputService.previewThenDownload(bytes, 'Syllabus_$session.pdf');
  }

  Future<void> _printEvaluation(Map<String, Object?> row) async {
    final t = teachers.where((x) => x.id == row['teacher_id']).firstOrNull;
    final bytes = await StudentDevelopmentPdfService.evaluationReport(
      teacherName: t?.name ?? 'Teacher',
      row: row,
    );
    await PdfOutputService.previewThenDownload(
      bytes,
      'Teacher_Evaluation_${row['period']}.pdf',
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Syllabus, Discipline & Performance')),
    body: Column(
      children: [
        TabBar(
          controller: _tabs,
          tabs: const [
            Tab(text: 'Syllabus'),
            Tab(text: 'Discipline'),
            Tab(text: 'Performance'),
          ],
        ),
        Expanded(
          child: loading
              ? const Center(child: CircularProgressIndicator())
              : error != null
              ? Center(child: Text(error!))
              : TabBarView(
                  controller: _tabs,
                  children: [
                    _syllabusTab(),
                    _disciplineTab(),
                    _performanceTab(),
                  ],
                ),
        ),
      ],
    ),
  );

  Widget _syllabusTab() => Padding(
    padding: const EdgeInsets.all(16),
    child: Column(
      children: [
        Wrap(
          spacing: 8,
          children: [
            SizedBox(
              width: 140,
              child: TextField(
                decoration: InputDecoration(
                  labelText: 'Session',
                  hintText: session,
                ),
                onChanged: (v) => session = v,
              ),
            ),
            DropdownButton<int?>(
              value: classId,
              items: classes
                  .map(
                    (c) => DropdownMenuItem<int?>(
                      value: c.id,
                      child: Text(c.className),
                    ),
                  )
                  .toList(),
              onChanged: (v) async {
                classId = v;
                if (v != null) {
                  subjects = await _subjectRepo.getSubjectsByClass(v);
                  subjectId = subjects.firstOrNull?.id;
                }
                await _refresh();
              },
            ),
            DropdownButton<int?>(
              value: subjectId,
              items: subjects
                  .map(
                    (s) => DropdownMenuItem<int?>(
                      value: s.id,
                      child: Text(s.subjectName),
                    ),
                  )
                  .toList(),
              onChanged: (v) {
                subjectId = v;
                _refresh();
              },
            ),
            OutlinedButton(
              onPressed: _copySession,
              child: const Text('Copy session'),
            ),
            FilledButton(onPressed: _addTopic, child: const Text('Add topic')),
            OutlinedButton(
              onPressed: _printSyllabus,
              child: const Text('Print PDF'),
            ),
          ],
        ),
        Expanded(
          child: topics.isEmpty
              ? const Center(
                  child: Text('No syllabus topics for these filters.'),
                )
              : ListView(
                  children: [
                    ...topics.map(
                      (t) => Card(
                        color: t.isDelayed ? Colors.red.shade50 : null,
                        child: ListTile(
                          title: Text('${t.chapter} · ${t.topic}'),
                          subtitle: Text(
                            '${t.className} · ${t.subjectName} · ${t.term}\n${t.teacherName ?? 'Unassigned'} · Planned ${t.plannedDate}${t.isDelayed ? ' · DELAYED' : ''}',
                          ),
                          trailing: DropdownButton<String>(
                            value: t.status,
                            items: ['Pending', 'In Progress', 'Completed']
                                .map(
                                  (v) => DropdownMenuItem(
                                    value: v,
                                    child: Text(v),
                                  ),
                                )
                                .toList(),
                            onChanged: (v) async {
                              if (v != null) {
                                await _service.updateTopicStatus(t, v);
                                await _refresh();
                              }
                            },
                          ),
                        ),
                      ),
                    ),
                    ..._progressWidgets(),
                  ],
                ),
        ),
      ],
    ),
  );

  List<Widget> _progressWidgets() {
    final groups = <String, List<SyllabusTopic>>{};
    for (final t in topics) {
      groups.putIfAbsent('Class ${t.className}', () => []).add(t);
      groups.putIfAbsent('Subject ${t.subjectName}', () => []).add(t);
      if (t.teacherName != null)
        groups.putIfAbsent('Teacher ${t.teacherName}', () => []).add(t);
    }
    return groups.entries
        .map(
          (e) => ListTile(
            title: Text(e.key),
            trailing: Text(
              '${(100 * e.value.where((t) => t.status == 'Completed').length / e.value.length).toStringAsFixed(0)}%',
            ),
          ),
        )
        .toList();
  }

  Widget _disciplineTab() => Padding(
    padding: const EdgeInsets.all(16),
    child: Column(
      children: [
        Wrap(
          spacing: 8,
          children: [
            DropdownButton<int?>(
              value: classId,
              items: classes
                  .map(
                    (c) => DropdownMenuItem<int?>(
                      value: c.id,
                      child: Text(c.className),
                    ),
                  )
                  .toList(),
              onChanged: (v) {
                classId = v;
                _refresh();
              },
            ),
            FilledButton(
              onPressed: _recordIncident,
              child: const Text('Record incident'),
            ),
            OutlinedButton(
              onPressed: _printClass,
              child: const Text('Class report PDF'),
            ),
          ],
        ),
        Expanded(
          child: incidents.isEmpty
              ? const Center(child: Text('No discipline incidents.'))
              : ListView(
                  children: incidents
                      .map(
                        (i) => Card(
                          child: ListTile(
                            title: Text(
                              '${i.studentName} · ${i.type} (${i.severity})',
                            ),
                            subtitle: Text(
                              '${i.date} · ${i.description}\n${i.action} · ${i.status}${i.fineAmount > 0 ? ' · Fine recorded' : ''}',
                            ),
                            trailing: PopupMenuButton<String>(
                              onSelected: (v) {
                                if (v == 'fine') _confirmFine(i);
                                if (v == 'warning') _printWarning(i);
                                if (v == 'resolve')
                                  _service
                                      .resolveIncident(i.id!)
                                      .then((_) => _refresh());
                              },
                              itemBuilder: (_) => [
                                if (i.fineAmount > 0 && !i.fineConfirmed)
                                  const PopupMenuItem(
                                    value: 'fine',
                                    child: Text('Confirm fine fee'),
                                  ),
                                const PopupMenuItem(
                                  value: 'warning',
                                  child: Text('Print warning'),
                                ),
                                if (i.status == 'Open')
                                  const PopupMenuItem(
                                    value: 'resolve',
                                    child: Text('Resolve'),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
        ),
      ],
    ),
  );

  Widget _performanceTab() => Padding(
    padding: const EdgeInsets.all(16),
    child: Column(
      children: [
        Wrap(
          spacing: 8,
          children: [
            DropdownButton<int?>(
              value: teacherId,
              items: teachers
                  .map(
                    (t) => DropdownMenuItem<int?>(
                      value: t.id,
                      child: Text(t.name),
                    ),
                  )
                  .toList(),
              onChanged: (v) async {
                teacherId = v;
                if (v != null) history = await _service.performanceHistory(v);
                setState(() {});
              },
            ),
            OutlinedButton(
              onPressed: _manageCriteria,
              child: const Text('Criteria weights'),
            ),
            FilledButton(onPressed: _evaluate, child: const Text('Evaluate')),
          ],
        ),
        Expanded(
          child: history.isEmpty
              ? const Center(child: Text('No evaluations recorded.'))
              : ListView(
                  children: history
                      .map(
                        (r) => ListTile(
                          title: Text('${r['period_type']} · ${r['period']}'),
                          subtitle: Text(
                            'Score: ${r['score'] ?? 'No data'} · ${r['remarks'] ?? ''}',
                          ),
                          trailing: IconButton(
                            onPressed: () => _printEvaluation(r),
                            icon: const Icon(Icons.print),
                          ),
                        ),
                      )
                      .toList(),
                ),
        ),
      ],
    ),
  );

  Future<void> _manageCriteria() async {
    final ctrls = {
      for (final c in criteria)
        c['name'] as String: TextEditingController(text: '${c['weight']}'),
    };
    final ok = await showDialog<bool>(
      context: context,
      builder: (d) => AlertDialog(
        title: const Text('Criteria weights (%)'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final c in criteria)
              TextField(
                controller: ctrls[c['name']],
                decoration: InputDecoration(labelText: c['name'] as String),
                keyboardType: TextInputType.number,
              ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(d, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(d, true),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (ok == true) {
      final rows = [
        for (final c in criteria)
          {...c, 'weight': int.tryParse(ctrls[c['name']]!.text) ?? 0},
      ];
      await _service.saveCriteria(rows);
      criteria = await _service.criteria();
      setState(() {});
    }
  }
}
