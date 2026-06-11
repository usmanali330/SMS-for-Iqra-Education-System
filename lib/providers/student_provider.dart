import 'package:flutter/material.dart';
import '../models/class_model.dart';
import '../models/parent_model.dart';
import '../models/student_model.dart';
import '../repositories/class_repository.dart';
import '../repositories/parent_repository.dart';
import '../repositories/student_repository.dart';

class StudentProvider with ChangeNotifier {
  final StudentRepository _repository = StudentRepository();
  final ClassRepository _classRepository = ClassRepository();
  final ParentRepository _parentRepository = ParentRepository();

  List<StudentModel> _students = [];
  Map<int, ClassModel> _classesById = {};
  bool _isLoading = false;
  String? _errorMessage;

  List<StudentModel> get students => _students;
  List<ClassModel> get classes {
    final list = _classesById.values.toList();
    list.sort((a, b) => a.className.compareTo(b.className));
    return list;
  }

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  int get totalStudents => _students.length;
  int get activeStudents => _students.where((s) => s.status == 1).length;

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

  Future<void> fetchStudents() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final classList = await _classRepository.getAllClasses();
      _classesById = {for (final c in classList) if (c.id != null) c.id!: c};
      _students = await _repository.getAllStudents();
    } catch (e) {
      _errorMessage = 'Failed to fetch students: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<StudentModel?> getStudentById(int id) async {
    try {
      return await _repository.getStudentById(id);
    } catch (e) {
      _errorMessage = 'Failed to load student: $e';
      notifyListeners();
      return null;
    }
  }

  Future<bool> saveStudent({
    required StudentModel student,
    String? parentPhone,
    bool isEdit = false,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      StudentModel payload = student;

      if (!isEdit) {
        final parentId = await _createParentIfNeeded(
          fatherName: student.fatherName,
          motherName: student.motherName,
          phone: parentPhone,
          address: student.address,
        );
        payload = student.copyWith(parentId: parentId);
        await _repository.insertStudent(payload);
      } else {
        if (student.parentId != null &&
            (parentPhone != null || student.fatherName != null)) {
          final parent = await _parentRepository.getParentById(student.parentId!);
          if (parent != null) {
            await _parentRepository.updateParent(
              parent.copyWith(
                fatherName: student.fatherName ?? parent.fatherName,
                motherName: student.motherName ?? parent.motherName,
                phone: parentPhone ?? parent.phone,
                address: student.address ?? parent.address,
              ),
            );
          }
        }
        await _repository.updateStudent(student);
      }

      await fetchStudents();
      return true;
    } catch (e) {
      _errorMessage = 'Failed to save student: $e';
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
    String? address,
  }) async {
    final parent = ParentModel(
      parentId: 'PRN-${DateTime.now().millisecondsSinceEpoch}',
      fatherName: fatherName ?? 'Guardian',
      motherName: motherName,
      phone: phone,
      address: address,
      status: 1,
    );
    return _parentRepository.insertParent(parent);
  }

  Future<bool> deleteStudent(int id) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await _repository.deleteStudent(id);
      await fetchStudents();
      return true;
    } catch (e) {
      _errorMessage = 'Failed to delete student: $e';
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

  List<StudentModel> filterStudents(
    String query, {
    int? classId,
    int? statusFilter,
  }) {
    Iterable<StudentModel> results = _students;

    if (classId != null) {
      results = results.where((student) => student.classId == classId);
    }

    if (statusFilter != null) {
      results = results.where((student) => student.status == statusFilter);
    }

    final trimmed = query.trim().toLowerCase();
    if (trimmed.isEmpty) return results.toList();

    return results.where((student) {
      final name = fullName(student).toLowerCase();
      return name.contains(trimmed) ||
          (student.studentId?.toLowerCase().contains(trimmed) ?? false) ||
          (student.admissionNo?.toLowerCase().contains(trimmed) ?? false) ||
          (student.rollNo?.toLowerCase().contains(trimmed) ?? false) ||
          (student.fatherName?.toLowerCase().contains(trimmed) ?? false) ||
          (student.phone?.toLowerCase().contains(trimmed) ?? false);
    }).toList();
  }
}
