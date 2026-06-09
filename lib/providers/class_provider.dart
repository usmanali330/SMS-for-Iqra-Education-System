import 'package:flutter/material.dart';
import '../models/class_model.dart';
import '../repositories/class_repository.dart';

class ClassProvider with ChangeNotifier {
  final ClassRepository _repository = ClassRepository();
  
  List<ClassModel> _classes = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<ClassModel> get classes => _classes;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> fetchClasses() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _classes = await _repository.getAllClasses();
    } catch (e) {
      _errorMessage = "Failed to fetch classes: \$e";
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addClass(ClassModel classModel) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _repository.insertClass(classModel);
      await fetchClasses();
      return true;
    } catch (e) {
      _errorMessage = "Failed to add class: \$e";
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> updateClass(ClassModel classModel) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _repository.updateClass(classModel);
      await fetchClasses();
      return true;
    } catch (e) {
      _errorMessage = "Failed to update class: \$e";
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> deleteClass(int id) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _repository.deleteClass(id);
      await fetchClasses();
      return true;
    } catch (e) {
      _errorMessage = "Failed to delete class: \$e";
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
