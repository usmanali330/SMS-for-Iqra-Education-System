import 'package:flutter/material.dart';
import '../models/attendance_model.dart';
import '../repositories/attendance_repository.dart';

class AttendanceProvider with ChangeNotifier {
  final AttendanceRepository _repository = AttendanceRepository();
  
  List<AttendanceModel> _attendanceList = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<AttendanceModel> get attendanceList => _attendanceList;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> fetchAttendance(String date, int classId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _attendanceList = await _repository.getAttendanceByDateAndClass(date, classId);
    } catch (e) {
      _errorMessage = "Failed to fetch attendance: \$e";
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> saveAttendance(List<AttendanceModel> list) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _repository.bulkInsertAttendance(list);
      return true;
    } catch (e) {
      _errorMessage = "Failed to save attendance: \$e";
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchStudentAttendance(int studentId) async {
    _isLoading = true;
    notifyListeners();
    try {
      _attendanceList = await _repository.getStudentAttendance(studentId);
    } catch (e) {
      _errorMessage = "Failed to fetch student attendance: \$e";
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
