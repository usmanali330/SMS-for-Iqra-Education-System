import 'package:flutter/material.dart';
import '../models/fee_model.dart';
import '../models/parent_model.dart';
import '../models/student_model.dart';
import '../repositories/fee_register_repository.dart';
import '../repositories/fee_repository.dart';
import '../services/fee_service.dart';
import '../repositories/parent_repository.dart';
import '../repositories/student_repository.dart';
import '../services/accounting_service.dart';
import '../utils/pagination.dart';

class SchoolFeeProvider with ChangeNotifier {
  final FeeRepository _repository = FeeRepository();
  final FeeService _feeService = FeeService();
  final StudentRepository _studentRepository = StudentRepository();
  final ParentRepository _parentRepository = ParentRepository();
  final AccountingService _accountingService = AccountingService();
  final PaginationState _pagination = PaginationState();

  List<FeeModel> _fees = [];
  final Map<int, StudentModel> _studentsById = {};
  final Map<int, ParentModel> _parentsById = {};
  bool _isLoading = false;
  String? _errorMessage;

  String _query = '';
  String? _statusFilter;
  bool _pendingOnly = false;

  List<FeeModel> get fees => _fees;
  bool get isLoading => _isLoading;
  bool get isLoadingMore => _pagination.isLoadingMore;
  bool get hasMore => _pagination.hasMore;
  String? get errorMessage => _errorMessage;
  int get totalFees => _pagination.totalCount;
  int get loadedFees => _pagination.loadedCount;
  double _paidRevenue = 0;
  int _pendingFeeCount = 0;
  double get paidRevenue => _paidRevenue;
  int get pendingFeeCount => _pendingFeeCount;

  String studentName(int studentId) {
    final student = _studentsById[studentId];
    if (student == null) return 'Student #$studentId';
    final last = student.lastName?.trim();
    return last == null || last.isEmpty
        ? student.firstName
        : '${student.firstName} $last';
  }

  StudentModel? studentFor(int studentId) => _studentsById[studentId];

  String studentIdentifier(int studentId) {
    final student = _studentsById[studentId];
    return student?.studentId?.trim().isNotEmpty == true
        ? student!.studentId!
        : 'Student #$studentId';
  }

  String admissionNumber(int studentId) {
    final value = _studentsById[studentId]?.admissionNo?.trim();
    return value == null || value.isEmpty ? 'Not Available' : value;
  }

  String rollNumber(int studentId) {
    final value = _studentsById[studentId]?.rollNo?.trim();
    return value == null || value.isEmpty ? 'Not Available' : value;
  }

  String classSectionLabel(int studentId) {
    final student = _studentsById[studentId];
    if (student == null) return 'Not Available';
    final classId = student.classId == null ? null : 'Class ${student.classId}';
    final sectionId = student.sectionId == null
        ? null
        : 'Section ${student.sectionId}';
    return [classId, sectionId].whereType<String>().join(' • ').trim().isEmpty
        ? 'Not Available'
        : [classId, sectionId].whereType<String>().join(' • ');
  }

  String parentName(int studentId) {
    final student = _studentsById[studentId];
    if (student == null) return 'Not Available';
    final parent = student.parentId == null
        ? null
        : _parentsById[student.parentId!];
    final parentFather = parent?.fatherName?.trim();
    if (parentFather != null && parentFather.isNotEmpty) return parentFather;
    final studentFather = student.fatherName?.trim();
    if (studentFather != null && studentFather.isNotEmpty) return studentFather;
    return 'Not Available';
  }

  String parentContact(int studentId) {
    final student = _studentsById[studentId];
    if (student == null || student.parentId == null) return 'Not Available';
    final parent = _parentsById[student.parentId!];
    final phone = parent?.phone?.trim();
    if (phone != null && phone.isNotEmpty) return phone;
    final emergency = parent?.emergencyContact?.trim();
    if (emergency != null && emergency.isNotEmpty) return emergency;
    return 'Not Available';
  }

  Future<void> _ensureStudentsForFees(List<FeeModel> fees) async {
    final missing = fees
        .map((f) => f.studentId)
        .where((id) => !_studentsById.containsKey(id))
        .toSet()
        .toList();
    if (missing.isEmpty) return;
    final students = await _studentRepository.getStudentsByIds(missing);
    for (final s in students) {
      if (s.id != null) _studentsById[s.id!] = s;
    }
    final parentIds = students
        .where((student) => student.parentId != null)
        .map((student) => student.parentId!)
        .where((id) => !_parentsById.containsKey(id))
        .toSet();
    for (final parentId in parentIds) {
      final parent = await _parentRepository.getParentById(parentId);
      if (parent != null && parent.id != null) {
        _parentsById[parent.id!] = parent;
      }
    }
  }

  Future<void> fetchSummary() async {
    try {
      _pagination.setTotal(await _repository.getFeeCount());
      final register = FeeRegisterRepository();
      _paidRevenue = (await register.totalCollected()).toDouble();
      _pendingFeeCount = (await register.students())
          .where((student) => student.balance > 0)
          .length;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Could not complete the request. Please try again.';
      notifyListeners();
    }
  }

  Future<void> fetchAllFees({
    bool refresh = true,
    String? query,
    String? statusFilter,
    bool applyFilters = false,
  }) async {
    _pendingOnly = false;
    if (applyFilters || refresh) {
      if (query != null) _query = query;
      _statusFilter = statusFilter;
    }
    await _fetchPage(refresh: refresh);
  }

  Future<void> fetchPendingFees({bool refresh = true}) async {
    _pendingOnly = true;
    if (refresh) {
      _isLoading = true;
      _pagination.reset();
      _fees = [];
    }
    _errorMessage = null;
    notifyListeners();
    try {
      final page = await _feeService.getFeesByStatus(
        'Unpaid',
        limit: kPageSize,
        offset: _pagination.loadedCount,
      );
      _fees = refresh ? page : [..._fees, ...page];
      _pagination.appendPage(page.length);
      _pagination.setTotal(await _repository.getPendingFeeCount());
      await _ensureStudentsForFees(page);
    } catch (e) {
      _errorMessage = 'Could not complete the request. Please try again.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _fetchPage({bool refresh = true}) async {
    if (refresh) {
      _isLoading = true;
      _pagination.reset();
      _fees = [];
    }
    _errorMessage = null;
    notifyListeners();
    try {
      final rawPage = await _repository.getFeesPage(
        limit: kPageSize,
        offset: _pagination.loadedCount,
        status: _statusFilter,
        query: _query.isEmpty ? null : _query,
      );
      final computedPage = await _feeService.applyStatuses(rawPage);
      final page = _statusFilter == null
          ? computedPage
          : computedPage.where((fee) => fee.paymentStatus == _statusFilter).toList();
      _fees = refresh ? page : [..._fees, ...page];
      _pagination.appendPage(page.length);
      _pagination.setTotal(
        await _repository.getFeeCount(
          status: _statusFilter,
          query: _query.isEmpty ? null : _query,
        ),
      );
      await _ensureStudentsForFees(page);
    } catch (e) {
      _errorMessage = 'Could not complete the request. Please try again.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadMoreFees() async {
    if (_isLoading || _pagination.isLoadingMore || !_pagination.hasMore) return;
    _pagination.isLoadingMore = true;
    notifyListeners();
    try {
      final page = _pendingOnly
          ? await _feeService.getFeesByStatus(
              'Unpaid',
              limit: kPageSize,
              offset: _pagination.loadedCount,
            )
          : await _repository.getFeesPage(
              limit: kPageSize,
              offset: _pagination.loadedCount,
              status: null,
              query: _query.isEmpty ? null : _query,
            );
      final computedPage = await _feeService.applyStatuses(page);
      final visiblePage = _pendingOnly || _statusFilter == null
          ? computedPage
          : computedPage.where((fee) => fee.paymentStatus == _statusFilter).toList();
      _fees = [..._fees, ...visiblePage];
      _pagination.appendPage(visiblePage.length);
      await _ensureStudentsForFees(visiblePage);
    } catch (e) {
      _errorMessage = 'Could not complete the request. Please try again.';
    } finally {
      _pagination.isLoadingMore = false;
      notifyListeners();
    }
  }

  Future<void> fetchFeesByStudent(int studentId) async {
    _isLoading = true;
    _pendingOnly = false;
    _pagination.reset();
    notifyListeners();
    try {
      final rawFees = await _repository.getFeesByStudent(studentId, limit: kPageSize);
      _fees = await _feeService.applyStatuses(rawFees);
      _pagination.appendPage(_fees.length);
      _pagination.setTotal(_fees.length);
      await _ensureStudentsForFees(_fees);
    } catch (e) {
      _errorMessage = 'Could not complete the request. Please try again.';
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
        await _accountingService.syncStudentFeeStatusForId(fee.studentId);
      } else {
        await _repository.insertFee(fee);
        await _accountingService.syncStudentFeeStatusForId(fee.studentId);
      }
      await fetchSummary();
      await fetchAllFees(
        refresh: true,
        query: _query,
        statusFilter: _statusFilter,
      );
      return true;
    } catch (e) {
      _errorMessage = 'Could not complete the request. Please try again.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<int> generateMonthlyVouchers({
    required String month,
    required String dueDate,
    required double amount,
    int? classId,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final count = await _repository.generateMonthlyVouchers(
        month: month,
        dueDate: dueDate,
        amount: amount,
        classId: classId,
      );
      await fetchSummary();
      await fetchAllFees(refresh: true, query: _query, statusFilter: _statusFilter);
      return count;
    } catch (e) {
      _errorMessage = 'Could not complete the request. Please try again.';
      return 0;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<List<FeeModel>> fetchVouchersByMonth(String month) async {
    try {
      final vouchers = await _repository.getVouchersByMonth(month);
      await _ensureStudentsForFees(vouchers);
      return vouchers;
    } catch (e) {
      _errorMessage = 'Could not complete the request. Please try again.';
      notifyListeners();
      return [];
    }
  }

  Future<bool> recordPayment(
    FeeModel fee, {
    String? paymentDate,
    double? amount,
    String? paymentMethod,
    String? reference,
    String? remarks,
    String? receivedBy,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final paid = amount ?? fee.amount;
      final result = await _accountingService.recordFeePayment(
        fee: fee,
        amount: paid,
        paymentMethod: paymentMethod,
        reference: reference,
        remarks: remarks,
        receivedBy: receivedBy,
        paymentDate: paymentDate,
      );
      if (!result.success) {
        _errorMessage = result.message;
        return false;
      }
      await fetchSummary();
      if (_pendingOnly) {
        await fetchPendingFees(refresh: true);
      } else {
        await fetchAllFees(
          refresh: true,
          query: _query,
          statusFilter: _statusFilter,
        );
      }
      return true;
    } catch (e) {
      _errorMessage = 'Could not complete the request. Please try again.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> deleteFee(int id) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await _repository.deleteFee(id);
      await fetchAllFees(
        refresh: true,
        query: _query,
        statusFilter: _statusFilter,
      );
      return true;
    } catch (e) {
      _errorMessage = 'Could not complete the request. Please try again.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  List<FeeModel> filterFees(String query, {String? statusFilter}) {
    final q = query.trim().toLowerCase();
    return _fees.where((fee) {
      if (statusFilter != null && fee.paymentStatus != statusFilter) {
        return false;
      }
      if (q.isEmpty) return true;
      final name = studentName(fee.studentId).toLowerCase();
      return name.contains(q) ||
          (fee.feeType ?? '').toLowerCase().contains(q) ||
          fee.studentId.toString().contains(q);
    }).toList();
  }
}
