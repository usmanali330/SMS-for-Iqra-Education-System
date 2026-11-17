import 'package:flutter/material.dart';
import '../models/exam_model.dart';
import '../models/marks_model.dart';
import '../models/result_model.dart';
import '../models/date_sheet_model.dart';
import '../models/grade_model.dart';
import '../models/exam_eligibility_model.dart';
import '../repositories/date_sheet_repository.dart';
import '../repositories/grade_repository.dart';
import '../repositories/exam_repository.dart';
import '../repositories/marks_repository.dart';
import '../repositories/result_repository.dart';
import '../repositories/student_repository.dart';
import '../repositories/subject_repository.dart';
import '../repositories/exam_eligibility_repository.dart';
import '../utils/pagination.dart';

class ExamProvider with ChangeNotifier {
  final ExamRepository _examRepository = ExamRepository();
  final MarksRepository _marksRepository = MarksRepository();
  final ResultRepository _resultRepository = ResultRepository();
  final DateSheetRepository _dateSheetRepository = DateSheetRepository();
  final GradeRepository _gradeRepository = GradeRepository();
  final ExamEligibilityRepository _eligibilityRepository = ExamEligibilityRepository();
  final PaginationState _pagination = PaginationState();

  List<ExamModel> _exams = [];
  List<MarksModel> _marks = [];
  List<ResultModel> _results = [];
  List<DateSheetModel> _dateSheets = [];
  List<GradeModel> _grades = [];
  List<ExamEligibilityModel> _eligibilities = [];
  bool _isLoading = false;
  String? _errorMessage;
  String _query = '';

  List<ExamModel> get exams => _exams;
  List<MarksModel> get marks => _marks;
  List<ResultModel> get results => _results;
  List<DateSheetModel> get dateSheets => _dateSheets;
  List<GradeModel> get grades => _grades;
  List<ExamEligibilityModel> get eligibilities => _eligibilities;
  bool get isLoading => _isLoading;
  bool get isLoadingMore => _pagination.isLoadingMore;
  bool get hasMore => _pagination.hasMore;
  String? get errorMessage => _errorMessage;
  int get totalExams => _pagination.totalCount;

  // ... (existing fetchSummary, fetchExams, loadMoreExams methods)
  
  Future<void> fetchDateSheets(int examId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _dateSheets = await _dateSheetRepository.getDateSheetByExam(examId);
    } catch (e) {
      _errorMessage = 'Could not complete the request. Please try again.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addDateSheet(DateSheetModel dateSheet) async {
    try {
      await _dateSheetRepository.insertDateSheet(dateSheet);
      await fetchDateSheets(dateSheet.examId);
      return true;
    } catch (e) {
      _errorMessage = 'Could not complete the request. Please try again.';
      return false;
    }
  }

  Future<bool> updateDateSheet(DateSheetModel dateSheet) async {
    try {
      await _dateSheetRepository.updateDateSheet(dateSheet);
      await fetchDateSheets(dateSheet.examId);
      return true;
    } catch (e) {
      _errorMessage = 'Could not complete the request. Please try again.';
      return false;
    }
  }

  Future<bool> deleteDateSheet(int id, int examId) async {
    try {
      await _dateSheetRepository.deleteDateSheet(id);
      await fetchDateSheets(examId);
      return true;
    } catch (e) {
      _errorMessage = 'Could not complete the request. Please try again.';
      return false;
    }
  }

  Future<void> fetchGrades() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _grades = await _gradeRepository.getAllGrades();
    } catch (e) {
      _errorMessage = 'Could not complete the request. Please try again.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addGrade(GradeModel grade) async {
    try {
      await _gradeRepository.insertGrade(grade);
      await fetchGrades();
      return true;
    } catch (e) {
      _errorMessage = 'Could not complete the request. Please try again.';
      return false;
    }
  }

  Future<bool> deleteGrade(int id) async {
    try {
      await _gradeRepository.deleteGrade(id);
      await fetchGrades();
      return true;
    } catch (e) {
      _errorMessage = 'Could not complete the request. Please try again.';
      return false;
    }
  }

  Future<void> fetchSummary() async {
    try {
      _pagination.setTotal(await _examRepository.getExamCount());
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Could not complete the request. Please try again.';
      notifyListeners();
    }
  }

  Future<void> fetchExams({bool refresh = true, String? query}) async {
    if (query != null) _query = query;
    if (refresh) {
      _isLoading = true;
      _pagination.reset();
      _exams = [];
    }
    _errorMessage = null;
    notifyListeners();
    try {
      final page = await _examRepository.getExamsPage(
        limit: kPageSize,
        offset: _pagination.loadedCount,
        query: _query.isEmpty ? null : _query,
      );
      _exams = refresh ? page : [..._exams, ...page];
      _pagination.appendPage(page.length);
      _pagination.setTotal(
        await _examRepository.getExamCount(query: _query.isEmpty ? null : _query),
      );
    } catch (e) {
      _errorMessage = 'Could not complete the request. Please try again.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadMoreExams() async {
    if (_isLoading || _pagination.isLoadingMore || !_pagination.hasMore) return;
    _pagination.isLoadingMore = true;
    notifyListeners();
    try {
      final page = await _examRepository.getExamsPage(
        limit: kPageSize,
        offset: _pagination.loadedCount,
        query: _query.isEmpty ? null : _query,
      );
      _exams = [..._exams, ...page];
      _pagination.appendPage(page.length);
    } catch (e) {
      _errorMessage = 'Could not complete the request. Please try again.';
    } finally {
      _pagination.isLoadingMore = false;
      notifyListeners();
    }
  }

  Future<void> fetchMarks(int examId, int studentId) async {
    _isLoading = true;
    notifyListeners();
    try {
      _marks = await _marksRepository.getMarksByExamAndStudent(examId, studentId);
    } catch (e) {
      _errorMessage = 'Could not complete the request. Please try again.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchMarksByExamAndSubject(int examId, int subjectId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _marks = await _marksRepository.getMarksByExamAndSubject(examId, subjectId);
    } catch (e) {
      _errorMessage = 'Could not complete the request. Please try again.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchResultsByExam(int examId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _results = await _resultRepository.getResultsByExam(examId);
    } catch (e) {
      _errorMessage = 'Could not complete the request. Please try again.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> calculateResults(int examId, int classId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final calculatedResults = await _buildResultModels(examId, classId);
      await _resultRepository.upsertResults(calculatedResults);
      await fetchResultsByExam(examId);
    } catch (e) {
      _errorMessage = 'Could not complete the request. Please try again.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  String _calculateGrade(double pct) {
    if (pct >= 90) return 'A+';
    if (pct >= 80) return 'A';
    if (pct >= 70) return 'B';
    if (pct >= 60) return 'C';
    if (pct >= 50) return 'D';
    if (pct >= 40) return 'E';
    return 'F';
  }

  double _calculateGPA(double pct) {
    if (pct >= 90) return 4.0;
    if (pct >= 80) return 3.7;
    if (pct >= 70) return 3.3;
    if (pct >= 60) return 3.0;
    if (pct >= 50) return 2.5;
    if (pct >= 40) return 2.0;
    return 0.0;
  }

  Future<bool> addExam(ExamModel exam) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _examRepository.insertExam(exam);
      await fetchExams(refresh: true, query: _query);
      return true;
    } catch (e) {
      _errorMessage = 'Could not complete the request. Please try again.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> deleteExam(int id) async {
    try {
      await _examRepository.deleteExam(id);
      await fetchExams(refresh: true, query: _query);
      return true;
    } catch (e) {
      _errorMessage = 'Could not delete exam. Please try again.';
      return false;
    }
  }

  Future<bool> updateExam(ExamModel exam) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      if (exam.id == null) return false;
      await _examRepository.updateExam(exam);
      await fetchExams(refresh: true, query: _query);
      return true;
    } catch (_) {
      _errorMessage = 'Could not update exam. Please try again.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> saveMarks(List<MarksModel> marksList) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final enrichedMarks = await _enrichMarksForSave(marksList);
      final affectedResults = await _buildAffectedResultModels(enrichedMarks);
      await _marksRepository.saveMarksAndResults(
        marks: enrichedMarks,
        results: affectedResults,
      );
      await _refreshAffectedResultSummaries(enrichedMarks);
      return true;
    } catch (e) {
      _errorMessage = 'Could not complete the request. Please try again.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<List<ResultModel>> _buildResultModels(
    int examId,
    int classId, {
    List<MarksModel> pendingMarks = const [],
  }) async {
    final exam = await _examRepository.getExamById(examId);
    final students = await StudentRepository().getStudentsByClass(classId, limit: 1000);
    final subjects = await SubjectRepository().getSubjectsByClass(classId);
    final persistedMarks = await _marksRepository.getMarksByExamAndClass(examId, classId);
    final grades = await _gradeRepository.getAllGrades();
    final passingPercentage = _passingPercentage(exam);
    final updatedDate = DateTime.now().toIso8601String();
    final allMarks = _mergePendingMarks(persistedMarks, pendingMarks, examId);
    final calculatedResults = <ResultModel>[];

    for (var student in students) {
      if (student.id == null) continue;
      final studentMarks = allMarks.where((m) => m.studentId == student.id).toList();
      double totalObtained = 0;
      double totalMax = 0;
      bool hasMissingRequiredMark = false;
      bool hasFailedSubject = false;

      for (var subject in subjects) {
        final subjectId = subject.id;
        if (subjectId == null) continue;

        final mark = studentMarks.where((m) => m.subjectId == subjectId).firstOrNull;
        final subjectTotal = _safeTotalMarks(
          markTotal: mark?.totalMarks,
          subjectTotal: subject.totalMarks?.toDouble(),
          examTotal: exam?.totalMarks?.toDouble(),
        );
        totalMax += subjectTotal;

        if (mark == null) {
          hasMissingRequiredMark = true;
          continue;
        }

        final isAbsent = _isAbsentMark(mark);
        final obtained = isAbsent ? 0.0 : mark.obtainedMarks;
        final subjectPercentage = subjectTotal > 0
            ? _round2((obtained / subjectTotal) * 100)
            : 0.0;
        totalObtained += obtained;
        if (isAbsent || subjectPercentage < passingPercentage) {
          hasFailedSubject = true;
        }
      }

      final isComplete = subjects.isNotEmpty &&
          !hasMissingRequiredMark &&
          totalMax > 0;
      final percentage = totalMax > 0
          ? _round2((totalObtained / totalMax) * 100)
          : 0.0;
      final matchedGrade = _matchGrade(percentage, grades);
      final grade = matchedGrade?.gradeName ?? _calculateGrade(percentage);
      final gpa = _round2(matchedGrade?.gradePoint ?? _calculateGPA(percentage));
      final status = !isComplete
          ? 'Incomplete'
          : hasFailedSubject || percentage < passingPercentage
              ? 'Fail'
              : 'Pass';
      final remarks = !isComplete
          ? 'Required subject marks are incomplete'
          : status == 'Pass'
              ? 'Pass'
              : 'Fail';

      calculatedResults.add(ResultModel(
        studentId: student.id!,
        examId: examId,
        classId: student.classId ?? classId,
        sectionId: student.sectionId,
        totalObtained: _round2(totalObtained),
        totalMarks: _round2(totalMax),
        percentage: percentage,
        grade: grade,
        resultStatus: status,
        gpa: gpa,
        remarks: remarks,
        updatedDate: updatedDate,
      ));
    }

    calculatedResults.sort(_compareResultsForRanking);

    int currentRank = 0;
    for (int i = 0; i < calculatedResults.length; i++) {
      final previous = i > 0 ? calculatedResults[i - 1] : null;
      final tiedWithPrevious = previous != null &&
          previous.percentage == calculatedResults[i].percentage &&
          previous.totalObtained == calculatedResults[i].totalObtained;
      currentRank = tiedWithPrevious ? currentRank : i + 1;
      calculatedResults[i] = calculatedResults[i].copyWith(
        rank: currentRank,
        position: currentRank,
      );
    }

    return calculatedResults;
  }

  List<MarksModel> _mergePendingMarks(
    List<MarksModel> persistedMarks,
    List<MarksModel> pendingMarks,
    int examId,
  ) {
    final merged = <String, MarksModel>{};
    for (final mark in persistedMarks) {
      merged['${mark.studentId}_${mark.examId}_${mark.subjectId}'] = mark;
    }
    for (final mark in pendingMarks.where((mark) => mark.examId == examId)) {
      merged['${mark.studentId}_${mark.examId}_${mark.subjectId}'] = mark;
    }
    return merged.values.toList();
  }

  int _compareResultsForRanking(ResultModel a, ResultModel b) {
    final aIncomplete = a.resultStatus == 'Incomplete';
    final bIncomplete = b.resultStatus == 'Incomplete';
    if (aIncomplete != bIncomplete) return aIncomplete ? 1 : -1;
    final byPercentage = b.percentage.compareTo(a.percentage);
    if (byPercentage != 0) return byPercentage;
    final byObtained = b.totalObtained.compareTo(a.totalObtained);
    if (byObtained != 0) return byObtained;
    return a.studentId.compareTo(b.studentId);
  }

  Future<List<ResultModel>> _buildAffectedResultModels(
    List<MarksModel> marksList,
  ) async {
    final results = <ResultModel>[];
    final examIds = marksList.map((mark) => mark.examId).toSet();
    final studentRepository = StudentRepository();

    for (final examId in examIds) {
      final exam = await _examRepository.getExamById(examId);
      final classIds = <int>{};

      if (exam?.classId != null) {
        classIds.add(exam!.classId!);
      }

      final affectedStudentIds = marksList
          .where((mark) => mark.examId == examId)
          .map((mark) => mark.studentId)
          .toSet();
      for (final studentId in affectedStudentIds) {
        final student = await studentRepository.getStudentById(studentId);
        final classId = student?.classId;
        if (classId != null) classIds.add(classId);
      }

      for (final classId in classIds) {
        results.addAll(
          await _buildResultModels(
            examId,
            classId,
            pendingMarks: marksList,
          ),
        );
      }
    }

    return results;
  }

  Future<void> _refreshAffectedResultSummaries(List<MarksModel> marksList) async {
    final examIds = marksList.map((mark) => mark.examId).toSet();
    for (final examId in examIds) {
      _results = await _resultRepository.getResultsByExam(examId);
    }
  }

  Future<List<MarksModel>> _enrichMarksForSave(List<MarksModel> marksList) async {
    if (marksList.isEmpty) return marksList;

    final examId = marksList.first.examId;
    final exam = await _examRepository.getExamById(examId);
    final grades = await _gradeRepository.getAllGrades();
    final passingPercentage = _passingPercentage(exam);
    final subjectTotals = <int, double>{};

    if (exam?.classId != null) {
      final subjects = await SubjectRepository().getSubjectsByClass(exam!.classId!);
      for (final subject in subjects) {
        final id = subject.id;
        final total = subject.totalMarks?.toDouble();
        if (id != null && total != null && total > 0) {
          subjectTotals[id] = total;
        }
      }
    }

    return marksList.map((mark) {
      final total = _safeTotalMarks(
        markTotal: mark.totalMarks,
        subjectTotal: subjectTotals[mark.subjectId],
        examTotal: exam?.totalMarks?.toDouble(),
      );
      final isAbsent = _isAbsentMark(mark);
      final obtained = isAbsent ? 0.0 : mark.obtainedMarks;

      if (obtained < 0) {
        throw ArgumentError('Obtained marks cannot be negative.');
      }
      if (total <= 0) {
        throw ArgumentError('Total marks must be greater than zero.');
      }
      if (!isAbsent && obtained > total) {
        throw ArgumentError('Obtained marks cannot be greater than total marks.');
      }

      final percentage = _round2((obtained / total) * 100);
      final matchedGrade = isAbsent ? null : _matchGrade(percentage, grades);
      final grade = isAbsent ? null : matchedGrade?.gradeName ?? _calculateGrade(percentage);
      final passed = !isAbsent && percentage >= passingPercentage;
      final gradeRemarks = matchedGrade?.remarks?.trim();
      final remarks = isAbsent
          ? 'Absent'
          : (gradeRemarks != null && gradeRemarks.isNotEmpty)
              ? gradeRemarks
              : passed
                  ? 'Pass'
                  : 'Fail';

      return MarksModel(
        id: mark.id,
        studentId: mark.studentId,
        examId: mark.examId,
        subjectId: mark.subjectId,
        obtainedMarks: _round2(obtained),
        totalMarks: _round2(total),
        grade: grade,
        remarks: remarks,
      );
    }).toList();
  }

  GradeModel? _matchGrade(double percentage, List<GradeModel> grades) {
    if (grades.isEmpty) return null;
    final sortedGrades = [...grades]
      ..sort((a, b) => b.minPercentage.compareTo(a.minPercentage));
    for (final grade in sortedGrades) {
      if (percentage >= grade.minPercentage &&
          percentage <= grade.maxPercentage) {
        return grade;
      }
    }
    return sortedGrades.last;
  }

  double _passingPercentage(ExamModel? exam) {
    final total = exam?.totalMarks?.toDouble();
    final passing = exam?.passingMarks?.toDouble();
    if (total != null && total > 0 && passing != null && passing >= 0) {
      return _round2((passing / total) * 100);
    }
    return 40.0;
  }

  double _safeTotalMarks({
    double? markTotal,
    double? subjectTotal,
    double? examTotal,
  }) {
    if (markTotal != null && markTotal > 0) return markTotal;
    if (subjectTotal != null && subjectTotal > 0) return subjectTotal;
    if (examTotal != null && examTotal > 0) return examTotal;
    return 100.0;
  }

  bool _isAbsentMark(MarksModel mark) {
    return (mark.remarks ?? '').trim().toLowerCase() == 'absent';
  }

  double _round2(double value) => double.parse(value.toStringAsFixed(2));

  Future<void> fetchEligibility(int examId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _eligibilities = await _eligibilityRepository.getEligibilityByExam(examId);
    } catch (e) {
      _errorMessage = 'Could not complete the request. Please try again.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> updateStudentEligibility(ExamEligibilityModel eligibility) async {
    try {
      await _eligibilityRepository.saveEligibility(eligibility);
      await fetchEligibility(eligibility.examId);
      return true;
    } catch (e) {
      _errorMessage = 'Could not complete the request. Please try again.';
      return false;
    }
  }
}
