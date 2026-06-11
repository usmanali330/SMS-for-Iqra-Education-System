import 'package:flutter/material.dart';
import '../models/subject_model.dart';
import '../repositories/subject_repository.dart';

class SubjectProvider with ChangeNotifier {
  final SubjectRepository _repository = SubjectRepository();
  
  List<SubjectModel> _subjects = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<SubjectModel> get subjects => _subjects;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> fetchAllSubjects() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _subjects = await _repository.getAllSubjects();
    } catch (e) {
      _errorMessage = 'Failed to fetch subjects: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchSubjectsByClass(int classId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _subjects = await _repository.getSubjectsByClass(classId);
    } catch (e) {
      _errorMessage = 'Failed to fetch subjects: $e';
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
      return true;
    } catch (e) {
      _errorMessage = 'Failed to add subject: $e';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
