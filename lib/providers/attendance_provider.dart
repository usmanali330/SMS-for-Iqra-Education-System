import 'package:flutter/material.dart';
import '../models/attendance_model.dart';
import '../models/student_model.dart';
import '../repositories/attendance_repository.dart';
import '../repositories/student_repository.dart';

class AttendanceProvider with ChangeNotifier {
  final AttendanceRepository _repository = AttendanceRepository();
  final StudentRepository _studentRepository = StudentRepository();

  List<AttendanceModel> _attendanceList = [];
  List<AttendanceDaySummary> _recentSchoolSummary = const [];
  List<StudentModel> _classStudents = [];
  bool _isLoading = false;
  String? _errorMessage;
  String? _currentDate;
  int? _currentClassId;
  int _loadToken = 0;

  List<AttendanceModel> get attendanceList => _attendanceList;
  List<AttendanceDaySummary> get recentSchoolSummary => _recentSchoolSummary;
  List<StudentModel> get classStudents => _classStudents;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> loadRecentSchoolSummary() async {
    try {
      _recentSchoolSummary = await _repository.getRecentSchoolAttendanceSummary();
      notifyListeners();
    } catch (error) {
      debugPrint('Could not load recent attendance summary: $error');
    }
  }

  Future<void> loadClassAttendance(String date, int classId) async {
    final token = ++_loadToken;
    _isLoading = true;
    _errorMessage = null;
    _currentDate = date;
    _currentClassId = classId;
    notifyListeners();

    try {
      final students = await _studentRepository.getStudentsByClass(classId);
      final attendance = await _repository.getAttendanceByDateAndClass(
        date,
        classId,
      );
      if (token != _loadToken) return;
      _classStudents = students;
      _attendanceList = attendance;
    } catch (e) {
      if (token != _loadToken) return;
      _errorMessage = 'Could not complete the request. Please try again.';
    } finally {
      if (token == _loadToken) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  String statusForStudent(int studentId) {
    final record = _attendanceList.where((a) => a.studentId == studentId);
    if (record.isEmpty) return 'Present';
    return record.first.status;
  }

  void setStudentStatus(int studentId, String status) {
    final index = _attendanceList.indexWhere((a) => a.studentId == studentId);
    if (index >= 0) {
      _attendanceList[index] = _attendanceList[index].copyWith(status: status);
    } else if (_currentDate != null && _currentClassId != null) {
      _attendanceList.add(
        AttendanceModel(
          studentId: studentId,
          classId: _currentClassId!,
          date: _currentDate!,
          status: status,
        ),
      );
    }
    notifyListeners();
  }

  void setAllStudentStatuses(Iterable<int> studentIds, String status) {
    final ids = studentIds.toSet();
    if (ids.isEmpty) return;

    final updatedIds = <int>{};
    _attendanceList = _attendanceList.map((attendance) {
      if (!ids.contains(attendance.studentId)) return attendance;
      updatedIds.add(attendance.studentId);
      return attendance.copyWith(status: status);
    }).toList();

    if (_currentDate != null && _currentClassId != null) {
      for (final studentId in ids.difference(updatedIds)) {
        _attendanceList.add(
          AttendanceModel(
            studentId: studentId,
            classId: _currentClassId!,
            date: _currentDate!,
            status: status,
          ),
        );
      }
    }

    notifyListeners();
  }

  Future<bool> saveClassAttendance() async {
    if (_currentDate == null || _currentClassId == null) return false;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final records = _classStudents.where((student) => student.id != null).map(
        (student) {
          final existing = _attendanceList
              .where((a) => a.studentId == student.id)
              .toList();
          final status = existing.isNotEmpty
              ? existing.first.status
              : 'Present';
          return AttendanceModel(
            studentId: student.id!,
            classId: _currentClassId!,
            date: _currentDate!,
            status: status,
          );
        },
      ).toList();

      await _repository.replaceAttendanceForDateAndClass(
        _currentDate!,
        _currentClassId!,
        records,
      );
      await loadClassAttendance(_currentDate!, _currentClassId!);
      return true;
    } catch (e) {
      _errorMessage = 'Could not complete the request. Please try again.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchStudentAttendance(int studentId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _attendanceList = await _repository.getStudentAttendance(studentId);
    } catch (e) {
      _errorMessage = 'Could not complete the request. Please try again.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
