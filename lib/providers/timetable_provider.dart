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

  Future<void> fetchTimetableByClass(int classId, {String? season}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _timetable = await _repository.getTimetableByClass(classId, season: season);
    } catch (e) {
      _errorMessage = 'Could not complete the request. Please try again.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchAllTimetable({String? season}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _timetable = await _repository.getAllTimetable(season: season);
    } catch (e) {
      _errorMessage = 'Could not complete the request. Please try again.';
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
      if (await _repository.hasTeacherConflict(timetable)) {
        _errorMessage = 'Teacher is already booked during this period';
        return false;
      }
      await _repository.insertTimetable(timetable);
      return true;
    } catch (e) {
      _errorMessage = 'Could not complete the request. Please try again.';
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
      if (await _repository.hasTeacherConflict(timetable)) {
        _errorMessage = 'Teacher is already booked during this period';
        return false;
      }
      await _repository.updateTimetable(timetable);
      return true;
    } catch (e) {
      _errorMessage = 'Could not complete the request. Please try again.';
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
      _errorMessage = 'Could not complete the request. Please try again.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<int> copySummerToWinter() async {
    try {
      final copied = await _repository.copySummerToWinter();
      await fetchAllTimetable(season: 'Winter');
      return copied;
    } catch (e) {
      _errorMessage = 'Could not complete the request. Please try again.';
      notifyListeners();
      return 0;
    }
  }

  void clear() {
    _timetable = [];
    _isLoading = false;
    _errorMessage = null;
    notifyListeners();
  }
}
