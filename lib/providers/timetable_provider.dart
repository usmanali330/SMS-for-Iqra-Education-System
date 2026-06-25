import 'package:flutter/material.dart';
import '../models/timetable_model.dart';
import '../repositories/timetable_repository.dart';

class TimetableProvider with ChangeNotifier {
  final TimetableRepository _repository = TimetableRepository();
  
  List<TimetableModel> _timetable = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<TimetableModel> get timetable => _timetable;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> fetchTimetableByClass(int classId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _timetable = await _repository.getTimetableByClass(classId);
    } catch (e) {
      _errorMessage = 'Failed to fetch timetable: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchAllTimetable() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _timetable = await _repository.getAllTimetable();
    } catch (e) {
      _errorMessage = 'Failed to fetch timetable: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchTimetable({bool refresh = false}) async {
    if (refresh || _timetable.isEmpty) {
      await fetchAllTimetable();
    }
  }

  Future<bool> addTimetable(TimetableModel timetable) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _repository.insertTimetable(timetable);
      return true;
    } catch (e) {
      _errorMessage = "Failed to add timetable: $e";
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> updateTimetable(TimetableModel timetable) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _repository.updateTimetable(timetable);
      return true;
    } catch (e) {
      _errorMessage = "Failed to update timetable: $e";
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> deleteTimetable(int id) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _repository.deleteTimetable(id);
      return true;
    } catch (e) {
      _errorMessage = "Failed to delete timetable: $e";
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clear() {
    _timetable = [];
    _isLoading = false;
    _errorMessage = null;
    notifyListeners();
  }
}
