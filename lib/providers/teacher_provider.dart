import 'package:flutter/material.dart';
import '../models/teacher_model.dart';
import '../repositories/teacher_repository.dart';
import '../utils/pagination.dart';

class TeacherProvider with ChangeNotifier {
  final TeacherRepository _repository = TeacherRepository();
  final PaginationState _pagination = PaginationState();

  List<TeacherModel> _teachers = [];
  bool _isLoading = false;
  String? _errorMessage;
  bool _lastDeleteArchived = false;
  int _activeCount = 0;

  String _query = '';
  int? _statusFilter;

  List<TeacherModel> get teachers => _teachers;
  bool get isLoading => _isLoading;
  bool get isLoadingMore => _pagination.isLoadingMore;
  bool get hasMore => _pagination.hasMore;
  String? get errorMessage => _errorMessage;
  bool get lastDeleteArchived => _lastDeleteArchived;
  int get totalTeachers => _pagination.totalCount;
  int get loadedTeachers => _pagination.loadedCount;
  int get activeTeachers => _activeCount;

  String statusLabel(TeacherModel teacher) =>
      teacher.status == 1 ? 'Active' : 'Inactive';

  Future<void> fetchSummary() async {
    try {
      _pagination.setTotal(await _repository.getTeacherCount());
      _activeCount = await _repository.getActiveTeacherCount();
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Could not complete the request. Please try again.';
      notifyListeners();
    }
  }

  Future<void> fetchTeachers({
    bool refresh = true,
    String? query,
    int? statusFilter,
    bool applyFilters = false,
  }) async {
    if (applyFilters || refresh) {
      if (query != null) _query = query;
      _statusFilter = statusFilter;
    }

    if (refresh) {
      _isLoading = true;
      _pagination.reset();
      _teachers = [];
    }
    _errorMessage = null;
    notifyListeners();

    try {
      final page = await _repository.getTeachersPage(
        limit: kPageSize,
        offset: _pagination.loadedCount,
        status: _statusFilter,
        query: _query.isEmpty ? null : _query,
      );
      _teachers = refresh ? page : [..._teachers, ...page];
      _pagination.appendPage(page.length);
      _pagination.setTotal(
        await _repository.getTeacherCount(
          status: _statusFilter,
          query: _query.isEmpty ? null : _query,
        ),
      );
      _activeCount = await _repository.getActiveTeacherCount();
    } catch (e) {
      _errorMessage = 'Could not complete the request. Please try again.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadMoreTeachers() async {
    if (_isLoading || _pagination.isLoadingMore || !_pagination.hasMore) return;
    _pagination.isLoadingMore = true;
    notifyListeners();
    try {
      final page = await _repository.getTeachersPage(
        limit: kPageSize,
        offset: _pagination.loadedCount,
        status: _statusFilter,
        query: _query.isEmpty ? null : _query,
      );
      _teachers = [..._teachers, ...page];
      _pagination.appendPage(page.length);
    } catch (e) {
      _errorMessage = 'Could not complete the request. Please try again.';
    } finally {
      _pagination.isLoadingMore = false;
      notifyListeners();
    }
  }

  Future<TeacherModel?> getTeacherById(int id) async {
    try {
      return await _repository.getTeacherById(id);
    } catch (e) {
      _errorMessage = 'Could not complete the request. Please try again.';
      notifyListeners();
      return null;
    }
  }

  Future<bool> saveTeacher(TeacherModel teacher, {bool isEdit = false}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      if (isEdit) {
        await _repository.updateTeacher(teacher);
      } else {
        await _repository.insertTeacher(teacher);
      }
      await fetchTeachers(refresh: true, query: _query, statusFilter: _statusFilter);
      return true;
    } catch (e) {
      _errorMessage = 'Could not complete the request. Please try again.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> deleteTeacher(int id) async {
    _isLoading = true;
    _errorMessage = null;
    _lastDeleteArchived = false;
    notifyListeners();
    try {
      final result = await _repository.deleteTeacher(id);
      _lastDeleteArchived = result < 0;
      await fetchTeachers(refresh: true, query: _query, statusFilter: _statusFilter);
      return true;
    } catch (e) {
      _errorMessage = 'Could not complete the request. Please try again.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchAllTeachers() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _teachers = await _repository.getAllTeachers(limit: 1000);
    } catch (e) {
      _errorMessage = 'Could not complete the request. Please try again.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  List<TeacherModel> filterTeachers(String query, {int? statusFilter}) => _teachers;
}
