import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../models/class_model.dart';
import '../../models/grade_model.dart';
import '../../models/marks_model.dart';
import '../../models/parent_model.dart';
import '../../models/student_model.dart';
import '../../models/subject_model.dart';
import '../../providers/class_provider.dart';
import '../../providers/exam_provider.dart';
import '../../providers/subject_provider.dart';
import '../../repositories/parent_repository.dart';
import '../../repositories/student_repository.dart';
import '../../themes/app_theme.dart';
import '../../utils/utils.dart';
import '../../widgets/widgets.dart';
import '../../themes/app_tokens.dart';

class MarksEntryScreen extends StatefulWidget {
  const MarksEntryScreen({super.key});

  @override
  State<MarksEntryScreen> createState() => _MarksEntryScreenState();
}

class _MarksEntryScreenState extends State<MarksEntryScreen> {
  static const int _studentPageSize = 80;

  final _searchController = TextEditingController();
  final _totalMarksController = TextEditingController(text: '100');
  final Map<int, TextEditingController> _markControllers = {};
  final Map<int, ParentModel?> _parentsById = {};
  final Map<int, String> _originalMarkTexts = {};
  final Set<int> _originalAbsentStudentIds = {};
  final Set<int> _absentStudentIds = {};
  final Set<int> _selectedStudentIds = {};
  final ParentRepository _parentRepository = ParentRepository();
  final StudentRepository _studentRepository = StudentRepository();

  int? _examId;
  int? _subjectId;
  int? _classId;
  String? _className;
  String? _section;
  List<StudentModel> _loadedStudents = [];
  int _studentOffset = 0;
  int _totalClassStudents = 0;
  bool _hasMoreStudents = false;
  bool _isPreparing = true;
  bool _isLoadingStudents = false;
  bool _isLoadingMoreStudents = false;
  bool _isSaving = false;
  final Set<int> _savingStudentIds = {};
  String? _loadError;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _preparePage());
  }

  @override
  void dispose() {
    _searchController.dispose();
    _totalMarksController.dispose();
    for (final controller in _markControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _preparePage() async {
    setState(() {
      _isPreparing = true;
      _loadError = null;
    });

    try {
      final examProvider = context.read<ExamProvider>();
      final classProvider = context.read<ClassProvider>();
      final subjectProvider = context.read<SubjectProvider>();

      await Future.wait([
        examProvider.fetchExams(),
        examProvider.fetchGrades(),
        classProvider.fetchAllClasses(),
        subjectProvider.fetchAllSubjects(),
      ]);
    } catch (error) {
      _loadError = 'Could not load the requested data. Please try again.';
    } finally {
      if (mounted) setState(() => _isPreparing = false);
    }
  }

  List<ClassModel> _classesForName(List<ClassModel> classes) {
    if (_className == null) return [];
    return classes.where((c) => c.className == _className).toList();
  }

  List<String> _classNames(List<ClassModel> classes) {
    final names = classes.map((c) => c.className).toSet().toList()..sort();
    return names;
  }

  List<String> _sections(List<ClassModel> classes) {
    final sections =
        _classesForName(classes)
            .map(
              (c) => (c.section == null || c.section!.trim().isEmpty)
                  ? 'General'
                  : c.section!.trim(),
            )
            .toSet()
            .toList()
          ..sort();
    return sections;
  }

  bool _classUsesSections(List<ClassModel> classes) {
    return _classesForName(
      classes,
    ).any((c) => c.section != null && c.section!.trim().isNotEmpty);
  }

  bool _hasRequiredFilters(List<ClassModel> classes) {
    final sectionRequired = _className != null && _classUsesSections(classes);
    return _examId != null &&
        _className != null &&
        _classId != null &&
        _subjectId != null &&
        (!sectionRequired || _section != null);
  }

  List<SubjectModel> _subjectsForSelectedClass(List<SubjectModel> subjects) {
    if (_classId == null) return [];
    return subjects.where((s) => s.classId == _classId).toList();
  }

  List<StudentModel> _selectedStudents() {
    if (_classId == null) return [];
    final query = _searchController.text.trim().toLowerCase();
    final filtered = _loadedStudents.where((student) {
      final matchesClass = student.classId == _classId;
      if (!matchesClass) return false;
      if (query.isEmpty) return true;
      final name = _studentName(student).toLowerCase();
      final roll = (student.rollNo ?? '').toLowerCase();
      return name.contains(query) || roll.contains(query);
    }).toList();
    filtered.sort((a, b) {
      final aRoll = int.tryParse(a.rollNo ?? '');
      final bRoll = int.tryParse(b.rollNo ?? '');
      if (aRoll != null && bRoll != null) return aRoll.compareTo(bRoll);
      return (a.rollNo ?? '').compareTo(b.rollNo ?? '');
    });
    return filtered;
  }

  Future<void> _onClassNameChanged(
    String? className,
    List<ClassModel> classes,
  ) async {
    final matching = classes.where((c) => c.className == className).toList();
    final usesSections = matching.any(
      (c) => c.section != null && c.section!.trim().isNotEmpty,
    );
    final first = matching.isEmpty ? null : matching.first;
    setState(() {
      _className = className;
      _section = usesSections
          ? null
          : first == null
          ? null
          : 'General';
      _classId = usesSections ? null : first?.id;
      _subjectId = null;
      _clearLoadedStudents(disposeControllers: true);
    });
    setState(() => _clearLoadedStudents(disposeControllers: true));
    await _loadSelectionData();
  }

  Future<void> _onSectionChanged(
    String? section,
    List<ClassModel> classes,
  ) async {
    final actualSection = section == 'General' ? null : section;
    final selectedClass = _classesForName(classes).firstWhere(
      (c) =>
          (c.section?.trim().isNotEmpty == true ? c.section!.trim() : null) ==
          actualSection,
      orElse: () => _classesForName(classes).first,
    );
    setState(() {
      _section = section;
      _classId = selectedClass.id;
      _subjectId = null;
      _clearLoadedStudents(disposeControllers: true);
    });
    await _loadSelectionData();
  }

  Future<void> _onSubjectChanged(
    int? subjectId,
    List<SubjectModel> subjects,
  ) async {
    final subject = subjects.where((s) => s.id == subjectId).firstOrNull;
    setState(() {
      _subjectId = subjectId;
      _totalMarksController.text =
          (subject?.totalMarks ??
                  context
                      .read<ExamProvider>()
                      .exams
                      .where((e) => e.id == _examId)
                      .firstOrNull
                      ?.totalMarks ??
                  100)
              .toString();
      _clearLoadedStudents(disposeControllers: true);
    });
    await _loadSelectionData();
  }

  Future<void> _loadSelectionData() async {
    final classes = context.read<ClassProvider>().classes;
    if (!_hasRequiredFilters(classes)) {
      setState(() {
        _loadError = null;
        _isLoadingStudents = false;
        _clearLoadedStudents(disposeControllers: true);
      });
      return;
    }
    setState(() {
      _isLoadingStudents = true;
      _loadError = null;
      _studentOffset = 0;
      _totalClassStudents = 0;
      _hasMoreStudents = false;
    });

    try {
      final examProvider = context.read<ExamProvider>();
      await examProvider.fetchMarksByExamAndSubject(_examId!, _subjectId!);
      _totalClassStudents = await _studentRepository.getStudentCount(
        classId: _classId!,
      );
      _loadedStudents = await _studentRepository.getStudentsByClass(
        _classId!,
        limit: _studentPageSize,
        offset: 0,
      );
      _studentOffset = _loadedStudents.length;
      _hasMoreStudents = _studentOffset < _totalClassStudents;
      _sortLoadedStudents();
      await _loadParentsForStudents(_loadedStudents);
      _syncControllers();
    } catch (error) {
      _loadError = 'Could not load the requested data. Please try again.';
    } finally {
      if (mounted) setState(() => _isLoadingStudents = false);
    }
  }

  Future<void> _loadMoreStudents() async {
    if (_isLoadingMoreStudents || !_hasMoreStudents || _classId == null) {
      return;
    }
    setState(() {
      _isLoadingMoreStudents = true;
      _loadError = null;
    });
    try {
      final nextStudents = await _studentRepository.getStudentsByClass(
        _classId!,
        limit: _studentPageSize,
        offset: _studentOffset,
      );
      final existingIds = _loadedStudents
          .where((student) => student.id != null)
          .map((student) => student.id!)
          .toSet();
      _loadedStudents = [
        ..._loadedStudents,
        ...nextStudents.where(
          (student) => student.id == null || !existingIds.contains(student.id),
        ),
      ];
      _studentOffset += nextStudents.length;
      _hasMoreStudents =
          nextStudents.length == _studentPageSize &&
          _studentOffset < _totalClassStudents;
      _sortLoadedStudents();
      await _loadParentsForStudents(_loadedStudents);
      _syncControllers();
    } catch (error) {
      _loadError = 'Could not load the requested data. Please try again.';
    } finally {
      if (mounted) setState(() => _isLoadingMoreStudents = false);
    }
  }

  void _sortLoadedStudents() {
    _loadedStudents.sort((a, b) {
      final aRoll = int.tryParse(a.rollNo ?? '');
      final bRoll = int.tryParse(b.rollNo ?? '');
      if (aRoll != null && bRoll != null) return aRoll.compareTo(bRoll);
      final rollCompare = (a.rollNo ?? '').compareTo(b.rollNo ?? '');
      if (rollCompare != 0) return rollCompare;
      return _studentName(a).compareTo(_studentName(b));
    });
  }

  void _clearLoadedStudents({required bool disposeControllers}) {
    _loadedStudents = [];
    _studentOffset = 0;
    _totalClassStudents = 0;
    _hasMoreStudents = false;
    _parentsById.clear();
    if (disposeControllers) {
      for (final controller in _markControllers.values) {
        controller.dispose();
      }
    }
    _markControllers.clear();
    _originalMarkTexts.clear();
    _originalAbsentStudentIds.clear();
    _absentStudentIds.clear();
    _selectedStudentIds.clear();
  }

  Future<void> _loadParentsForStudents(List<StudentModel> students) async {
    _parentsById.clear();
    final parentIds = students
        .where((s) => s.classId == _classId && s.parentId != null)
        .map((s) => s.parentId!)
        .toSet();
    for (final parentId in parentIds) {
      _parentsById[parentId] = await _parentRepository.getParentById(parentId);
    }
  }

  void _syncControllers() {
    final existing = context.read<ExamProvider>().marks;

    final activeIds = _loadedStudents
        .where((student) => student.id != null)
        .map((student) => student.id!)
        .toSet();
    final staleIds = _markControllers.keys
        .where((studentId) => !activeIds.contains(studentId))
        .toList();
    for (final staleId in staleIds) {
      _markControllers.remove(staleId)?.dispose();
    }

    for (final student in _loadedStudents) {
      final studentId = student.id;
      if (studentId == null) continue;
      final mark = existing
          .where(
            (m) =>
                m.studentId == studentId &&
                m.examId == _examId &&
                m.subjectId == _subjectId,
          )
          .firstOrNull;
      if (!_markControllers.containsKey(studentId)) {
        final isAbsent = mark?.remarks?.toLowerCase() == 'absent';
        final markText = mark == null || isAbsent
            ? ''
            : mark.obtainedMarks.toString();
        _markControllers[studentId] = TextEditingController(text: markText);
        _originalMarkTexts[studentId] = markText;
        if (isAbsent) {
          _absentStudentIds.add(studentId);
          _originalAbsentStudentIds.add(studentId);
        } else {
          _absentStudentIds.remove(studentId);
          _originalAbsentStudentIds.remove(studentId);
        }
      }
    }
  }

  double get _totalMarks =>
      double.tryParse(_totalMarksController.text.trim()) ?? 100;

  String _studentName(StudentModel student) {
    final last = student.lastName?.trim();
    return last == null || last.isEmpty
        ? student.firstName
        : '${student.firstName} $last';
  }

  String _parentName(StudentModel student) {
    final parent = student.parentId == null
        ? null
        : _parentsById[student.parentId];
    final name = parent?.fatherName?.trim();
    final fallback = student.fatherName?.trim();
    if (name != null && name.isNotEmpty) return name;
    if (fallback != null && fallback.isNotEmpty) return fallback;
    return 'Not Available';
  }

  GradeModel? _gradeFor(double obtained, double total) {
    if (total <= 0) return null;
    final pct = (obtained / total) * 100;
    final grades = context.read<ExamProvider>().grades;
    if (grades.isEmpty) return null;
    return grades.firstWhere(
      (g) => pct >= g.minPercentage && pct <= g.maxPercentage,
      orElse: () => grades.last,
    );
  }

  String _gradeName(double obtained, double total) {
    final grade = _gradeFor(obtained, total);
    if (grade != null) return grade.gradeName;
    final pct = total <= 0 ? 0 : (obtained / total) * 100;
    if (pct >= 90) return 'A+';
    if (pct >= 80) return 'A';
    if (pct >= 70) return 'B';
    if (pct >= 60) return 'C';
    if (pct >= 50) return 'D';
    return 'F';
  }

  String _status(double obtained, double total) {
    if (total <= 0) return '-';
    return (obtained / total) * 100 >= 40 ? 'Pass' : 'Fail';
  }

  bool _isAbsent(StudentModel student) {
    final id = student.id;
    return id != null && _absentStudentIds.contains(id);
  }

  bool _hasExistingMark(StudentModel student) {
    final id = student.id;
    if (id == null) return false;
    return _originalMarkTexts.containsKey(id) ||
        _originalAbsentStudentIds.contains(id);
  }

  bool _isDirty(StudentModel student) {
    final id = student.id;
    if (id == null) return false;
    final currentText = _markControllers[id]?.text.trim() ?? '';
    return currentText != (_originalMarkTexts[id] ?? '') ||
        _absentStudentIds.contains(id) !=
            _originalAbsentStudentIds.contains(id);
  }

  String _remarks(double? obtained, double total) {
    if (obtained == null) return 'Pending';
    final grade = _gradeFor(obtained, total);
    final gradeRemarks = grade?.remarks?.trim();
    if (gradeRemarks != null && gradeRemarks.isNotEmpty) {
      return gradeRemarks;
    }
    return _status(obtained, total) == 'Pass'
        ? 'Satisfactory'
        : 'Needs improvement';
  }

  String? _validateMarks(String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return null;
    final value = double.tryParse(trimmed);
    if (value == null) return 'Numbers only';
    if (value < 0) return 'No negative marks';
    if (value > _totalMarks) return 'Max ${_totalMarks.toStringAsFixed(0)}';
    return null;
  }

  String? _validateStudentInput(StudentModel student) {
    if (_isAbsent(student)) return null;
    return _validateMarks(_markControllers[student.id]?.text ?? '');
  }

  List<MarksModel>? _buildMarksPayload(List<StudentModel> students) {
    if (_examId == null || _subjectId == null || _classId == null) return null;
    final total = _totalMarks;
    if (total <= 0) {
      _showSnack('Total marks must be greater than zero.', isError: true);
      return null;
    }

    final marks = <MarksModel>[];
    for (final student in students) {
      final studentId = student.id;
      if (studentId == null) continue;
      if (_isAbsent(student)) {
        marks.add(
          MarksModel(
            studentId: studentId,
            examId: _examId!,
            subjectId: _subjectId!,
            obtainedMarks: 0,
            totalMarks: total,
            grade: null,
            remarks: 'Absent',
          ),
        );
        continue;
      }
      final controller = _markControllers[studentId];
      final text = controller?.text.trim() ?? '';
      if (text.isEmpty) continue;
      final validation = _validateMarks(text);
      if (validation != null) {
        _showSnack('${_studentName(student)}: $validation', isError: true);
        return null;
      }
      final obtained = double.parse(text);
      final grade = _gradeName(obtained, total);
      final remarks = _remarks(obtained, total);
      marks.add(
        MarksModel(
          studentId: studentId,
          examId: _examId!,
          subjectId: _subjectId!,
          obtainedMarks: obtained,
          totalMarks: total,
          grade: grade,
          remarks: remarks,
        ),
      );
    }

    if (marks.isEmpty) {
      _showSnack('Enter marks for at least one student.', isError: true);
      return null;
    }
    return marks;
  }

  Future<void> _saveStudentMark(StudentModel student) async {
    final studentId = student.id;
    if (studentId == null || _savingStudentIds.contains(studentId)) return;
    final payload = _buildMarksPayload([student]);
    if (payload == null) return;
    final examProvider = context.read<ExamProvider>();
    if (_hasExistingMark(student) &&
        _isDirty(student) &&
        !await _confirmOverwrite([student])) {
      return;
    }
    if (!mounted) return;

    setState(() => _savingStudentIds.add(studentId));
    try {
      final saved = await examProvider.saveMarks(payload);
      if (!saved) {
        _showSnack(
          examProvider.errorMessage ?? 'Failed to save marks.',
          isError: true,
        );
        return;
      }
      await examProvider.fetchMarksByExamAndSubject(_examId!, _subjectId!);
      _commitOriginalValues([student]);
      _syncControllers();
      _showSnack('${_studentName(student)} marks saved and result updated.');
    } finally {
      if (mounted) {
        setState(() => _savingStudentIds.remove(studentId));
      }
    }
  }

  Future<void> _saveAll(List<StudentModel> students) async {
    if (_isSaving) return;
    final payload = _buildMarksPayload(students);
    if (payload == null) return;
    final examProvider = context.read<ExamProvider>();
    final overwrites = students
        .where((student) => _hasExistingMark(student) && _isDirty(student))
        .toList();
    if (overwrites.isNotEmpty && !await _confirmOverwrite(overwrites)) {
      return;
    }
    if (!mounted) return;

    setState(() => _isSaving = true);
    try {
      final saved = await examProvider.saveMarks(payload);
      if (!saved) {
        _showSnack(
          examProvider.errorMessage ?? 'Failed to save marks.',
          isError: true,
        );
        return;
      }
      await examProvider.fetchMarksByExamAndSubject(_examId!, _subjectId!);
      _commitOriginalValues(students);
      _syncControllers();
      _showSnack('Marks saved, results recalculated, and DMC data is ready.');
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _clearUnsavedMarks() async {
    final dirtyStudents = _loadedStudents.where(_isDirty).toList();
    if (dirtyStudents.isEmpty) {
      _showSnack('No unsaved marks to clear.');
      return;
    }
    final confirmed = await _confirmAction(
      title: 'Clear Unsaved Marks?',
      message:
          'This will clear unsaved mark values for ${dirtyStudents.length} edited student(s). Saved records will remain in SQLite.',
      confirmLabel: 'Clear',
      destructive: true,
    );
    if (!confirmed) return;
    setState(() {
      for (final student in dirtyStudents) {
        final id = student.id;
        if (id == null) continue;
        _markControllers[id]?.clear();
        _absentStudentIds.remove(id);
      }
    });
  }

  Future<void> _markAbsent(List<StudentModel> students) async {
    if (students.isEmpty) return;
    setState(() {
      for (final student in students) {
        final id = student.id;
        if (id == null) continue;
        _markControllers[id]?.clear();
        _absentStudentIds.add(id);
      }
    });
  }

  Future<void> _markSelectedAbsent() async {
    final selected = _loadedStudents
        .where((student) => _selectedStudentIds.contains(student.id))
        .toList();
    if (selected.isEmpty) {
      _showSnack('Select at least one student first.', isError: true);
      return;
    }
    await _markAbsent(selected);
  }

  void _copyTotalMarks(List<StudentModel> students) {
    final total = _totalMarks.toStringAsFixed(_totalMarks % 1 == 0 ? 0 : 2);
    setState(() {
      for (final student in students) {
        final id = student.id;
        if (id != null) {
          _markControllers[id]?.text = total;
          _absentStudentIds.remove(id);
        }
      }
    });
  }

  Future<void> _resetUnsavedChanges() async {
    final dirtyCount = _loadedStudents.where(_isDirty).length;
    if (dirtyCount > 0) {
      final confirmed = await _confirmAction(
        title: 'Reset Changes?',
        message:
            'This will restore saved marks for $dirtyCount edited student(s).',
        confirmLabel: 'Reset',
      );
      if (!confirmed) return;
    }
    setState(() => _clearLoadedStudents(disposeControllers: true));
    await _loadSelectionData();
  }

  Future<bool> _confirmOverwrite(List<StudentModel> students) {
    return _confirmAction(
      title: 'Overwrite Existing Marks?',
      message:
          '${students.length} selected record(s) already have saved marks. Do you want to update the existing marks instead of keeping the old values?',
      confirmLabel: 'Update Marks',
    );
  }

  Future<bool> _confirmAction({
    required String title,
    required String message,
    required String confirmLabel,
    bool destructive = false,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: destructive
                ? FilledButton.styleFrom(backgroundColor: AppTheme.errorRed)
                : null,
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(confirmLabel),
          ),
        ],
      ),
    );
    return result == true;
  }

  void _commitOriginalValues(List<StudentModel> students) {
    for (final student in students) {
      final id = student.id;
      if (id == null) continue;
      if (_absentStudentIds.contains(id)) {
        _originalMarkTexts[id] = '';
        _originalAbsentStudentIds.add(id);
      } else {
        _originalMarkTexts[id] = _markControllers[id]?.text.trim() ?? '';
        _originalAbsentStudentIds.remove(id);
      }
    }
  }

  void _showSnack(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? AppTheme.errorRed : AppTokens.success,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final exams = context.watch<ExamProvider>().exams;
    final classes = context.watch<ClassProvider>().classes;
    final subjects = context.watch<SubjectProvider>().subjects;
    final selectedStudents = _selectedStudents();
    final classNames = _classNames(classes);
    final sections = _sections(classes);
    final subjectOptions = _subjectsForSelectedClass(subjects);

    return Scaffold(
      appBar: const CustomAppBar(title: 'Class Marks Entry'),
      body: _isPreparing && exams.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _preparePage,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const ModuleHeader(
                      title: 'Class-Based Marks Entry',
                      subtitle:
                          'Select exam, class, section, and subject to enter marks for the full class',
                      showBackButton: false,
                    ),
                    if (_loadError != null) ...[
                      const SizedBox(height: AppSpacing.lg),
                      _buildErrorState(),
                    ],
                    const SizedBox(height: AppSpacing.lg),
                    _buildFilters(
                      exams,
                      classes,
                      classNames,
                      sections,
                      subjectOptions,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    if (!_hasRequiredFilters(classes))
                      EmptyState(
                        icon: Icons.filter_alt_rounded,
                        title: 'Select marks filters',
                        message: _missingFilterMessage(classes),
                      )
                    else if (_isLoadingStudents)
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.all(AppSpacing.xl),
                          child: CircularProgressIndicator(),
                        ),
                      )
                    else if (selectedStudents.isEmpty)
                      const EmptyState(
                        icon: Icons.people_outline_rounded,
                        title: 'No students found',
                        message:
                            'No active students match this class/section or search query.',
                      )
                    else
                      _buildMarksArea(selectedStudents),
                  ],
                ),
              ),
            ),
    );
  }

  String _missingFilterMessage(List<ClassModel> classes) {
    if (_examId == null) return 'Select an examination first.';
    if (_className == null) return 'Select a class.';
    if (_classUsesSections(classes) && _section == null) {
      return 'Select a section for this class.';
    }
    if (_subjectId == null) return 'Select a subject for the selected class.';
    return 'Choose exam, class, section, and subject to load students.';
  }

  Widget _buildErrorState() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final retry = TextButton.icon(
              onPressed: () {
                final classes = context.read<ClassProvider>().classes;
                if (_hasRequiredFilters(classes)) {
                  _loadSelectionData();
                } else {
                  _preparePage();
                }
              },
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Retry'),
            );
            if (constraints.maxWidth < 520) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.error_outline_rounded,
                        color: AppTheme.errorRed,
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(child: Text(_loadError!)),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Align(alignment: Alignment.centerRight, child: retry),
                ],
              );
            }
            return Row(
              children: [
                const Icon(
                  Icons.error_outline_rounded,
                  color: AppTheme.errorRed,
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(child: Text(_loadError!)),
                retry,
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildFilters(
    List exams,
    List<ClassModel> classes,
    List<String> classNames,
    List<String> sections,
    List<SubjectModel> subjectOptions,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isDesktop = constraints.maxWidth >= 1100;
            final isMobile = constraints.maxWidth < 620;
            final tabletWidth = (constraints.maxWidth - AppSpacing.md) / 2;
            final fieldWidth = isDesktop
                ? (constraints.maxWidth - (AppSpacing.md * 4)) / 5
                : isMobile
                ? constraints.maxWidth
                : tabletWidth;
            final children = [
              _sizedFilter(
                fieldWidth,
                CustomDropdown<int?>(
                  label: 'Exam Name',
                  value: _examId,
                  items: exams.map<int?>((e) => e.id as int?).toList(),
                  itemLabelBuilder: (id) =>
                      exams.where((e) => e.id == id).firstOrNull?.examName ??
                      'Select exam',
                  onChanged: (value) async {
                    setState(() {
                      _examId = value;
                      _clearLoadedStudents(disposeControllers: true);
                    });
                    await _loadSelectionData();
                  },
                ),
              ),
              _sizedFilter(
                fieldWidth,
                CustomDropdown<String?>(
                  label: 'Class',
                  value: _className,
                  items: classNames,
                  itemLabelBuilder: (value) => value ?? 'Select class',
                  onChanged: (value) => _onClassNameChanged(value, classes),
                ),
              ),
              _sizedFilter(
                fieldWidth,
                CustomDropdown<String?>(
                  label: 'Section',
                  value: _section,
                  items: sections,
                  itemLabelBuilder: (value) => value ?? 'Select section',
                  onChanged: (value) {
                    if (_className == null) return;
                    _onSectionChanged(value, classes);
                  },
                ),
              ),
              _sizedFilter(
                fieldWidth,
                CustomDropdown<int?>(
                  label: 'Subject',
                  value: _subjectId,
                  items: subjectOptions.map<int?>((s) => s.id).toList(),
                  itemLabelBuilder: (id) =>
                      subjectOptions
                          .where((s) => s.id == id)
                          .firstOrNull
                          ?.subjectName ??
                      'Select subject',
                  onChanged: (value) {
                    if (_classId == null) return;
                    _onSubjectChanged(value, subjectOptions);
                  },
                ),
              ),
              _sizedFilter(
                fieldWidth,
                CustomTextField(
                  controller: _totalMarksController,
                  label: 'Total Marks',
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: [_decimalFormatter()],
                  onChanged: (_) => setState(() {}),
                ),
              ),
            ];

            if (isDesktop) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: _withHorizontalSpacing(
                      children.map((child) => Expanded(child: child)).toList(),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _buildSetupActions(),
                ],
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  spacing: AppSpacing.md,
                  runSpacing: AppSpacing.md,
                  children: children,
                ),
                const SizedBox(height: AppSpacing.md),
                _buildSetupActions(),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildSetupActions() {
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      alignment: WrapAlignment.end,
      children: [
        OutlinedButton.icon(
          onPressed: _showAddClassSectionDialog,
          icon: const Icon(Icons.add_business_rounded),
          label: const Text('Add Class / Section'),
        ),
        OutlinedButton.icon(
          onPressed: _showAddSubjectDialog,
          icon: const Icon(Icons.menu_book_rounded),
          label: const Text('Add Subject'),
        ),
      ],
    );
  }

  Future<void> _showAddClassSectionDialog() async {
    final classController = TextEditingController();
    final sectionController = TextEditingController();
    final formKey = GlobalKey<FormState>();
    var saving = false;

    await showDialog<void>(
      context: context,
      barrierDismissible: !saving,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Add Class / Section'),
          content: SizedBox(
            width: 420,
            child: SingleChildScrollView(
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CustomTextField(
                      label: 'Class Name',
                      controller: classController,
                      required: true,
                      validator: (value) => value?.trim().isEmpty ?? true
                          ? 'Class name is required'
                          : null,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    CustomTextField(
                      label: 'Section Name',
                      controller: sectionController,
                      required: true,
                      validator: (value) => value?.trim().isEmpty ?? true
                          ? 'Section name is required'
                          : null,
                    ),
                  ],
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: saving ? null : () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            PrimaryButton(
              label: 'Save Class',
              isLoading: saving,
              onPressed: saving
                  ? null
                  : () async {
                      if (!(formKey.currentState?.validate() ?? false)) return;
                      setDialogState(() => saving = true);
                      final newClass = ClassModel(
                        className: classController.text.trim(),
                        section: sectionController.text.trim(),
                      );
                      final provider = this.context.read<ClassProvider>();
                      final saved = await provider.saveClass(newClass);
                      if (!dialogContext.mounted) return;
                      if (!saved) {
                        setDialogState(() => saving = false);
                        _showSnack(
                          provider.errorMessage ??
                              'Failed to add class/section.',
                          isError: true,
                        );
                        return;
                      }
                      Navigator.pop(dialogContext);
                      if (!mounted) return;
                      await provider.fetchAllClasses();
                      setState(() {
                        _className = newClass.className;
                        _section = newClass.section;
                        _classId = provider.classes
                            .where(
                              (item) =>
                                  item.className == newClass.className &&
                                  item.section == newClass.section,
                            )
                            .firstOrNull
                            ?.id;
                        _subjectId = null;
                        _clearLoadedStudents(disposeControllers: true);
                      });
                      _showSnack('Class and section added to the database.');
                    },
              width: 140,
            ),
          ],
        ),
      ),
    );
    classController.dispose();
    sectionController.dispose();
  }

  Future<void> _showAddSubjectDialog() async {
    final classes = context.read<ClassProvider>().classes;
    if (classes.isEmpty) {
      _showSnack('Add a class/section before adding a subject.', isError: true);
      return;
    }
    final nameController = TextEditingController();
    final codeController = TextEditingController();
    final totalController = TextEditingController(text: '100');
    final formKey = GlobalKey<FormState>();
    int? selectedClassId = _classId;
    var saving = false;

    await showDialog<void>(
      context: context,
      barrierDismissible: !saving,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Add Subject'),
          content: SizedBox(
            width: 460,
            child: SingleChildScrollView(
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CustomDropdown<int?>(
                      label: 'Class / Section',
                      value: selectedClassId,
                      items: classes.map((item) => item.id).toList(),
                      itemLabelBuilder: (id) {
                        final item = classes
                            .where((c) => c.id == id)
                            .firstOrNull;
                        if (item == null) return 'Select class';
                        final section = item.section?.trim();
                        return section == null || section.isEmpty
                            ? item.className
                            : '${item.className} - $section';
                      },
                      onChanged: (value) {
                        if (saving) return;
                        setDialogState(() => selectedClassId = value);
                      },
                      required: true,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    CustomTextField(
                      label: 'Subject Name',
                      controller: nameController,
                      required: true,
                      validator: (value) => value?.trim().isEmpty ?? true
                          ? 'Subject name is required'
                          : null,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    CustomTextField(
                      label: 'Subject Code',
                      controller: codeController,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    CustomTextField(
                      label: 'Total Marks',
                      controller: totalController,
                      required: true,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      validator: (value) {
                        final total = int.tryParse(value?.trim() ?? '');
                        return total == null || total <= 0
                            ? 'Enter valid total marks'
                            : null;
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: saving ? null : () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            PrimaryButton(
              label: 'Save Subject',
              isLoading: saving,
              onPressed: saving
                  ? null
                  : () async {
                      if (!(formKey.currentState?.validate() ?? false) ||
                          selectedClassId == null) {
                        if (selectedClassId == null) {
                          _showSnack('Select a class/section.', isError: true);
                        }
                        return;
                      }
                      setDialogState(() => saving = true);
                      final subject = SubjectModel(
                        subjectName: nameController.text.trim(),
                        subjectCode: codeController.text.trim().isEmpty
                            ? null
                            : codeController.text.trim(),
                        classId: selectedClassId,
                        totalMarks: int.parse(totalController.text.trim()),
                      );
                      final provider = this.context.read<SubjectProvider>();
                      final saved = await provider.addSubject(subject);
                      if (!dialogContext.mounted) return;
                      if (!saved) {
                        setDialogState(() => saving = false);
                        _showSnack(
                          provider.errorMessage ?? 'Failed to add subject.',
                          isError: true,
                        );
                        return;
                      }
                      Navigator.pop(dialogContext);
                      if (!mounted) return;
                      await provider.fetchAllSubjects();
                      final created = provider.subjects
                          .where(
                            (item) =>
                                item.classId == selectedClassId &&
                                item.subjectName == subject.subjectName,
                          )
                          .firstOrNull;
                      final selectedClass = classes
                          .where((item) => item.id == selectedClassId)
                          .firstOrNull;
                      setState(() {
                        _classId = selectedClassId;
                        _className = selectedClass?.className;
                        _section = selectedClass == null
                            ? null
                            : (selectedClass.section?.trim().isEmpty ?? true)
                            ? 'General'
                            : selectedClass.section!.trim();
                        _subjectId = created?.id;
                        _totalMarksController.text =
                            subject.totalMarks?.toString() ?? '100';
                        _clearLoadedStudents(disposeControllers: true);
                      });
                      await _loadSelectionData();
                      _showSnack('Subject added to the database.');
                    },
              width: 140,
            ),
          ],
        ),
      ),
    );
    nameController.dispose();
    codeController.dispose();
    totalController.dispose();
  }

  Widget _sizedFilter(double? width, Widget child) {
    return SizedBox(width: width, child: child);
  }

  List<Widget> _withHorizontalSpacing(List<Widget> children) {
    return [
      for (var i = 0; i < children.length; i++) ...[
        if (i > 0) const SizedBox(width: AppSpacing.md),
        children[i],
      ],
    ];
  }

  Widget _buildMarksArea(List<StudentModel> students) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LayoutBuilder(
              builder: (context, constraints) {
                final compact = constraints.maxWidth < 760;
                if (compact) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildSearchField(),
                      const SizedBox(height: AppSpacing.md),
                      _buildActions(students),
                    ],
                  );
                }
                final searchWidth = (constraints.maxWidth * 0.30)
                    .clamp(280.0, 380.0)
                    .toDouble();
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(width: searchWidth, child: _buildSearchField()),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(child: _buildActions(students)),
                  ],
                );
              },
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              '${students.length} shown • ${_loadedStudents.length} loaded of $_totalClassStudents students. Unsaved marks stay visible while scrolling.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: AppSpacing.lg),
            LayoutBuilder(
              builder: (context, constraints) {
                if (constraints.maxWidth < 700) {
                  return _buildStudentCards(students);
                }
                return _buildMarksTable(students, constraints.maxWidth);
              },
            ),
            if (_hasMoreStudents) ...[
              const SizedBox(height: AppSpacing.lg),
              Align(
                alignment: Alignment.center,
                child: PrimaryButton(
                  label: 'Load More Students',
                  icon: Icons.expand_more_rounded,
                  isLoading: _isLoadingMoreStudents,
                  onPressed: _isLoadingMoreStudents ? null : _loadMoreStudents,
                  width: 220,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSearchField() {
    return CustomTextField(
      controller: _searchController,
      label: 'Search by student name or roll number',
      prefixIcon: Icons.search_rounded,
      onChanged: (_) => setState(() {}),
    );
  }

  Widget _buildActions(List<StudentModel> students) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final fullWidth =
            constraints.maxWidth.isFinite && constraints.maxWidth < 520;
        final buttonWidth = fullWidth ? double.infinity : null;
        return Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          alignment: fullWidth ? WrapAlignment.start : WrapAlignment.end,
          children: [
            _actionButton(
              fullWidth,
              OutlinedButton.icon(
                onPressed: _isSaving ? null : _clearUnsavedMarks,
                icon: const Icon(Icons.clear_all_rounded),
                label: const Text('Clear Unsaved'),
              ),
            ),
            _actionButton(
              fullWidth,
              OutlinedButton.icon(
                onPressed: _isSaving ? null : _markSelectedAbsent,
                icon: const Icon(Icons.person_off_rounded),
                label: const Text('Mark Selected Absent'),
              ),
            ),
            _actionButton(
              fullWidth,
              OutlinedButton.icon(
                onPressed: _isSaving
                    ? null
                    : () => _markAbsent(_loadedStudents),
                icon: const Icon(Icons.group_off_rounded),
                label: const Text('Mark All Absent'),
              ),
            ),
            _actionButton(
              fullWidth,
              OutlinedButton.icon(
                onPressed: _isSaving ? null : () => _copyTotalMarks(students),
                icon: const Icon(Icons.copy_all_rounded),
                label: const Text('Copy Total'),
              ),
            ),
            _actionButton(
              fullWidth,
              OutlinedButton.icon(
                onPressed: _isSaving ? null : _resetUnsavedChanges,
                icon: const Icon(Icons.restore_rounded),
                label: const Text('Reset'),
              ),
            ),
            PrimaryButton(
              label: 'Save / Update Marks',
              icon: Icons.save_rounded,
              isLoading: _isSaving,
              onPressed: _isSaving ? null : () => _saveAll(students),
              width: buttonWidth ?? 190,
              height: 44,
            ),
          ],
        );
      },
    );
  }

  Widget _actionButton(bool fullWidth, Widget child) {
    return SizedBox(
      width: fullWidth ? double.infinity : null,
      height: 44,
      child: child,
    );
  }

  Widget _buildMarksTable(List<StudentModel> students, double width) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: ConstrainedBox(
        constraints: BoxConstraints(minWidth: width),
        child: DataTable(
          columnSpacing: 18,
          horizontalMargin: 16,
          dataRowMinHeight: 58,
          dataRowMaxHeight: 76,
          headingRowColor: WidgetStatePropertyAll(
            AppTheme.primaryBlue.withValues(alpha: 0.08),
          ),
          columns: const [
            DataColumn(label: Text('S#')),
            DataColumn(label: Text('Roll No')),
            DataColumn(label: Text('Student Name')),
            DataColumn(label: Text('Father Name')),
            DataColumn(label: Text('Absent')),
            DataColumn(label: Text('Obtained Marks')),
            DataColumn(label: Text('Total')),
            DataColumn(label: Text('%')),
            DataColumn(label: Text('Grade')),
            DataColumn(label: Text('Status')),
            DataColumn(label: Text('Remarks')),
            DataColumn(label: Text('Action')),
          ],
          rows: [
            for (var i = 0; i < students.length; i++)
              _studentDataRow(i, students[i]),
          ],
        ),
      ),
    );
  }

  DataRow _studentDataRow(int index, StudentModel student) {
    final controller = _markControllers[student.id];
    final text = controller?.text.trim() ?? '';
    final entered = text.isNotEmpty;
    final obtained = double.tryParse(text);
    final displayObtained = obtained ?? 0;
    final total = _totalMarks;
    final validation = _validateStudentInput(student);
    final pct = total > 0 && obtained != null ? (obtained / total) * 100 : 0;
    final studentId = student.id;
    final isSavingRow =
        studentId != null && _savingStudentIds.contains(studentId);
    final isAbsent = _isAbsent(student);
    final isDirty = _isDirty(student);
    final hasError = validation != null;

    return DataRow(
      color: WidgetStateProperty.resolveWith((states) {
        if (hasError) return AppTheme.errorRed.withValues(alpha: 0.08);
        if (isDirty) return AppTheme.warning.withValues(alpha: 0.10);
        return null;
      }),
      cells: [
        DataCell(
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Checkbox(
                value:
                    studentId != null &&
                    _selectedStudentIds.contains(studentId),
                onChanged: studentId == null
                    ? null
                    : (value) {
                        setState(() {
                          if (value == true) {
                            _selectedStudentIds.add(studentId);
                          } else {
                            _selectedStudentIds.remove(studentId);
                          }
                        });
                      },
              ),
              Text('${index + 1}'),
            ],
          ),
        ),
        DataCell(Text(student.rollNo ?? '-')),
        DataCell(Text(_studentName(student))),
        DataCell(Text(_parentName(student))),
        DataCell(
          Checkbox(
            value: isAbsent,
            onChanged: studentId == null || _isSaving
                ? null
                : (value) {
                    setState(() {
                      if (value == true) {
                        _markControllers[studentId]?.clear();
                        _absentStudentIds.add(studentId);
                      } else {
                        _absentStudentIds.remove(studentId);
                      }
                    });
                  },
          ),
        ),
        DataCell(_marksField(controller, validation, isAbsent: isAbsent)),
        DataCell(Text(total.toStringAsFixed(total % 1 == 0 ? 0 : 2))),
        DataCell(
          Text(
            isAbsent
                ? '-'
                : entered
                ? '${pct.toStringAsFixed(1)}%'
                : '-',
          ),
        ),
        DataCell(
          Text(
            isAbsent
                ? '-'
                : entered
                ? _gradeName(displayObtained, total)
                : '-',
          ),
        ),
        DataCell(
          Text(
            isAbsent
                ? 'Absent'
                : entered
                ? _status(displayObtained, total)
                : 'Pending',
          ),
        ),
        DataCell(
          SizedBox(
            width: 150,
            child: Text(isAbsent ? 'Absent' : _remarks(obtained, total)),
          ),
        ),
        DataCell(
          TextButton.icon(
            onPressed: isSavingRow || _isSaving
                ? null
                : () => _saveStudentMark(student),
            icon: isSavingRow
                ? const SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.save_rounded, size: 18),
            label: Text(
              isSavingRow
                  ? 'Saving'
                  : _hasExistingMark(student)
                  ? 'Update'
                  : 'Save',
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStudentCards(List<StudentModel> students) {
    return Column(
      children: [
        for (var i = 0; i < students.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: _studentCard(i, students[i]),
          ),
      ],
    );
  }

  Widget _studentCard(int index, StudentModel student) {
    final controller = _markControllers[student.id];
    final text = controller?.text.trim() ?? '';
    final entered = text.isNotEmpty;
    final obtained = double.tryParse(text);
    final displayObtained = obtained ?? 0;
    final total = _totalMarks;
    final pct = total > 0 && obtained != null ? (obtained / total) * 100 : 0;
    final validation = _validateStudentInput(student);
    final studentId = student.id;
    final isSavingRow =
        studentId != null && _savingStudentIds.contains(studentId);
    final isAbsent = _isAbsent(student);
    final isDirty = _isDirty(student);
    final hasError = _validateStudentInput(student) != null;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: hasError
            ? AppTheme.errorRed.withValues(alpha: 0.06)
            : isDirty
            ? AppTheme.warning.withValues(alpha: 0.08)
            : null,
        border: Border.all(
          color: hasError
              ? AppTheme.errorRed
              : isDirty
              ? AppTheme.warning
              : AppTheme.border,
        ),
        borderRadius: BorderRadius.circular(AppTokens.radius12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${index + 1}. ${_studentName(student)}',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Roll: ${student.rollNo ?? '-'} • Father: ${_parentName(student)}',
          ),
          const SizedBox(height: AppSpacing.md),
          CheckboxListTile(
            value: studentId != null && _selectedStudentIds.contains(studentId),
            contentPadding: EdgeInsets.zero,
            dense: true,
            title: const Text('Select student'),
            controlAffinity: ListTileControlAffinity.leading,
            onChanged: studentId == null
                ? null
                : (value) {
                    setState(() {
                      if (value == true) {
                        _selectedStudentIds.add(studentId);
                      } else {
                        _selectedStudentIds.remove(studentId);
                      }
                    });
                  },
          ),
          CheckboxListTile(
            value: isAbsent,
            contentPadding: EdgeInsets.zero,
            dense: true,
            title: const Text('Absent'),
            controlAffinity: ListTileControlAffinity.leading,
            onChanged: studentId == null || _isSaving
                ? null
                : (value) {
                    setState(() {
                      if (value == true) {
                        _markControllers[studentId]?.clear();
                        _absentStudentIds.add(studentId);
                      } else {
                        _absentStudentIds.remove(studentId);
                      }
                    });
                  },
          ),
          _marksField(
            controller,
            validation,
            fullWidth: true,
            isAbsent: isAbsent,
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.xs,
            children: [
              Text('Total: ${total.toStringAsFixed(total % 1 == 0 ? 0 : 2)}'),
              Text(
                'Percentage: ${isAbsent
                    ? '-'
                    : entered
                    ? '${pct.toStringAsFixed(1)}%'
                    : '-'}',
              ),
              Text(
                'Grade: ${isAbsent
                    ? '-'
                    : entered
                    ? _gradeName(displayObtained, total)
                    : '-'}',
              ),
              Text(
                'Status: ${isAbsent
                    ? 'Absent'
                    : entered
                    ? _status(displayObtained, total)
                    : 'Pending'}',
              ),
              Text(
                'Remarks: ${isAbsent ? 'Absent' : _remarks(obtained, total)}',
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Align(
            alignment: Alignment.centerRight,
            child: PrimaryButton(
              label: isSavingRow ? 'Saving' : 'Save',
              icon: Icons.save_rounded,
              isLoading: isSavingRow,
              onPressed: isSavingRow || _isSaving
                  ? null
                  : () => _saveStudentMark(student),
              width: 120,
              height: 44,
            ),
          ),
        ],
      ),
    );
  }

  Widget _marksField(
    TextEditingController? controller,
    String? validation, {
    bool fullWidth = false,
    bool isAbsent = false,
  }) {
    return SizedBox(
      width: fullWidth ? double.infinity : 130,
      child: TextField(
        controller: controller,
        enabled: controller != null && !isAbsent,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        inputFormatters: [_decimalFormatter()],
        decoration: InputDecoration(
          isDense: false,
          hintText: '0',
          errorText: validation,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: AppTokens.space12,
            vertical: AppTokens.space12,
          ),
        ),
        onChanged: (_) => setState(() {}),
      ),
    );
  }

  TextInputFormatter _decimalFormatter() {
    return TextInputFormatter.withFunction((oldValue, newValue) {
      final text = newValue.text;
      if (text.isEmpty || RegExp(r'^\d{0,4}(\.\d{0,2})?$').hasMatch(text)) {
        return newValue;
      }
      return oldValue;
    });
  }
}
