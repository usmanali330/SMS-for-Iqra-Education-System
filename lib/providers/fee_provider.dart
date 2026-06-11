import 'package:flutter/material.dart';
import '../models/fee_model.dart';
import '../models/student_model.dart';
import '../repositories/fee_repository.dart';
import '../repositories/student_repository.dart';

class SchoolFeeProvider with ChangeNotifier {
  final FeeRepository _repository = FeeRepository();
  final StudentRepository _studentRepository = StudentRepository();

  List<FeeModel> _fees = [];
  Map<int, StudentModel> _studentsById = {};
  bool _isLoading = false;
  String? _errorMessage;

  List<FeeModel> get fees => _fees;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  String studentName(int studentId) {
    final student = _studentsById[studentId];
    if (student == null) return 'Student #$studentId';
    final last = student.lastName?.trim();
    return last == null || last.isEmpty
        ? student.firstName
        : '${student.firstName} $last';
  }

  Future<void> _loadStudents() async {
    final students = await _studentRepository.getAllStudents();
    _studentsById = {for (final s in students) if (s.id != null) s.id!: s};
  }

  Future<void> fetchAllFees() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await _loadStudents();
      _fees = await _repository.getAllFees();
    } catch (e) {
      _errorMessage = 'Failed to fetch fees: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchPendingFees() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await _loadStudents();
      _fees = await _repository.getPendingFees();
    } catch (e) {
      _errorMessage = 'Failed to fetch pending fees: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchFeesByStudent(int studentId) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _loadStudents();
      _fees = await _repository.getFeesByStudent(studentId);
    } catch (e) {
      _errorMessage = 'Failed to fetch student fees: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> saveFee(FeeModel fee, {bool isEdit = false}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      if (isEdit) {
        await _repository.updateFee(fee);
      } else {
        await _repository.insertFee(fee);
      }
      await fetchAllFees();
      return true;
    } catch (e) {
      _errorMessage = 'Failed to save fee: $e';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> recordPayment(FeeModel fee, {String? paymentDate}) async {
    final updated = fee.copyWith(
      paymentStatus: 'Paid',
      paymentDate: paymentDate ?? DateTime.now().toIso8601String().split('T').first,
    );
    return saveFee(updated, isEdit: true);
  }

  Future<bool> deleteFee(int id) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await _repository.deleteFee(id);
      await fetchAllFees();
      return true;
    } catch (e) {
      _errorMessage = 'Failed to delete fee: $e';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  List<FeeModel> filterFees(String query, {String? statusFilter}) {
    Iterable<FeeModel> results = _fees;
    if (statusFilter != null && statusFilter.isNotEmpty) {
      results = results.where(
        (f) => (f.paymentStatus ?? '').toLowerCase() == statusFilter.toLowerCase(),
      );
    }
    final trimmed = query.trim().toLowerCase();
    if (trimmed.isEmpty) return results.toList();
    return results
        .where(
          (f) =>
              studentName(f.studentId).toLowerCase().contains(trimmed) ||
              (f.feeType?.toLowerCase().contains(trimmed) ?? false),
        )
        .toList();
  }
}
