import 'package:flutter/material.dart';
import '../models/class_model.dart';
import '../models/parent_model.dart';
import '../models/student_model.dart';
import '../repositories/class_repository.dart';
import '../repositories/admission_repository.dart';
import '../repositories/student_repository.dart';
import '../repositories/fee_register_repository.dart';
import '../utils/pagination.dart';

class StudentProvider with ChangeNotifier {
  final StudentRepository _repository = StudentRepository();
  final ClassRepository _classRepository = ClassRepository();
  final FeeRegisterRepository _fees = FeeRegisterRepository();

  Future<Map<int, String>> _feeStatusesFor(List<StudentModel> students) =>
      _fees.studentStatuses(students.map((s) => s.id).whereType<int>());

  final PaginationState _pagination = PaginationState();

  List<StudentModel> _students = [];
  List<StudentModel> _pickerStudents = [];
  Map<int, ClassModel> _classesById = {};
  bool _isLoading = false;
  String? _errorMessage;
  int? lastSavedStudentId;
  bool _lastDeleteArchived = false;
  int _activeCount = 0;
  int _inactiveCount = 0;
  int _registeredCount = 0;

  String _query = '';
  int? _classIdFilter;
  int? _statusFilter;

  List<StudentModel> get students => _students;
  List<StudentModel> get pickerStudents =>
      _pickerStudents.isNotEmpty ? _pickerStudents : _students;
  List<ClassModel> get classes {
    final list = _classesById.values.toList();
    list.sort((a, b) => a.className.compareTo(b.className));
    return list;
  }

  bool get isLoading => _isLoading;
  bool get isLoadingMore => _pagination.isLoadingMore;
  bool get hasMore => _pagination.hasMore;
  String? get errorMessage => _errorMessage;
  bool get lastDeleteArchived => _lastDeleteArchived;
  int get totalStudents => _pagination.totalCount;
  int get loadedStudents => _pagination.loadedCount;
  int get activeStudents => _activeCount;
  int get inactiveStudents => _inactiveCount;
  int get registeredStudents => _registeredCount;

  String classLabel(StudentModel student) {
    if (student.classId == null) return '-';
    final classModel = _classesById[student.classId];
    if (classModel == null) return 'Class ${student.classId}';
    final section = classModel.section;
    return section != null && section.isNotEmpty
        ? '${classModel.className} ($section)'
        : classModel.className;
  }

  String statusLabel(StudentModel student) =>
      student.status == 1 ? 'Active' : 'Inactive';

  String fullName(StudentModel student) {
    final lastName = student.lastName?.trim();
    return lastName == null || lastName.isEmpty
        ? student.firstName
        : '${student.firstName} $lastName';
  }

  Future<void> _loadClasses() async {
    final classList = await _classRepository.getAllClasses();
    _classesById = {
      for (final c in classList)
        if (c.id != null) c.id!: c,
    };
  }

  Future<void> fetchSummary() async {
    _errorMessage = null;
    notifyListeners();
    try {
      await _loadClasses();
      final counts = await _repository.getStudentStatusCounts();
      _pagination.setTotal(counts['total'] ?? 0);
      _registeredCount = counts['total'] ?? 0;
      _activeCount = counts['active'] ?? 0;
      _inactiveCount = counts['inactive'] ?? 0;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Could not complete the request. Please try again.';
      notifyListeners();
    }
  }

  Future<void> fetchStudents({
    bool refresh = true,
    String? query,
    int? classId,
    int? statusFilter,
    bool applyFilters = false,
  }) async {
    if (applyFilters || refresh) {
      if (query != null) _query = query;
      _classIdFilter = classId;
      _statusFilter = statusFilter;
    }

    if (refresh) {
      _isLoading = true;
      _pagination.reset();
      _students = [];
    }
    _errorMessage = null;
    notifyListeners();

    try {
      await _loadClasses();
      final page = await _repository.getStudentsPage(
        limit: kPageSize,
        offset: _pagination.loadedCount,
        classId: _classIdFilter,
        status: _statusFilter,
        query: _query.isEmpty ? null : _query,
      );
      final feeStatuses = await _feeStatusesFor(page);
      final currentPage = page
          .map(
            (student) => student.id == null || feeStatuses[student.id] == null
                ? student
                : student.copyWith(feeStatus: feeStatuses[student.id]),
          )
          .toList();
      if (refresh) {
        _students = currentPage;
      } else {
        _students = [..._students, ...currentPage];
      }
      _pagination.appendPage(page.length);
      _pagination.setTotal(
        await _repository.getStudentCount(
          classId: _classIdFilter,
          status: _statusFilter,
          query: _query.isEmpty ? null : _query,
        ),
      );
      final counts = await _repository.getStudentStatusCounts();
      _registeredCount = counts['total'] ?? 0;
      _activeCount = counts['active'] ?? 0;
      _inactiveCount = counts['inactive'] ?? 0;
    } catch (e) {
      _errorMessage = 'Could not complete the request. Please try again.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> refreshFeeStatuses() async {
    final feeStatuses = await _feeStatusesFor(_students);
    _students = _students
        .map(
          (student) => student.id == null || feeStatuses[student.id] == null
              ? student
              : student.copyWith(feeStatus: feeStatuses[student.id]),
        )
        .toList();
    if (_pickerStudents.isNotEmpty) {
      final pickerStatuses = await _feeStatusesFor(
        _pickerStudents,
      );
      _pickerStudents = _pickerStudents
          .map(
            (student) =>
                student.id == null || pickerStatuses[student.id] == null
                ? student
                : student.copyWith(feeStatus: pickerStatuses[student.id]),
          )
          .toList();
    }
    notifyListeners();
  }

  /// Loads up to 100 students for dropdowns (forms).
  Future<void> loadStudentsForPicker() async {
    try {
      await _loadClasses();
      final pickerRows = await _repository.getStudentsPage(
        limit: 100,
        offset: 0,
      );
      final feeStatuses = await _feeStatusesFor(pickerRows);
      _pickerStudents = pickerRows
          .map(
            (student) => student.id == null || feeStatuses[student.id] == null
                ? student
                : student.copyWith(feeStatus: feeStatuses[student.id]),
          )
          .toList();
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Could not complete the request. Please try again.';
      notifyListeners();
    }
  }

  Future<void> loadMoreStudents() async {
    if (_isLoading || _pagination.isLoadingMore || !_pagination.hasMore) return;
    _pagination.isLoadingMore = true;
    notifyListeners();
    try {
      final page = await _repository.getStudentsPage(
        limit: kPageSize,
        offset: _pagination.loadedCount,
        classId: _classIdFilter,
        status: _statusFilter,
        query: _query.isEmpty ? null : _query,
      );
      final feeStatuses = await _feeStatusesFor(page);
      _students = [
        ..._students,
        ...page.map(
          (student) => student.id == null || feeStatuses[student.id] == null
              ? student
              : student.copyWith(feeStatus: feeStatuses[student.id]),
        ),
      ];
      _pagination.appendPage(page.length);
    } catch (e) {
      _errorMessage = 'Could not complete the request. Please try again.';
    } finally {
      _pagination.isLoadingMore = false;
      notifyListeners();
    }
  }

  Future<StudentModel?> getStudentById(int id) async {
    try {
      final student = await _repository.getStudentById(id);
      if (student == null || student.id == null) return student;
      final statuses = await _fees.studentStatuses([student.id!]);
      return student.copyWith(feeStatus: statuses[student.id]);
    } catch (e) {
      _errorMessage = 'Could not complete the request. Please try again.';
      notifyListeners();
      return null;
    }
  }

  Future<bool> saveStudent({
    required StudentModel student,
    int? admissionInquiryId,
    String? parentPhone,
    String? guardianName,
    String? fatherOccupation,
    bool isEdit = false,
    bool acceptedDeclaration = false,
    String declarationParentName = '',
    int? confirmedFamilyId,
    bool isReAdmission = false,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    lastSavedStudentId = null;
    notifyListeners();

    try {
      final parent = ParentModel(
        id: student.parentId,
        parentId: student.parentId == null ? null : 'PRN-${student.parentId}',
        fatherName: student.fatherName ?? guardianName,
        motherName: student.motherName,
        phone: student.fatherMobile ?? parentPhone,
        occupation: student.fatherOccupation ?? fatherOccupation,
        address: student.address,
        emergencyContact: student.emergencyContact,
        fatherCnic: student.fatherNic,
        fatherMobile: student.fatherMobile ?? parentPhone,
        motherMobile: student.motherMobile,
        motherOccupation: student.motherOccupation,
        guardianName: student.guardianName,
        guardianRelationship: student.guardianRelationship,
      );
      lastSavedStudentId = await AdmissionRepository().save(
        student: student,
        parent: parent,
        acceptedDeclaration: acceptedDeclaration,
        declarationParentName: declarationParentName,
        confirmedFamilyId: confirmedFamilyId,
        admissionInquiryId: admissionInquiryId,
        editing: isEdit,
        isReAdmission: isReAdmission,
      );

      await fetchStudents(
        refresh: true,
        query: _query,
        classId: _classIdFilter,
        statusFilter: _statusFilter,
      );
      return true;
    } catch (e) {
      _errorMessage = e is StateError
          ? e.message
          : 'Could not complete the request. Please try again.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> deleteStudent(int id) async {
    _isLoading = true;
    _errorMessage = null;
    _lastDeleteArchived = false;
    notifyListeners();
    try {
      final result = await _repository.deleteStudent(id);
      _lastDeleteArchived = result < 0;
      await fetchStudents(
        refresh: true,
        query: _query,
        classId: _classIdFilter,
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

  Future<bool> toggleStudentStatus(StudentModel student) async {
    final updated = student.copyWith(status: student.status == 1 ? 0 : 1);
    return saveStudent(student: updated, isEdit: true);
  }

  /// Client-side filter on the currently loaded page(s).
  List<StudentModel> filterStudents(
    String query, {
    int? classId,
    int? statusFilter,
  }) => _students;

  Future<void> fetchStudentsByClass(int classId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await _loadClasses();
      final students = await _repository.getStudentsByClass(
        classId,
        limit: 100,
      );
      final feeStatuses = await _feeStatusesFor(students);
      _students = students
          .map(
            (student) => student.id == null || feeStatuses[student.id] == null
                ? student
                : student.copyWith(feeStatus: feeStatuses[student.id]),
          )
          .toList();
      _pagination.reset();
      _pagination.appendPage(_students.length);
      _pagination.setTotal(_students.length);
    } catch (e) {
      _errorMessage = 'Could not complete the request. Please try again.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  String fullNameById(int studentId) {
    final student = _students.where((s) => s.id == studentId).firstOrNull;
    if (student == null) return 'Unknown Student';
    return fullName(student);
  }

  void clear() {
    _students = [];
    _pickerStudents = [];
    _classesById = {};
    _isLoading = false;
    _errorMessage = null;
    _activeCount = 0;
    _query = '';
    _classIdFilter = null;
    _statusFilter = null;
    _pagination.reset();
    notifyListeners();
  }
}
