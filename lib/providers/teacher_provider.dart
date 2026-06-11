import 'package:flutter/material.dart';
import '../models/teacher_model.dart';
import '../repositories/teacher_repository.dart';

class TeacherProvider with ChangeNotifier {
  final TeacherRepository _repository = TeacherRepository();

  List<TeacherModel> _teachers = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<TeacherModel> get teachers => _teachers;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  int get totalTeachers => _teachers.length;
  int get activeTeachers => _teachers.where((t) => t.status == 1).length;

  String statusLabel(TeacherModel teacher) =>
      teacher.status == 1 ? 'Active' : 'Inactive';

  Future<void> fetchTeachers() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _teachers = await _repository.getAllTeachers();
    } catch (e) {
      _errorMessage = 'Failed to fetch teachers: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<TeacherModel?> getTeacherById(int id) async {
    try {
      return await _repository.getTeacherById(id);
    } catch (e) {
      _errorMessage = 'Failed to load teacher: $e';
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
      await fetchTeachers();
      return true;
    } catch (e) {
      _errorMessage = 'Failed to save teacher: $e';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> deleteTeacher(int id) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await _repository.deleteTeacher(id);
      await fetchTeachers();
      return true;
    } catch (e) {
      _errorMessage = 'Failed to delete teacher: $e';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  List<TeacherModel> filterTeachers(String query, {int? statusFilter}) {
    Iterable<TeacherModel> results = _teachers;
    if (statusFilter != null) {
      results = results.where((t) => t.status == statusFilter);
    }
    final trimmed = query.trim().toLowerCase();
    if (trimmed.isEmpty) return results.toList();
    return results
        .where(
          (t) =>
              t.name.toLowerCase().contains(trimmed) ||
              (t.teacherId?.toLowerCase().contains(trimmed) ?? false) ||
              (t.employeeId?.toLowerCase().contains(trimmed) ?? false) ||
              (t.email?.toLowerCase().contains(trimmed) ?? false) ||
              (t.designation?.toLowerCase().contains(trimmed) ?? false),
        )
        .toList();
  }
}
