import 'package:flutter/material.dart';
import '../models/class_model.dart';
import '../repositories/class_repository.dart';

class ClassProvider with ChangeNotifier {
  final ClassRepository _repository = ClassRepository();

  List<ClassModel> _classes = [];
  Map<int, int> _studentCounts = {};
  bool _isLoading = false;
  String? _errorMessage;

  List<ClassModel> get classes => _classes;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  int get totalClasses => _classes.length;

  int studentCountFor(int? classId) =>
      classId == null ? 0 : (_studentCounts[classId] ?? 0);

  String classLabel(ClassModel classModel) {
    final section = classModel.section;
    return section != null && section.isNotEmpty
        ? '${classModel.className} ($section)'
        : classModel.className;
  }

  Future<void> fetchClasses() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _classes = await _repository.getAllClasses();
      _studentCounts = {};
      for (final cls in _classes) {
        if (cls.id != null) {
          _studentCounts[cls.id!] =
              await _repository.getStudentCountByClass(cls.id!);
        }
      }
    } catch (e) {
      _errorMessage = 'Failed to fetch classes: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<ClassModel?> getClassById(int id) async {
    try {
      return await _repository.getClassById(id);
    } catch (e) {
      _errorMessage = 'Failed to load class: $e';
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
      await fetchClasses();
      return true;
    } catch (e) {
      _errorMessage = 'Failed to save class: $e';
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
      await fetchClasses();
      return true;
    } catch (e) {
      _errorMessage = 'Failed to delete class: $e';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  List<ClassModel> filterClasses(String query) {
    final trimmed = query.trim().toLowerCase();
    if (trimmed.isEmpty) return _classes;
    return _classes
        .where(
          (c) =>
              c.className.toLowerCase().contains(trimmed) ||
              (c.section?.toLowerCase().contains(trimmed) ?? false) ||
              (c.classTeacher?.toLowerCase().contains(trimmed) ?? false) ||
              (c.roomNo?.toLowerCase().contains(trimmed) ?? false),
        )
        .toList();
  }
}
