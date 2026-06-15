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
      _errorMessage = 'Failed to fetch date sheets: $e';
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
      _errorMessage = 'Failed to add date sheet: $e';
      return false;
    }
  }

  Future<bool> updateDateSheet(DateSheetModel dateSheet) async {
    try {
      await _dateSheetRepository.updateDateSheet(dateSheet);
      await fetchDateSheets(dateSheet.examId);
      return true;
    } catch (e) {
      _errorMessage = 'Failed to update date sheet: $e';
      return false;
    }
  }

  Future<bool> deleteDateSheet(int id, int examId) async {
    try {
      await _dateSheetRepository.deleteDateSheet(id);
      await fetchDateSheets(examId);
      return true;
    } catch (e) {
      _errorMessage = 'Failed to delete date sheet: $e';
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
      _errorMessage = 'Failed to fetch grades: $e';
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
      _errorMessage = 'Failed to add grade: $e';
      return false;
    }
  }

  Future<bool> deleteGrade(int id) async {
    try {
      await _gradeRepository.deleteGrade(id);
      await fetchGrades();
      return true;
    } catch (e) {
      _errorMessage = 'Failed to delete grade: $e';
      return false;
    }
  }

  Future<void> fetchSummary() async {
    try {
      _pagination.setTotal(await _examRepository.getExamCount());
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Failed to load exam summary: $e';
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
      _errorMessage = 'Failed to fetch exams: $e';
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
      _errorMessage = 'Failed to load more exams: $e';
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
      _errorMessage = 'Failed to fetch marks: $e';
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
      _errorMessage = 'Failed to fetch marks: $e';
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
      _errorMessage = 'Failed to fetch results: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> calculateResults(int examId, int classId) async {
    _isLoading = true;
    notifyListeners();
    try {
      // 1. Get all students of the class
      final students = await StudentRepository().getStudentsByClass(classId, limit: 1000);
      // 2. Get all subjects of the class
      final subjects = await SubjectRepository().getSubjectsByClass(classId);
      // 3. Get all marks for this exam and class
      final allMarks = await _marksRepository.getMarksByExamAndClass(examId, classId);
      // 4. Get active grading scheme
      final grades = await _gradeRepository.getAllGrades();

      List<ResultModel> calculatedResults = [];

      for (var student in students) {
        if (student.id == null) continue;
        final studentMarks = allMarks.where((m) => m.studentId == student.id).toList();
        
        double totalObtained = 0;
        double totalMax = 0;
        
        for (var subject in subjects) {
          final mark = studentMarks.where((m) => m.subjectId == subject.id).firstOrNull;
          totalObtained += mark?.obtainedMarks ?? 0;
          totalMax += subject.totalMarks?.toDouble() ?? 100.0;
        }

        double percentage = totalMax > 0 ? (totalObtained / totalMax) * 100 : 0;
        
        // Use dynamic grading if available
        String grade = 'F';
        double gpa = 0.0;
        
        if (grades.isNotEmpty) {
          final matchedGrade = grades.firstWhere(
            (g) => percentage >= g.minPercentage && percentage <= g.maxPercentage,
            orElse: () => grades.last, // Fallback to last if not matched
          );
          grade = matchedGrade.gradeName;
          gpa = matchedGrade.gradePoint;
        } else {
          grade = _calculateGrade(percentage);
          gpa = _calculateGPA(percentage);
        }

        String status = percentage >= 40 ? 'Pass' : 'Fail'; 

        calculatedResults.add(ResultModel(
          studentId: student.id!,
          examId: examId,
          totalObtained: totalObtained,
          totalMarks: totalMax,
          percentage: percentage,
          grade: grade,
          resultStatus: status,
          gpa: gpa,
        ));
      }

      // Sort by percentage to assign ranks
      calculatedResults.sort((a, b) => b.percentage.compareTo(a.percentage));
      for (int i = 0; i < calculatedResults.length; i++) {
        calculatedResults[i] = calculatedResults[i].copyWith(rank: i + 1);
      }

      // Save to database
      for (var result in calculatedResults) {
        final existing = await _resultRepository.getResultByStudentAndExam(result.studentId, examId);
        if (existing != null) {
          await _resultRepository.updateResult(result.copyWith(id: existing.id));
        } else {
          await _resultRepository.insertResult(result);
        }
      }
      
      await fetchResultsByExam(examId);
    } catch (e) {
      _errorMessage = 'Failed to calculate results: $e';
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
      _errorMessage = 'Failed to add exam: $e';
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
      _errorMessage = 'Failed to delete exam: $e';
      return false;
    }
  }

  Future<bool> saveMarks(List<MarksModel> marksList) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _marksRepository.bulkInsertMarks(marksList);
      return true;
    } catch (e) {
      _errorMessage = 'Failed to save marks: $e';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchEligibility(int examId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _eligibilities = await _eligibilityRepository.getEligibilityByExam(examId);
    } catch (e) {
      _errorMessage = 'Failed to fetch eligibility: $e';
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
      _errorMessage = 'Failed to update eligibility: $e';
      return false;
    }
  }
}
