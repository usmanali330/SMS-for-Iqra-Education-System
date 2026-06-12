import 'package:flutter/material.dart';
import '../models/exam_model.dart';
import '../models/marks_model.dart';
import '../models/result_model.dart';
import '../repositories/exam_repository.dart';
import '../repositories/marks_repository.dart';
import '../repositories/result_repository.dart';
import '../utils/pagination.dart';

class ExamProvider with ChangeNotifier {
  final ExamRepository _examRepository = ExamRepository();
  final MarksRepository _marksRepository = MarksRepository();
  final ResultRepository _resultRepository = ResultRepository();
  final PaginationState _pagination = PaginationState();

  List<ExamModel> _exams = [];
  List<MarksModel> _marks = [];
  List<ResultModel> _results = [];
  bool _isLoading = false;
  String? _errorMessage;
  String _query = '';

  List<ExamModel> get exams => _exams;
  List<MarksModel> get marks => _marks;
  List<ResultModel> get results => _results;
  bool get isLoading => _isLoading;
  bool get isLoadingMore => _pagination.isLoadingMore;
  bool get hasMore => _pagination.hasMore;
  String? get errorMessage => _errorMessage;
  int get totalExams => _pagination.totalCount;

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

  Future<void> fetchResultsByExam(int examId) async {
    _isLoading = true;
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
}
