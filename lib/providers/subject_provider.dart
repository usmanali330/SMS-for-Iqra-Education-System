import 'package:flutter/material.dart';
import '../models/subject_model.dart';
import '../repositories/subject_repository.dart';
import '../utils/pagination.dart';

class SubjectProvider with ChangeNotifier {
  final SubjectRepository _repository = SubjectRepository();
  final PaginationState _pagination = PaginationState();

  List<SubjectModel> _subjects = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<SubjectModel> get subjects => _subjects;
  bool get isLoading => _isLoading;
  bool get isLoadingMore => _pagination.isLoadingMore;
  bool get hasMore => _pagination.hasMore;
  String? get errorMessage => _errorMessage;
  int get totalSubjects => _pagination.totalCount;

  Future<void> fetchSummary() async {
    try {
      _pagination.setTotal(await _repository.getSubjectCount());
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Could not complete the request. Please try again.';
      notifyListeners();
    }
  }

  Future<void> fetchAllSubjects({bool refresh = true}) async {
    if (refresh) {
      _isLoading = true;
      _pagination.reset();
      _subjects = [];
    }
    _errorMessage = null;
    notifyListeners();
    try {
      final page = await _repository.getSubjectsPage(
        limit: kPageSize,
        offset: _pagination.loadedCount,
      );
      _subjects = refresh ? page : [..._subjects, ...page];
      _pagination.appendPage(page.length);
      _pagination.setTotal(await _repository.getSubjectCount());
    } catch (e) {
      _errorMessage = 'Could not complete the request. Please try again.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadMoreSubjects() async {
    if (_isLoading || _pagination.isLoadingMore || !_pagination.hasMore) return;
    _pagination.isLoadingMore = true;
    notifyListeners();
    try {
      final page = await _repository.getSubjectsPage(
        limit: kPageSize,
        offset: _pagination.loadedCount,
      );
      _subjects = [..._subjects, ...page];
      _pagination.appendPage(page.length);
    } catch (e) {
      _errorMessage = 'Could not complete the request. Please try again.';
    } finally {
      _pagination.isLoadingMore = false;
      notifyListeners();
    }
  }

  Future<void> fetchSubjectsByClass(int classId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _subjects = await _repository.getSubjectsByClass(classId);
      _pagination.reset();
      _pagination.appendPage(_subjects.length);
      _pagination.setTotal(_subjects.length);
    } catch (e) {
      _errorMessage = 'Could not complete the request. Please try again.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addSubject(SubjectModel subject) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _repository.insertSubject(subject);
      await fetchAllSubjects(refresh: true);
      return true;
    } catch (e) {
      _errorMessage = 'Could not complete the request. Please try again.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> updateSubject(SubjectModel subject) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _repository.updateSubject(subject);
      await fetchAllSubjects(refresh: true);
      return true;
    } catch (e) {
      _errorMessage = 'Could not complete the request. Please try again.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> deleteSubject(int id) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _repository.deleteSubject(id);
      await fetchAllSubjects(refresh: true);
      return true;
    } catch (e) {
      _errorMessage = e is StateError
          ? e.message.toString()
          : 'Could not delete subject. Please try again.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
