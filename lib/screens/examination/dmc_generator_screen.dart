import '../../repositories/student_repository.dart';
import '../../repositories/marks_repository.dart';
import '../../repositories/subject_repository.dart';
import 'dart:math' as math;
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/student_model.dart';
import '../../models/exam_model.dart';
import '../../models/marks_model.dart';
import '../../models/result_model.dart';
import '../../models/class_model.dart';
import '../../models/subject_model.dart';
import '../../providers/exam_provider.dart';
import '../../providers/student_provider.dart';
import '../../providers/subject_provider.dart';
import '../../providers/providers.dart';
import '../../services/pdf_output_service.dart';
import '../../services/pdf_service.dart';
import '../../utils/utils.dart';
import '../../widgets/widgets.dart';

class DmcGeneratorScreen extends StatefulWidget {
  const DmcGeneratorScreen({super.key});

  @override
  State<DmcGeneratorScreen> createState() => _DmcGeneratorScreenState();
}

class _DmcGeneratorScreenState extends State<DmcGeneratorScreen> {
  final TextEditingController _studentSearchController =
      TextEditingController();
  int? _selectedExamId;
  StudentModel? _selectedStudent;
  String _classSelectionMode = 'Single Class';
  String _studentSelectionMode = 'All Students in Selected Classes';
  final Set<int> _selectedClassIds = <int>{};
  final Set<int> _selectedStudentIds = <int>{};
  List<StudentModel> _selectionStudents = <StudentModel>[];
  bool _isLoadingSelectionStudents = false;
  bool _isSearching = false;
  bool _isGeneratingBulk = false;
  bool _isProcessingPdf = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ExamProvider>().fetchExams();
      context.read<SchoolSettingsProvider>().loadSettings();
      context.read<SubjectProvider>().fetchAllSubjects();
      context.read<StudentProvider>().fetchSummary(); // To load classes
    });
  }

  Future<void> _searchStudent() async {
    final query = _studentSearchController.text.trim();
    if (query.isEmpty) return;

    setState(() => _isSearching = true);
    try {
      final studentProvider = context.read<StudentProvider>();
      // Search in DB if not found in current list
      await studentProvider.fetchStudents(query: query, refresh: true);

      if (studentProvider.students.isNotEmpty) {
        if (!mounted) return;
        setState(() => _selectedStudent = studentProvider.students.first);
        if (_selectedExamId != null) {
          await _loadData(_selectedStudent!.id!, _selectedExamId!);
        }
      } else {
        if (!mounted) return;
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Student not found')));
      }
    } finally {
      if (mounted) setState(() => _isSearching = false);
    }
  }

  Future<void> _loadData(int studentId, int examId) async {
    final examProvider = context.read<ExamProvider>();
    await examProvider.fetchMarks(examId, studentId);
    await examProvider.fetchResultsByExam(examId);
  }

  @override
  Widget build(BuildContext context) {
    final examProvider = context.watch<ExamProvider>();
    final marks = examProvider.marks;
    final exams = examProvider.exams;

    ResultModel? result;
    if (_selectedStudent != null && _selectedExamId != null) {
      result = examProvider.results
          .where(
            (r) =>
                r.studentId == _selectedStudent!.id &&
                r.examId == _selectedExamId,
          )
          .firstOrNull;
    }

    return Scaffold(
      appBar: const CustomAppBar(title: 'DMC Generator'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ModuleHeader(
              title: 'DMC Generator',
              subtitle: 'Generate and print student detail marks certificates',
              showBackButton: false,
            ),
            const SizedBox(height: AppSpacing.lg),
            _buildSearchSection(exams),
            const SizedBox(height: AppSpacing.lg),
            if (_selectedStudent != null && _selectedExamId != null)
              _buildPreviewSection(
                marks,
                result,
                exams.firstWhere((e) => e.id == _selectedExamId),
              )
            else
              const EmptyState(
                icon: Icons.person_search,
                title: 'No Student Selected',
                message:
                    'Search for a student and select an exam to preview DMC',
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchSection(List<ExamModel> exams) {
    final bool isMobile = ResponsiveSize.isMobile(context);
    final studentProvider = context.watch<StudentProvider>();
    final classes = studentProvider.classes;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final fullWidth = constraints.maxWidth.isFinite
                ? constraints.maxWidth
                : 320.0;
            final searchWidth = isMobile ? fullWidth : 300.0;
            final compactWidth = isMobile ? fullWidth : 220.0;

            return Column(
              children: [
                Wrap(
                  spacing: AppSpacing.md,
                  runSpacing: AppSpacing.md,
                  crossAxisAlignment: WrapCrossAlignment.end,
                  children: [
                    SizedBox(
                      width: searchWidth,
                      child: CustomTextField(
                        controller: _studentSearchController,
                        label: 'Student Name or Roll No',
                        prefixIcon: Icons.person_search,
                        onSubmitted: (_) => _searchStudent(),
                      ),
                    ),
                    SizedBox(
                      width: isMobile ? fullWidth : 200,
                      child: CustomDropdown<int?>(
                        label: 'Exam',
                        value: _selectedExamId,
                        items: exams.map((e) => e.id).toList(),
                        itemLabelBuilder: (id) =>
                            exams.firstWhere((e) => e.id == id).examName,
                        onChanged: (v) {
                          setState(() => _selectedExamId = v);
                          if (_selectedStudent != null && v != null) {
                            _loadData(_selectedStudent!.id!, v);
                          }
                        },
                      ),
                    ),
                    PrimaryButton(
                      label: 'Search',
                      onPressed: _isSearching ? () {} : () => _searchStudent(),
                      icon: _isSearching ? null : Icons.search,
                      isLoading: _isSearching,
                      width: isMobile ? fullWidth : null,
                    ),
                  ],
                ),
                const Divider(height: 32),
                Wrap(
                  spacing: AppSpacing.md,
                  runSpacing: AppSpacing.md,
                  crossAxisAlignment: WrapCrossAlignment.end,
                  children: [
                    SizedBox(
                      width: compactWidth,
                      child: CustomDropdown<String>(
                        label: 'Class Selection',
                        value: _classSelectionMode,
                        items: const [
                          'Single Class',
                          'Multiple Classes',
                          'Select All Classes',
                        ],
                        itemLabelBuilder: (value) => value,
                        onChanged: (value) {
                          if (value == null) return;
                          setState(() {
                            _classSelectionMode = value;
                            _selectedClassIds.clear();
                            if (value == 'Select All Classes') {
                              _selectedClassIds.addAll(
                                classes.map((item) => item.id).whereType<int>(),
                              );
                            }
                            _selectionStudents = [];
                            _selectedStudentIds.clear();
                          });
                        },
                      ),
                    ),
                    SizedBox(
                      width: compactWidth,
                      child: CustomDropdown<String>(
                        label: 'Student Selection',
                        value: _studentSelectionMode,
                        items: const [
                          'Single Student',
                          'Multiple Students',
                          'All Students in Selected Classes',
                        ],
                        itemLabelBuilder: (value) => value,
                        onChanged: (value) {
                          if (value == null) return;
                          setState(() {
                            _studentSelectionMode = value;
                            _selectedStudentIds.clear();
                          });
                        },
                      ),
                    ),
                    OutlinedButton.icon(
                      onPressed: _classSelectionMode == 'Select All Classes'
                          ? null
                          : () => _showClassSelectionDialog(classes),
                      icon: const Icon(Icons.domain),
                      label: Text(
                        _selectedClassIds.isEmpty
                            ? 'Select Classes'
                            : '${_selectedClassIds.length} class/section selected',
                      ),
                    ),
                    if (_studentSelectionMode !=
                        'All Students in Selected Classes')
                      OutlinedButton.icon(
                        onPressed:
                            _selectedClassIds.isEmpty ||
                                _isLoadingSelectionStudents
                            ? null
                            : _showStudentSelectionDialog,
                        icon: const Icon(Icons.groups),
                        label: Text(
                          _selectedStudentIds.isEmpty
                              ? 'Select Students'
                              : '${_selectedStudentIds.length} student(s) selected',
                        ),
                      ),
                    PrimaryButton(
                      label: 'Generate Selected DMCs',
                      onPressed:
                          (_selectedClassIds.isNotEmpty &&
                              _selectedExamId != null &&
                              !_isGeneratingBulk)
                          ? _generateBulkDmc
                          : null,
                      icon: Icons.copy_all,
                      isLoading: _isGeneratingBulk,
                      width: isMobile ? fullWidth : null,
                    ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  String _classLabel(ClassModel item) {
    final section = item.section?.trim();
    return section == null || section.isEmpty
        ? item.className
        : '${item.className} - $section';
  }

  Future<void> _showClassSelectionDialog(List<ClassModel> classes) async {
    final working = Set<int>.from(_selectedClassIds);
    final selected = await showDialog<Set<int>>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(_classSelectionMode),
          content: SizedBox(
            width: 420,
            height: 420,
            child: classes.isEmpty
                ? const Center(child: Text('No classes are available.'))
                : ListView(
                    children: classes.where((item) => item.id != null).map((
                      item,
                    ) {
                      final id = item.id!;
                      final checked = working.contains(id);
                      return CheckboxListTile(
                        value: checked,
                        title: Text(_classLabel(item)),
                        onChanged: (value) => setDialogState(() {
                          if (_classSelectionMode == 'Single Class') {
                            working.clear();
                          }
                          value == true ? working.add(id) : working.remove(id);
                        }),
                      );
                    }).toList(),
                  ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, working),
              child: const Text('Apply'),
            ),
          ],
        ),
      ),
    );
    if (selected == null || !mounted) return;
    setState(() {
      _selectedClassIds
        ..clear()
        ..addAll(selected);
      _selectionStudents = [];
      _selectedStudentIds.clear();
    });
    await _loadSelectionStudents();
  }

  Future<void> _loadSelectionStudents() async {
    if (_selectedClassIds.isEmpty) return;
    setState(() => _isLoadingSelectionStudents = true);
    try {
      final byId = <int, StudentModel>{};
      for (final classId in _selectedClassIds) {
        final students = await StudentRepository().getStudentsByClass(
          classId,
          limit: 10000,
        );
        for (final student in students) {
          if (student.id != null) byId[student.id!] = student;
        }
      }
      final loaded = byId.values.toList()
        ..sort(
          (a, b) =>
              (a.rollNo ?? a.firstName).compareTo(b.rollNo ?? b.firstName),
        );
      if (!mounted) return;
      setState(() => _selectionStudents = loaded);
    } finally {
      if (mounted) setState(() => _isLoadingSelectionStudents = false);
    }
  }

  Future<void> _showStudentSelectionDialog() async {
    if (_selectionStudents.isEmpty) await _loadSelectionStudents();
    if (!mounted) return;
    final working = Set<int>.from(_selectedStudentIds);
    final selected = await showDialog<Set<int>>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(_studentSelectionMode),
          content: SizedBox(
            width: 480,
            height: 460,
            child: _selectionStudents.isEmpty
                ? const Center(
                    child: Text('No students found in the selected classes.'),
                  )
                : ListView(
                    children: _selectionStudents.map((student) {
                      final id = student.id!;
                      return CheckboxListTile(
                        value: working.contains(id),
                        title: Text(
                          '${student.firstName} ${student.lastName ?? ''}'
                              .trim(),
                        ),
                        subtitle: Text('Roll No: ${student.rollNo ?? '-'}'),
                        onChanged: (value) => setDialogState(() {
                          if (_studentSelectionMode == 'Single Student') {
                            working.clear();
                          }
                          value == true ? working.add(id) : working.remove(id);
                        }),
                      );
                    }).toList(),
                  ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, working),
              child: const Text('Apply'),
            ),
          ],
        ),
      ),
    );
    if (selected != null && mounted) {
      setState(() {
        _selectedStudentIds
          ..clear()
          ..addAll(selected);
      });
    }
  }

  Future<void> _generateBulkDmc() async {
    if (_selectedClassIds.isEmpty || _selectedExamId == null) return;

    setState(() => _isGeneratingBulk = true);
    try {
      final examProvider = context.read<ExamProvider>();
      final studentProvider = context.read<StudentProvider>();
      final subjectProvider = context.read<SubjectProvider>();
      final settingsProvider = context.read<SchoolSettingsProvider>();
      await settingsProvider.loadSettings();
      final studentsById = <int, StudentModel>{};
      final marksByKey = <String, MarksModel>{};
      final subjectsById = <int, SubjectModel>{};
      for (final classId in _selectedClassIds) {
        await examProvider.calculateResults(_selectedExamId!, classId);
        final classStudents = await StudentRepository().getStudentsByClass(
          classId,
          limit: 10000,
        );
        for (final student in classStudents) {
          if (student.id != null) studentsById[student.id!] = student;
        }
        final classMarks = await MarksRepository().getMarksByExamAndClass(
          _selectedExamId!,
          classId,
        );
        for (final mark in classMarks) {
          marksByKey['${mark.studentId}_${mark.subjectId}'] = mark;
        }
        final classSubjects = await SubjectRepository().getSubjectsByClass(
          classId,
        );
        for (final subject in classSubjects) {
          if (subject.id != null) subjectsById[subject.id!] = subject;
        }
      }

      var students = studentsById.values.toList();
      if (_studentSelectionMode != 'All Students in Selected Classes') {
        if (_selectedStudentIds.isEmpty) {
          throw Exception('Select at least one student.');
        }
        students = students
            .where((student) => _selectedStudentIds.contains(student.id))
            .toList();
      }
      if (students.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('No students match the current selection'),
            ),
          );
        }
        return;
      }

      students.sort(
        (a, b) => (a.rollNo ?? a.firstName).compareTo(b.rollNo ?? b.firstName),
      );
      final studentIds = students
          .map((student) => student.id)
          .whereType<int>()
          .toSet();
      final allMarks = marksByKey.values
          .where((mark) => studentIds.contains(mark.studentId))
          .toList();

      // 3. Fetch results for this exam
      await examProvider.fetchResultsByExam(_selectedExamId!);
      final results = examProvider.results;

      final subjects = subjectsById.values.toList();
      if (subjectProvider.subjects.isEmpty) {
        await subjectProvider.fetchAllSubjects();
      }

      // 5. Build class labels map
      Map<int, String> classLabels = {};
      for (var s in students) {
        if (s.id != null) {
          classLabels[s.id!] = studentProvider.classLabel(s);
        }
      }

      final exam = examProvider.exams.firstWhere(
        (e) => e.id == _selectedExamId,
      );

      final saveResult = await PdfService.generateBulkDmc(
        students: students,
        exam: exam,
        allMarks: allMarks,
        subjects: subjects,
        results: results,
        classLabels: classLabels,
        schoolName: settingsProvider.documentSchoolName,
        schoolAddress: settingsProvider.schoolAddress,
        schoolPhone: settingsProvider.schoolPhone,
        schoolEmail: settingsProvider.schoolEmail,
        academicSession: settingsProvider.academicSession,
        logoBytes: settingsProvider.schoolLogoBytes,
        fileNameStem: _bulkFileNameStem(exam.examName, students),
        download: true,
      );
      if (!mounted) return;
      if (saveResult != null) _showSavedPdfDialog(saveResult);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not generate the DMCs. Please try again.'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isGeneratingBulk = false);
    }
  }

  String _bulkFileNameStem(String examName, List<StudentModel> students) {
    final year = DateTime.now().year;
    if (_studentSelectionMode == 'Single Student' && students.length == 1) {
      final student = students.first;
      return 'DMC_${student.firstName}_Roll${student.rollNo ?? student.id}_$examName';
    }
    if (_classSelectionMode == 'Select All Classes') {
      return 'DMC_AllClasses_${examName}_$year';
    }
    final classes = context
        .read<StudentProvider>()
        .classes
        .where((item) => _selectedClassIds.contains(item.id))
        .map((item) => _classLabel(item).replaceAll(' - ', ''))
        .join('_');
    return 'DMC_${classes.isEmpty ? 'SelectedStudents' : classes}_${examName}_$year';
  }

  Future<void> _generateSingleDmc({
    required ExamModel exam,
    required List<MarksModel> marks,
    required ResultModel? result,
    required bool download,
  }) async {
    if (_selectedStudent == null || _isProcessingPdf) return;

    setState(() => _isProcessingPdf = true);
    try {
      final examProvider = context.read<ExamProvider>();
      final settingsProvider = context.read<SchoolSettingsProvider>();
      final studentProvider = context.read<StudentProvider>();
      final student = _selectedStudent!;
      final classId = student.classId;
      if (classId == null) {
        throw Exception('Student class is missing. Cannot generate DMC.');
      }
      await settingsProvider.loadSettings();
      await examProvider.calculateResults(exam.id!, classId);
      await examProvider.fetchMarks(exam.id!, student.id!);
      await examProvider.fetchResultsByExam(exam.id!);
      final latestMarks = examProvider.marks;
      final latestResult = examProvider.results
          .where((r) => r.studentId == student.id && r.examId == exam.id)
          .firstOrNull;
      final subjects = await SubjectRepository().getSubjectsByClass(classId);
      final classLabel = studentProvider.classLabel(student);
      final saveResult = await PdfService.generateDmc(
        student: student,
        exam: exam,
        marks: latestMarks,
        subjects: subjects,
        result: latestResult,
        classLabel: classLabel,
        schoolName: settingsProvider.documentSchoolName,
        schoolAddress: settingsProvider.schoolAddress,
        schoolPhone: settingsProvider.schoolPhone,
        schoolEmail: settingsProvider.schoolEmail,
        academicSession: settingsProvider.academicSession,
        logoBytes: settingsProvider.schoolLogoBytes,
        download: download,
      );
      if (!mounted) return;
      if (saveResult != null) {
        _showSavedPdfDialog(saveResult);
      }
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not create the DMC PDF. Please try again.'),
        ),
      );
    } finally {
      if (mounted) setState(() => _isProcessingPdf = false);
    }
  }

  void _showSavedPdfDialog(PdfSaveResult result) {
    PdfOutputService.showSavedSnackBar(context, result);
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('DMC saved'),
        content: SelectableText(result.filePath),
        actions: [
          TextButton.icon(
            onPressed: () => PdfOutputService.openFolder(result.folderPath),
            icon: const Icon(Icons.folder_open),
            label: const Text('Open Folder'),
          ),
          TextButton.icon(
            onPressed: () => PdfOutputService.openFile(result.filePath),
            icon: const Icon(Icons.picture_as_pdf),
            label: const Text('Open File'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Done'),
          ),
        ],
      ),
    );
  }

  Widget _buildPreviewSection(
    List<MarksModel> marks,
    ResultModel? result,
    ExamModel exam,
  ) {
    final bool isMobile = ResponsiveSize.isMobile(context);
    final subjects = context.watch<SubjectProvider>().subjects;
    final settings = context.watch<SchoolSettingsProvider>();

    // A4 portrait preview at 96dpi approximation.
    const double a4Width = 794;
    const double a4Height = 1122;

    return Column(
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final maxWidth = constraints.maxWidth.isFinite
                ? constraints.maxWidth
                : a4Width;
            final scale = maxWidth >= a4Width
                ? 1.0
                : (maxWidth / a4Width).clamp(0.52, 1.0).toDouble();
            final visibleWidth = maxWidth < 320
                ? maxWidth
                : (a4Width * scale).clamp(320.0, a4Width).toDouble();
            final visibleHeight = (a4Height * scale) + 40;

            final preview = SizedBox(
              width: visibleWidth.toDouble(),
              height: visibleHeight,
              child: FittedBox(
                alignment: Alignment.topCenter,
                fit: BoxFit.contain,
                child: SizedBox(
                  width: a4Width,
                  height: a4Height + 40,
                  child: _buildA4DmcPreview(
                    width: a4Width,
                    height: a4Height,
                    exam: exam,
                    marks: marks,
                    subjects: subjects,
                    result: result,
                    settings: settings,
                  ),
                ),
              ),
            );
            return SizedBox(
              height: visibleHeight,
              width: double.infinity,
              child: Center(child: preview),
            );
          },
        ),
        Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final fullWidth = constraints.maxWidth.isFinite
                  ? constraints.maxWidth
                  : 320.0;
              final printButton = PrimaryButton(
                label: 'Print DMC',
                onPressed: _isProcessingPdf
                    ? () {}
                    : () => _generateSingleDmc(
                        exam: exam,
                        marks: marks,
                        result: result,
                        download: false,
                      ),
                icon: Icons.print,
                isLoading: _isProcessingPdf,
                width: isMobile ? fullWidth : null,
              );
              final saveButton = SizedBox(
                width: isMobile ? fullWidth : null,
                child: OutlinedButton.icon(
                  onPressed: _isProcessingPdf
                      ? null
                      : () => _generateSingleDmc(
                          exam: exam,
                          marks: marks,
                          result: result,
                          download: true,
                        ),
                  icon: const Icon(Icons.download),
                  label: const Text('Save PDF'),
                ),
              );

              if (isMobile) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    printButton,
                    const SizedBox(height: AppSpacing.md),
                    saveButton,
                  ],
                );
              }

              return Wrap(
                spacing: AppSpacing.md,
                runSpacing: AppSpacing.md,
                alignment: WrapAlignment.center,
                children: [printButton, saveButton],
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildA4DmcPreview({
    required double width,
    required double height,
    required ExamModel exam,
    required List<MarksModel> marks,
    required List subjects,
    required ResultModel? result,
    required SchoolSettingsProvider settings,
  }) {
    return Container(
      width: width,
      height: height,
      margin: const EdgeInsets.symmetric(vertical: 20),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.grey.shade300),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: CustomPaint(
        painter: CertificateBorderPainter(),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 30),
          child: Column(
            children: [
              _buildDmcHeader(
                exam.examName,
                settings.schoolName,
                settings.schoolLogoBytes,
              ),
              const SizedBox(height: 30),
              _buildStudentInfo(result),
              const SizedBox(height: 30),
              _buildMarksGrid(marks, subjects, result),
              const Spacer(),
              _buildDmcFooter(result, settings.academicSession),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDmcHeader(
    String examName,
    String schoolName,
    Uint8List? logoBytes,
  ) {
    return Column(
      children: [
        if (logoBytes != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Image.memory(logoBytes, height: 80),
          ),
        SizedBox(
          height: 100,
          width: double.infinity,
          child: CustomPaint(
            painter: ArchedTextPainter(
              text: schoolName.toUpperCase(),
              radius: 400,
              textStyle: const TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.w900,
                color: Color(0xFF1E293B),
                letterSpacing: 8,
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          examName,
          style: TextStyle(
            fontSize: 24,
            fontStyle: FontStyle.italic,
            fontWeight: FontWeight.w500,
            color: Colors.black.withValues(alpha: 0.8),
          ),
        ),
        const SizedBox(height: 5),
        Container(height: 2, width: 200, color: Colors.indigo.shade900),
      ],
    );
  }

  Widget _buildStudentInfo(ResultModel? result) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                children: [
                  _buildInfoItem(
                    'Name:',
                    '${_selectedStudent?.firstName} ${_selectedStudent?.lastName ?? ""}',
                    underline: true,
                  ),
                  const SizedBox(height: 15),
                  _buildInfoItem(
                    'Roll no:',
                    _selectedStudent?.rollNo ?? '-',
                    underline: true,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 40),
            Expanded(
              child: Column(
                children: [
                  _buildInfoItem(
                    'Father name:',
                    _selectedStudent?.fatherName ?? '-',
                    underline: true,
                  ),
                  const SizedBox(height: 15),
                  _buildInfoItem(
                    'Class:',
                    Provider.of<StudentProvider>(
                      context,
                      listen: false,
                    ).classLabel(_selectedStudent!),
                    underline: true,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 40),
            Expanded(
              child: Column(
                children: [
                  _buildInfoItem(
                    'Percentage:',
                    result?.percentage.toStringAsFixed(0) ?? '0',
                    underline: true,
                  ),
                  const SizedBox(height: 15),
                  _buildInfoItem(
                    'Position:',
                    result?.rank?.toString() ?? '-',
                    underline: true,
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildInfoItem(String label, String value, {bool underline = false}) {
    return Row(
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
        ),
        const SizedBox(width: 4),
        Expanded(
          child: Container(
            decoration: underline
                ? const BoxDecoration(
                    border: Border(
                      bottom: BorderSide(color: Colors.black87, width: 0.5),
                    ),
                  )
                : null,
            child: Row(
              children: [
                const Text(' ', style: TextStyle(fontSize: 14)),
                Expanded(
                  child: Text(
                    value,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMarksGrid(
    List<MarksModel> marks,
    List subjects,
    ResultModel? result,
  ) {
    return Table(
      columnWidths: const {
        0: FixedColumnWidth(80),
        1: FlexColumnWidth(4),
        2: FlexColumnWidth(2),
        3: FlexColumnWidth(2),
      },
      border: TableBorder.all(color: Colors.grey.shade300, width: 0.5),
      children: [
        TableRow(
          decoration: BoxDecoration(
            color: Colors.indigo.withValues(alpha: 0.05),
          ),
          children: [
            _buildCell('S.NO', isHeader: true),
            _buildCell('SUBJECTS', isHeader: true, align: TextAlign.left),
            _buildCell('TOTAL MARKS', isHeader: true),
            _buildCell('OBTAINED MARKS', isHeader: true),
          ],
        ),
        ...List.generate(marks.length, (index) {
          final m = marks[index];
          final subject = subjects
              .where((s) => s.id == m.subjectId)
              .firstOrNull;
          return TableRow(
            children: [
              _buildCell('${index + 1}'),
              _buildCell(
                subject?.subjectName.toUpperCase() ?? 'UNKNOWN',
                align: TextAlign.left,
              ),
              _buildCell(m.totalMarks.toStringAsFixed(0)),
              _buildCell(m.obtainedMarks.toStringAsFixed(0)),
            ],
          );
        }),
        TableRow(
          decoration: BoxDecoration(
            color: Colors.indigo.withValues(alpha: 0.05),
          ),
          children: [
            const SizedBox.shrink(),
            _buildCell('TOTAL', isHeader: true, align: TextAlign.center),
            _buildCell(
              result?.totalMarks.toStringAsFixed(0) ?? '0',
              isHeader: true,
            ),
            _buildCell(
              result?.totalObtained.toStringAsFixed(0) ?? '0',
              isHeader: true,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildCell(
    String text, {
    bool isHeader = false,
    TextAlign align = TextAlign.center,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
      child: Text(
        text,
        textAlign: align,
        style: TextStyle(
          fontSize: 13,
          fontWeight: isHeader ? FontWeight.bold : FontWeight.w500,
          color: const Color(0xFF334155),
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _buildDmcFooter(ResultModel? result, String session) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildFooterInfo('Grade:', result?.grade ?? '-'),
            const SizedBox(width: 40),
            _buildFooterInfo('Session:', session),
            const SizedBox(width: 40),
            _buildFooterInfo('Result Status:', result?.resultStatus ?? 'N/A'),
          ],
        ),
        const SizedBox(height: 30),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              children: [
                Container(width: 150, height: 1, color: Colors.black),
                const Text(
                  'Class Teacher Signature',
                  style: TextStyle(fontSize: 12, fontStyle: FontStyle.italic),
                ),
              ],
            ),
            Column(
              children: [
                Container(width: 150, height: 1, color: Colors.black),
                const Text(
                  'Controller of Examination',
                  style: TextStyle(fontSize: 12, fontStyle: FontStyle.italic),
                ),
              ],
            ),
            Column(
              children: [
                Container(width: 150, height: 1, color: Colors.black),
                const Text(
                  'Principal Signature',
                  style: TextStyle(fontSize: 12, fontStyle: FontStyle.italic),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 10),
      ],
    );
  }

  Widget _buildFooterInfo(String label, String value) {
    return Row(
      children: [
        Text('$label ', style: const TextStyle(fontSize: 13)),
        Text(
          value,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}

class CertificateBorderPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final dotPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.8)
      ..strokeWidth = 2
      ..style = PaintingStyle.fill;

    const double spacing = 18.0;
    const double dotRadius = 1.8;

    // Outer dots frame
    for (double x = 10; x <= size.width - 10; x += spacing) {
      canvas.drawCircle(Offset(x, 10), dotRadius, dotPaint);
      canvas.drawCircle(Offset(x, size.height - 10), dotRadius, dotPaint);
    }
    for (double y = 10; y <= size.height - 10; y += spacing) {
      canvas.drawCircle(Offset(10, y), dotRadius, dotPaint);
      canvas.drawCircle(Offset(size.width - 10, y), dotRadius, dotPaint);
    }

    // Inner thin border
    final linePaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.5;

    canvas.drawRect(
      Rect.fromLTWH(25, 25, size.width - 50, size.height - 50),
      linePaint,
    );

    // Centered extra dots at top and bottom
    for (
      double x = size.width / 2 - 100;
      x <= size.width / 2 + 100;
      x += spacing
    ) {
      canvas.drawCircle(Offset(x, 35), dotRadius * 0.8, dotPaint);
      canvas.drawCircle(Offset(x, size.height - 35), dotRadius * 0.8, dotPaint);
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}

class ArchedTextPainter extends CustomPainter {
  final String text;
  final double radius;
  final TextStyle textStyle;

  ArchedTextPainter({
    required this.text,
    this.radius = 400,
    this.textStyle = const TextStyle(
      color: Colors.black,
      fontSize: 24,
      fontWeight: FontWeight.bold,
    ),
  });

  @override
  void paint(Canvas canvas, Size size) {
    canvas.translate(size.width / 2, radius + 20);

    // Calculate arc length to fit text
    const double totalAngle = 1.0; // radians (~57 degrees)
    double startAngle = -3.14159 / 2 - totalAngle / 2;
    double stepAngle = totalAngle / (text.length - 1);

    for (int i = 0; i < text.length; i++) {
      double angle = startAngle + (i * stepAngle);
      double x = radius * math.cos(angle);
      double y = radius * math.sin(angle);

      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(angle + 3.14159 / 2);

      final textPainter = TextPainter(
        text: TextSpan(text: text[i], style: textStyle),
        textDirection: TextDirection.ltr,
      )..layout();

      textPainter.paint(
        canvas,
        Offset(-textPainter.width / 2, -textPainter.height / 2),
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
