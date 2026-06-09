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

  Future<void> fetchTeachers() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _teachers = await _repository.getAllTeachers();
    } catch (e) {
      _errorMessage = "Failed to fetch teachers: \$e";
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addTeacher(TeacherModel teacher) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _repository.insertTeacher(teacher);
      await fetchTeachers();
      return true;
    } catch (e) {
      _errorMessage = "Failed to add teacher: \$e";
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> updateTeacher(TeacherModel teacher) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _repository.updateTeacher(teacher);
      await fetchTeachers();
      return true;
    } catch (e) {
      _errorMessage = "Failed to update teacher: \$e";
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> deleteTeacher(int id) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _repository.deleteTeacher(id);
      await fetchTeachers();
      return true;
    } catch (e) {
      _errorMessage = "Failed to delete teacher: \$e";
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
