import 'package:flutter/material.dart';
import '../models/student_model.dart';
import '../repositories/student_repository.dart';

class StudentProvider with ChangeNotifier {
  final StudentRepository _repository = StudentRepository();
  
  List<StudentModel> _students = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<StudentModel> get students => _students;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> fetchStudents() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _students = await _repository.getAllStudents();
    } catch (e) {
      _errorMessage = "Failed to fetch students: \$e";
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addStudent(StudentModel student) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _repository.insertStudent(student);
      await fetchStudents();
      return true;
    } catch (e) {
      _errorMessage = "Failed to add student: \$e";
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> updateStudent(StudentModel student) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _repository.updateStudent(student);
      await fetchStudents();
      return true;
    } catch (e) {
      _errorMessage = "Failed to update student: \$e";
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> deleteStudent(int id) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _repository.deleteStudent(id);
      await fetchStudents();
      return true;
    } catch (e) {
      _errorMessage = "Failed to delete student: \$e";
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> searchStudents(String query) async {
    _isLoading = true;
    notifyListeners();
    try {
      _students = await _repository.searchStudents(query);
    } catch (e) {
      _errorMessage = "Search failed: \$e";
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
