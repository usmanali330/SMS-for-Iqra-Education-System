import 'package:flutter/material.dart';
import '../models/class_model.dart';
import '../repositories/class_repository.dart';
import '../utils/pagination.dart';

class ClassProvider with ChangeNotifier {
  final ClassRepository _repository = ClassRepository();
  final PaginationState _pagination = PaginationState();

  List<ClassModel> _classes = [];
  Map<int, int> _studentCounts = {};
  bool _isLoading = false;
  String? _errorMessage;
  String _query = '';

  List<ClassModel> get classes => _classes;
  bool get isLoading => _isLoading;
  bool get isLoadingMore => _pagination.isLoadingMore;
  bool get hasMore => _pagination.hasMore;
  String? get errorMessage => _errorMessage;
  int get totalClasses => _pagination.totalCount;
  int get loadedClasses => _pagination.loadedCount;

  int studentCountFor(int? classId) =>
      classId == null ? 0 : (_studentCounts[classId] ?? 0);

  String classLabel(ClassModel classModel) {
    final section = classModel.section;
    return section != null && section.isNotEmpty
        ? '${classModel.className} ($section)'
        : classModel.className;
  }

  Future<void> fetchSummary() async {
    try {
      _pagination.setTotal(await _repository.getClassCount());
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Could not complete the request. Please try again.';
      notifyListeners();
    }
  }

  Future<void> fetchClasses({
    bool refresh = true,
    String? query,
    bool applyFilters = false,
  }) async {
    if (applyFilters || refresh) {
      if (query != null) _query = query;
    }
    if (refresh) {
      _isLoading = true;
      _pagination.reset();
      _classes = [];
    }
    _errorMessage = null;
    notifyListeners();
    try {
      final page = await _repository.getClassesPage(
        limit: kPageSize,
        offset: _pagination.loadedCount,
        query: _query.isEmpty ? null : _query,
      );
      _classes = refresh ? page : [..._classes, ...page];
      _pagination.appendPage(page.length);
      _pagination.setTotal(
        await _repository.getClassCount(query: _query.isEmpty ? null : _query),
      );
      _studentCounts = await _repository.getStudentCountsGrouped();
    } catch (e) {
      _errorMessage = 'Could not complete the request. Please try again.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadMoreClasses() async {
    if (_isLoading || _pagination.isLoadingMore || !_pagination.hasMore) return;
    _pagination.isLoadingMore = true;
    notifyListeners();
    try {
      final page = await _repository.getClassesPage(
        limit: kPageSize,
        offset: _pagination.loadedCount,
        query: _query.isEmpty ? null : _query,
      );
      _classes = [..._classes, ...page];
      _pagination.appendPage(page.length);
    } catch (e) {
      _errorMessage = 'Could not complete the request. Please try again.';
    } finally {
      _pagination.isLoadingMore = false;
      notifyListeners();
    }
  }

  Future<ClassModel?> getClassById(int id) async {
    try {
      return await _repository.getClassById(id);
    } catch (e) {
      _errorMessage = 'Could not complete the request. Please try again.';
      notifyListeners();
      return null;
    }
  }

  Future<bool> saveClass(ClassModel classModel, {bool isEdit = false}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      if (isEdit) {
        await _repository.updateClass(classModel);
      } else {
        await _repository.insertClass(classModel);
      }
      await fetchClasses(refresh: true, query: _query);
      return true;
    } catch (e) {
      _errorMessage = 'Could not complete the request. Please try again.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> deleteClass(int id) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await _repository.deleteClass(id);
      await fetchClasses(refresh: true, query: _query);
      return true;
    } catch (e) {
      _errorMessage = e is StateError
          ? e.message.toString()
          : 'Could not delete class. Please try again.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchAllClasses() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _classes = await _repository.getAllClasses();
    } catch (e) {
      _errorMessage = 'Could not complete the request. Please try again.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  List<ClassModel> filterClasses(String query) => _classes;
}
