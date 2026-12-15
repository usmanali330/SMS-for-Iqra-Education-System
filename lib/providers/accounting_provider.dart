import 'package:flutter/material.dart';

import '../models/fee_model.dart';
import '../models/salary_payout_model.dart';
import '../models/student_due_summary.dart';
import '../models/student_model.dart';
import '../models/teacher_model.dart';
import '../repositories/student_repository.dart';
import '../repositories/teacher_repository.dart';
import '../services/accounting_service.dart';
import '../services/settings_service.dart';

class AccountingProvider with ChangeNotifier {
  final AccountingService _service = AccountingService();
  final StudentRepository _studentRepository = StudentRepository();
  final TeacherRepository _teacherRepository = TeacherRepository();

  bool _isLoading = false;
  String? _errorMessage;

  SalaryDashboardStats? _salaryStats;
  List<SalaryPayoutModel> _recentPayouts = [];
  List<StudentDueSummary> _studentDues = [];
  List<StudentDueSummary> _overdueStudents = [];
  StudentFinancialSummary? _selectedStudentFinance;
  StudentModel? _lookedUpStudent;
  List<TeacherModel> _staffWithSalary = [];

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  SalaryDashboardStats? get salaryStats => _salaryStats;
  List<SalaryPayoutModel> get recentPayouts => _recentPayouts;
  List<StudentDueSummary> get studentDues => _studentDues;
  List<StudentDueSummary> get overdueStudents => _overdueStudents;
  StudentFinancialSummary? get selectedStudentFinance =>
      _selectedStudentFinance;
  StudentModel? get lookedUpStudent => _lookedUpStudent;
  List<TeacherModel> get staffWithSalary => _staffWithSalary;

  Future<void> fetchSalaryDashboard() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _salaryStats = await _service.getSalaryDashboardStats();
      _recentPayouts = await _service.getRecentSalaryPayouts();
      _staffWithSalary = (await _teacherRepository.getTeachersPage(
        status: 1,
        limit: 500,
      )).where((t) => (t.salary ?? 0) > 0).toList();
    } catch (e) {
      _errorMessage = 'Could not complete the request. Please try again.';
      _salaryStats ??= SalaryDashboardStats(
        totalPaid: 0,
        pendingTotal: 0,
        staffCount: 0,
        averageSalary: 0,
      );
      _recentPayouts = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchStudentDues({String? query}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _studentDues = await _service.getStudentDues(query: query);
    } catch (e) {
      _errorMessage = 'Could not complete the request. Please try again.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchOverdueStudents() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _overdueStudents = await _service.getCriticallyOverdueStudents();
    } catch (e) {
      _errorMessage = 'Could not complete the request. Please try again.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<StudentModel?> lookupStudent(String identifier) async {
    _lookedUpStudent = await _studentRepository.findByIdentifier(identifier);
    if (_lookedUpStudent?.id != null) {
      _selectedStudentFinance = await _service.getStudentFinancialSummary(
        _lookedUpStudent!.id!,
      );
    } else {
      _selectedStudentFinance = null;
    }
    notifyListeners();
    return _lookedUpStudent;
  }

  Future<StudentFinancialSummary?> loadStudentFinance(int studentId) async {
    _selectedStudentFinance = await _service.getStudentFinancialSummary(
      studentId,
    );
    notifyListeners();
    return _selectedStudentFinance;
  }

  Future<PaymentRecordResult> recordPaymentByIdentifier({
    required String identifier,
    required double amount,
    String? paymentMethod,
    String? reference,
    String? remarks,
    String? receivedBy,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final result = await _service.recordPaymentByStudentIdentifier(
        identifier: identifier,
        amount: amount,
        paymentMethod: paymentMethod,
        reference: reference,
        remarks: remarks,
        receivedBy: receivedBy,
      );
      if (!result.success) _errorMessage = result.message;
      if (result.success && _lookedUpStudent?.id != null) {
        await loadStudentFinance(_lookedUpStudent!.id!);
      }
      return result;
    } catch (e) {
      _errorMessage = 'Could not complete the request. Please try again.';
      return PaymentRecordResult(success: false, message: _errorMessage);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<PaymentRecordResult> recordFeePayment({
    required FeeModel fee,
    required double amount,
    String? paymentMethod,
    String? reference,
    String? remarks,
    String? receivedBy,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final result = await _service.recordFeePayment(
        fee: fee,
        amount: amount,
        paymentMethod: paymentMethod,
        reference: reference,
        remarks: remarks,
        receivedBy: receivedBy,
      );
      if (!result.success) _errorMessage = result.message;
      return result;
    } catch (e) {
      _errorMessage = 'Could not complete the request. Please try again.';
      return PaymentRecordResult(success: false, message: _errorMessage);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<PaymentRecordResult> recordSalaryPayout({
    required TeacherModel teacher,
    required double amount,
    required String month,
    String? paymentMethod,
    String? reference,
    String? remarks,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final result = await _service.recordSalaryPayout(
        teacher: teacher,
        amount: amount,
        month: month,
        paymentMethod: paymentMethod,
        reference: reference,
        remarks: remarks,
      );
      if (!result.success) {
        _errorMessage = result.message;
      } else {
        await fetchSalaryDashboard();
      }
      return result;
    } catch (e) {
      _errorMessage = 'Could not complete the request. Please try again.';
      return PaymentRecordResult(success: false, message: _errorMessage);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> saveWarningLetter({
    required int studentId,
    required String subject,
    required String content,
    required double overdueAmount,
    DateTime? generatedDate,
  }) async {
    try {
      await _service.saveWarningLetter(
        studentId: studentId,
        subject: subject,
        content: content,
        overdueAmount: overdueAmount,
        generatedDate: generatedDate,
      );
      return true;
    } catch (e) {
      _errorMessage = 'Could not complete the request. Please try again.';
      notifyListeners();
      return false;
    }
  }

  String teacherName(int teacherId) {
    final match = _staffWithSalary.where((t) => t.id == teacherId);
    if (match.isEmpty) return 'Staff #$teacherId';
    return match.first.name;
  }

  String formatCurrency(double amount) {
    final settings = SettingsService();
    if (amount >= 100000) {
      return '${settings.currencySymbol}${(amount / 100000).toStringAsFixed(1)}L';
    }
    if (amount >= 1000) {
      return '${settings.currencySymbol}${(amount / 1000).toStringAsFixed(1)}K';
    }
    return settings.formatCurrency(amount);
  }
}
