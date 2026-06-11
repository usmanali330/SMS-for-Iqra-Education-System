import 'package:flutter/material.dart';
import '../models/exam_model.dart';
import '../models/marks_model.dart';
import '../models/result_model.dart';
import '../repositories/exam_repository.dart';
import '../repositories/marks_repository.dart';
import '../repositories/result_repository.dart';

class ExamProvider with ChangeNotifier {
  final ExamRepository _examRepository = ExamRepository();
  final MarksRepository _marksRepository = MarksRepository();
  final ResultRepository _resultRepository = ResultRepository();
  
  List<ExamModel> _exams = [];
  List<MarksModel> _marks = [];
  List<ResultModel> _results = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<ExamModel> get exams => _exams;
  List<MarksModel> get marks => _marks;
  List<ResultModel> get results => _results;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> fetchExams() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _exams = await _examRepository.getAllExams();
    } catch (e) {
      _errorMessage = 'Failed to fetch exams: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchMarks(int examId, int studentId) async {
    _isLoading = true;
    notifyListeners();
    try {
      _marks = await _marksRepository.getMarksByExamAndStudent(examId, studentId);
    } catch (e) {
      _errorMessage = "Failed to fetch marks: \$e";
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
      _errorMessage = "Failed to fetch results: \$e";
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
      await fetchExams();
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
      await fetchExams();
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
      _errorMessage = "Failed to save marks: \$e";
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
