import 'package:flutter/material.dart';
import '../models/class_model.dart';
import '../models/parent_model.dart';
import '../models/student_model.dart';
import '../repositories/class_repository.dart';
import '../repositories/parent_repository.dart';
import '../repositories/student_repository.dart';
import '../utils/pagination.dart';

class StudentProvider with ChangeNotifier {
  final StudentRepository _repository = StudentRepository();
  final ClassRepository _classRepository = ClassRepository();
  final ParentRepository _parentRepository = ParentRepository();

  final PaginationState _pagination = PaginationState();

  List<StudentModel> _students = [];
  List<StudentModel> _pickerStudents = [];
  Map<int, ClassModel> _classesById = {};
  bool _isLoading = false;
  String? _errorMessage;
  bool _lastDeleteArchived = false;
  int _activeCount = 0;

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
      _pagination.setTotal(await _repository.getStudentCount());
      _activeCount = await _repository.getActiveStudentCount();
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
      if (refresh) {
        _students = page;
      } else {
        _students = [..._students, ...page];
      }
      _pagination.appendPage(page.length);
      _pagination.setTotal(
        await _repository.getStudentCount(
          classId: _classIdFilter,
          status: _statusFilter,
          query: _query.isEmpty ? null : _query,
        ),
      );
      _activeCount = await _repository.getActiveStudentCount();
    } catch (e) {
      _errorMessage = 'Could not complete the request. Please try again.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Loads up to 100 students for dropdowns (forms).
  Future<void> loadStudentsForPicker() async {
    try {
      await _loadClasses();
      _pickerStudents = await _repository.getStudentsPage(
        limit: 100,
        offset: 0,
      );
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
      _students = [..._students, ...page];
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
      return await _repository.getStudentById(id);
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
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      StudentModel payload = student;

      if (!isEdit) {
        final parentId = await _createParentIfNeeded(
          fatherName: guardianName?.trim().isNotEmpty == true
              ? guardianName
              : student.fatherName,
          motherName: student.motherName,
          phone: parentPhone,
          occupation: fatherOccupation,
          address: student.address,
        );
        payload = student.copyWith(parentId: parentId);
        final insertedId = await _repository.insertStudent(
          payload,
          admissionInquiryId: admissionInquiryId,
        );
        payload = payload.copyWith(id: insertedId);
      } else {
        if (student.parentId != null &&
            (parentPhone != null || student.fatherName != null)) {
          final parent = await _parentRepository.getParentById(
            student.parentId!,
          );
          if (parent != null) {
            await _parentRepository.updateParent(
              parent.copyWith(
                fatherName: guardianName?.trim().isNotEmpty == true
                    ? guardianName
                    : student.fatherName ?? parent.fatherName,
                motherName: student.motherName ?? parent.motherName,
                phone: parentPhone ?? parent.phone,
                occupation: fatherOccupation ?? parent.occupation,
                address: student.address ?? parent.address,
              ),
            );
          }
        }
        await _repository.updateStudent(student);
      }

      await fetchStudents(
        refresh: true,
        query: _query,
        classId: _classIdFilter,
        statusFilter: _statusFilter,
      );
      return isEdit ? true : payload.id != null;
    } catch (e) {
      _errorMessage = 'Could not complete the request. Please try again.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<int> _createParentIfNeeded({
    String? fatherName,
    String? motherName,
    String? phone,
    String? occupation,
    String? address,
  }) async {
    final parent = ParentModel(
      parentId: 'PRN-${DateTime.now().millisecondsSinceEpoch}',
      fatherName: fatherName ?? 'Guardian',
      motherName: motherName,
      phone: phone,
      occupation: occupation,
      address: address,
      status: 1,
    );
    return _parentRepository.insertParent(parent);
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
      _students = await _repository.getStudentsByClass(classId, limit: 100);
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
