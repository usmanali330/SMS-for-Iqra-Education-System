import 'dart:typed_data';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../repositories/user_repository.dart';
import '../repositories/settings_repository.dart';
import '../repositories/reminder_repository.dart';
import '../services/model_mappers.dart';
import 'notification_provider.dart';
import 'notice_provider.dart';
import 'timetable_provider.dart';

export 'notification_provider.dart';
export 'notice_provider.dart';
export 'timetable_provider.dart';


// Theme Provider
class ThemeProvider extends ChangeNotifier {
  bool _isDarkMode = false;

  bool get isDarkMode => _isDarkMode;

  void toggleTheme() {
    _isDarkMode = !_isDarkMode;
    notifyListeners();
  }

  void setDarkMode(bool isDark) {
    _isDarkMode = isDark;
    notifyListeners();
  }
}

// User Provider
class UserProvider extends ChangeNotifier {
  User? _currentUser;
  bool _isLoading = false;
  String? _error;

  User? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isLoggedIn => _currentUser != null;

  void setUser(User user) {
    _currentUser = user;
    _error = null;
    notifyListeners();
  }

  void logout(BuildContext context) {
    _currentUser = null;
    _error = null;
    
    // Clear all providers to prevent data leakage
    context.read<ExaminationProvider>().clear();
    context.read<ReminderProvider>().clear();
    context.read<TransportProvider>().clear();
    context.read<LibraryProvider>().clear();
    context.read<SchoolSettingsProvider>().clear();
    context.read<AdminProvider>().clear();
    context.read<TeacherPortalProvider>().clear();
    context.read<StudentPortalProvider>().clear();
    context.read<ParentPortalProvider>().clear();
    context.read<NotificationProvider>().clear();
    
    // Additional specialized providers
    try {
      context.read<TimetableProvider>().clear();
      context.read<NoticeProvider>().clear();
    } catch (e) {
      debugPrint('Error clearing specialized providers: $e');
    }

    notifyListeners();
  }

  void setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void setError(String? error) {
    _error = error;
    notifyListeners();
  }

  Future<bool> loginFromDatabase(
    String username,
    String password, {
    required String portalRole,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final repo = UserRepository();
      final model = await repo.login(username, password);
      if (model == null) {
        _error = 'Invalid username or password';
        return false;
      }
      setUser(User(
        id: '${model.id}',
        name: model.username,
        email: model.email ?? '',
        role: portalRole,
        phone: model.phone,
        username: model.username,
      ));
      return true;
    } catch (e) {
      _error = 'Login failed: $e';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}

// Examination Provider
class ExaminationProvider extends ChangeNotifier {
  List<Examination> _examinations = [];
  bool _isLoading = false;
  String? _error;

  List<Examination> get examinations => _examinations;
  bool get isLoading => _isLoading;
  String? get error => _error;

  void setExaminations(List<Examination> examinations) {
    _examinations = examinations;
    _error = null;
    notifyListeners();
  }

  void addExamination(Examination examination) {
    _examinations.add(examination);
    notifyListeners();
  }

  void updateExamination(Examination examination) {
    final index = _examinations.indexWhere((e) => e.id == examination.id);
    if (index != -1) {
      _examinations[index] = examination;
      notifyListeners();
    }
  }

  void deleteExamination(String id) {
    _examinations.removeWhere((e) => e.id == id);
    notifyListeners();
  }

  void setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void setError(String? error) {
    _error = error;
    notifyListeners();
  }

  void clear() {
    _examinations = [];
    _isLoading = false;
    _error = null;
    notifyListeners();
  }
}



// Reminder Provider
class ReminderProvider extends ChangeNotifier {
  final ReminderRepository _repository = ReminderRepository();
  List<Reminder> _reminders = [];
  bool _isLoading = false;
  String? _error;

  List<Reminder> get reminders => _reminders;
  List<Reminder> get pendingReminders => _reminders.where((r) => !r.isCompleted).toList();
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadReminders({String? userId, bool? isCompleted}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _reminders = await _repository.getReminders(userId: userId, isCompleted: isCompleted);
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addReminder(Reminder reminder) async {
    try {
      await _repository.insertReminder(reminder);
      _reminders.insert(0, reminder);
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> updateReminder(Reminder reminder) async {
    try {
      await _repository.updateReminder(reminder);
      final index = _reminders.indexWhere((r) => r.id == reminder.id);
      if (index != -1) {
        _reminders[index] = reminder;
        notifyListeners();
      }
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> markAsCompleted(String id) async {
    try {
      await _repository.markAsCompleted(id);
      final index = _reminders.indexWhere((r) => r.id == id);
      if (index != -1) {
        final r = _reminders[index];
        _reminders[index] = Reminder(
          id: r.id,
          title: r.title,
          description: r.description,
          reminderDate: r.reminderDate,
          reminderTime: r.reminderTime,
          reminderType: r.reminderType,
          priority: r.priority,
          assignedUser: r.assignedUser,
          isCompleted: true,
          createdAt: r.createdAt,
        );
        notifyListeners();
      }
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> deleteReminder(String id) async {
    try {
      await _repository.deleteReminder(id);
      _reminders.removeWhere((r) => r.id == id);
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  void setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void setError(String? error) {
    _error = error;
    notifyListeners();
  }

  void clear() {
    _reminders = [];
    _isLoading = false;
    _error = null;
    notifyListeners();
  }
}

// Transport Route Provider
class TransportProvider extends ChangeNotifier {
  List<TransportRoute> _routes = [];
  bool _isLoading = false;
  String? _error;

  List<TransportRoute> get routes => _routes;
  bool get isLoading => _isLoading;
  String? get error => _error;

  void setRoutes(List<TransportRoute> routes) {
    _routes = routes;
    _error = null;
    notifyListeners();
  }

  void addRoute(TransportRoute route) {
    _routes.add(route);
    notifyListeners();
  }

  void updateRoute(TransportRoute route) {
    final index = _routes.indexWhere((r) => r.id == route.id);
    if (index != -1) {
      _routes[index] = route;
      notifyListeners();
    }
  }

  void deleteRoute(String id) {
    _routes.removeWhere((r) => r.id == id);
    notifyListeners();
  }

  void setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void setError(String? error) {
    _error = error;
    notifyListeners();
  }

  void clear() {
    _routes = [];
    _isLoading = false;
    _error = null;
    notifyListeners();
  }
}

// Library Provider
class LibraryProvider extends ChangeNotifier {
  List<LibraryBook> _books = [];
  List<BookIssue> _issues = [];
  bool _isLoading = false;
  String? _error;

  List<LibraryBook> get books => _books;
  List<BookIssue> get issues => _issues;
  bool get isLoading => _isLoading;
  String? get error => _error;

  void setBooks(List<LibraryBook> books) {
    _books = books;
    _error = null;
    notifyListeners();
  }

  void addBook(LibraryBook book) {
    _books.add(book);
    notifyListeners();
  }

  void updateBook(LibraryBook book) {
    final index = _books.indexWhere((b) => b.id == book.id);
    if (index != -1) {
      _books[index] = book;
      notifyListeners();
    }
  }

  void deleteBook(String id) {
    _books.removeWhere((b) => b.id == id);
    notifyListeners();
  }

  void setIssues(List<BookIssue> issues) {
    _issues = issues;
    notifyListeners();
  }

  void addIssue(BookIssue issue) {
    _issues.add(issue);
    notifyListeners();
  }

  void setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void setError(String? error) {
    _error = error;
    notifyListeners();
  }

  void clear() {
    _books = [];
    _issues = [];
    _isLoading = false;
    _error = null;
    notifyListeners();
  }
}

// School Settings Provider
class SchoolSettingsProvider extends ChangeNotifier {
  final SettingsRepository _repository = SettingsRepository();
  SchoolSettings? _settings;
  Uint8List? _schoolLogoBytes;
  Uint8List? _schoolStampBytes;
  bool _isLoading = false;
  String? _error;

  SchoolSettings? get settings => _settings;
  Uint8List? get schoolLogoBytes => _schoolLogoBytes;
  Uint8List? get schoolStampBytes => _schoolStampBytes;
  bool get isLoading => _isLoading;
  String? get error => _error;

  String get schoolName => _settings?.schoolName ?? 'School ERP';
  String get schoolAddress => _settings?.schoolAddress ?? '';
  String get schoolMotto => _settings?.schoolMotto ?? '';
  String get schoolPhone => _settings?.schoolPhone ?? '';
  String get schoolEmail => _settings?.schoolEmail ?? '';
  String get schoolWebsite => _settings?.schoolWebsite ?? '';
  String get principalName => _settings?.principalName ?? '';
  String get registrationNo => _settings?.registrationNo ?? '';
  String get academicSession => _settings?.academicSession ?? '';
  int get examPassPercentage => _settings?.examPassPercentage ?? 40;

  Future<void> loadSettings() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _settings = await _repository.getSettings();
      if (_settings != null) {
        if (_settings!.logoPath != null && _settings!.logoPath!.isNotEmpty) {
          final file = File(_settings!.logoPath!);
          if (await file.exists()) {
            _schoolLogoBytes = await file.readAsBytes();
          }
        }
        if (_settings!.stampPath != null && _settings!.stampPath!.isNotEmpty) {
          final file = File(_settings!.stampPath!);
          if (await file.exists()) {
            _schoolStampBytes = await file.readAsBytes();
          }
        }
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> saveSettings(SchoolSettings settings) async {
    _isLoading = true;
    notifyListeners();

    try {
      await _repository.updateSettings(settings);
      _settings = settings;
      
      // Reload bytes if paths changed
      if (settings.logoPath != null && settings.logoPath!.isNotEmpty) {
        final file = File(settings.logoPath!);
        if (await file.exists()) {
          _schoolLogoBytes = await file.readAsBytes();
        }
      } else {
        _schoolLogoBytes = settings.logoBytes;
      }

      if (settings.stampPath != null && settings.stampPath!.isNotEmpty) {
        final file = File(settings.stampPath!);
        if (await file.exists()) {
          _schoolStampBytes = await file.readAsBytes();
        }
      } else {
        _schoolStampBytes = settings.stampBytes;
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void setSettings(SchoolSettings settings) {
    _settings = settings;
    notifyListeners();
  }

  void updateSettings(SchoolSettings settings) {
    _settings = settings;
    notifyListeners();
  }

  void updateSchoolLogoBytes(Uint8List? bytes) {
    _schoolLogoBytes = bytes;
    if (_settings != null) {
      _settings = _settings!.copyWith(logoBytes: bytes);
    }
    notifyListeners();
  }

  void updateSchoolStampBytes(Uint8List? bytes) {
    _schoolStampBytes = bytes;
    if (_settings != null) {
      _settings = _settings!.copyWith(stampBytes: bytes);
    }
    notifyListeners();
  }

  void setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void setError(String? error) {
    _error = error;
    notifyListeners();
  }

  void clear() {
    _settings = null;
    _schoolLogoBytes = null;
    _schoolStampBytes = null;
    _isLoading = false;
    _error = null;
    notifyListeners();
  }
}

// Admin Portal Provider
class AdminProvider extends ChangeNotifier {
  List<Student> _students = [];
  List<Teacher> _teachers = [];
  List<Parent> _parents = [];
  List<SchoolClass> _classes = [];
  List<Subject> _subjects = [];
  bool _isLoading = false;
  String? _error;

  List<Student> get students => _students;
  List<Teacher> get teachers => _teachers;
  List<Parent> get parents => _parents;
  List<SchoolClass> get classes => _classes;
  List<Subject> get subjects => _subjects;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Dashboard stats
  int get totalStudents => _students.length;
  int get totalTeachers => _teachers.length;
  int get totalParents => _parents.length;
  int get totalClasses => _classes.length;
  int get totalSubjects => _subjects.length;

  void setStudents(List<Student> students) {
    _students = students;
    notifyListeners();
  }

  void addStudent(Student student) {
    _students.add(student);
    notifyListeners();
  }

  void updateStudent(Student student) {
    final index = _students.indexWhere((s) => s.id == student.id);
    if (index != -1) {
      _students[index] = student;
      notifyListeners();
    }
  }

  void deleteStudent(String id) {
    _students.removeWhere((s) => s.id == id);
    notifyListeners();
  }

  void setTeachers(List<Teacher> teachers) {
    _teachers = teachers;
    notifyListeners();
  }

  void addTeacher(Teacher teacher) {
    _teachers.add(teacher);
    notifyListeners();
  }

  void updateTeacher(Teacher teacher) {
    final index = _teachers.indexWhere((t) => t.id == teacher.id);
    if (index != -1) {
      _teachers[index] = teacher;
      notifyListeners();
    }
  }

  void deleteTeacher(String id) {
    _teachers.removeWhere((t) => t.id == id);
    notifyListeners();
  }

  void setParents(List<Parent> parents) {
    _parents = parents;
    notifyListeners();
  }

  void addParent(Parent parent) {
    _parents.add(parent);
    notifyListeners();
  }

  void updateParent(Parent parent) {
    final index = _parents.indexWhere((p) => p.id == parent.id);
    if (index != -1) {
      _parents[index] = parent;
      notifyListeners();
    }
  }

  void deleteParent(String id) {
    _parents.removeWhere((p) => p.id == id);
    notifyListeners();
  }

  void setClasses(List<SchoolClass> classes) {
    _classes = classes;
    notifyListeners();
  }

  void addClass(SchoolClass schoolClass) {
    _classes.add(schoolClass);
    notifyListeners();
  }

  void updateClass(SchoolClass schoolClass) {
    final index = _classes.indexWhere((c) => c.id == schoolClass.id);
    if (index != -1) {
      _classes[index] = schoolClass;
      notifyListeners();
    }
  }

  void deleteClass(String id) {
    _classes.removeWhere((c) => c.id == id);
    notifyListeners();
  }

  void setSubjects(List<Subject> subjects) {
    _subjects = subjects;
    notifyListeners();
  }

  void addSubject(Subject subject) {
    _subjects.add(subject);
    notifyListeners();
  }

  void updateSubject(Subject subject) {
    final index = _subjects.indexWhere((s) => s.id == subject.id);
    if (index != -1) {
      _subjects[index] = subject;
      notifyListeners();
    }
  }

  void deleteSubject(String id) {
    _subjects.removeWhere((s) => s.id == id);
    notifyListeners();
  }

  void setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void setError(String? error) {
    _error = error;
    notifyListeners();
  }

  void clear() {
    _students = [];
    _teachers = [];
    _parents = [];
    _classes = [];
    _subjects = [];
    _isLoading = false;
    _error = null;
    notifyListeners();
  }
}

// Teacher Portal Provider
class TeacherPortalProvider extends ChangeNotifier {
  List<AttendanceRecord> _attendanceRecords = [];
  List<TimetableEntry> _timetableEntries = [];
  List<AppNotification> _notifications = [];
  List<Reminder> _reminders = [];
  List<Student> _myStudents = [];
  bool _isLoading = false;
  String? _error;

  List<AttendanceRecord> get attendanceRecords => _attendanceRecords;
  List<TimetableEntry> get timetableEntries => _timetableEntries;
  List<AppNotification> get notifications => _notifications;
  List<Reminder> get reminders => _reminders;
  List<Student> get myStudents => _myStudents;
  bool get isLoading => _isLoading;
  String? get error => _error;

  void setAttendanceRecords(List<AttendanceRecord> records) {
    _attendanceRecords = records;
    notifyListeners();
  }

  void markAttendance(AttendanceRecord record) {
    _attendanceRecords.add(record);
    notifyListeners();
  }

  void updateAttendance(AttendanceRecord record) {
    final index = _attendanceRecords.indexWhere((r) => r.id == record.id);
    if (index != -1) {
      _attendanceRecords[index] = record;
      notifyListeners();
    }
  }

  void setTimetableEntries(List<TimetableEntry> entries) {
    _timetableEntries = entries;
    notifyListeners();
  }

  void setNotifications(List<AppNotification> notifications) {
    _notifications = notifications;
    notifyListeners();
  }

  void markNotificationRead(String id) {
    final index = _notifications.indexWhere((n) => n.id == id);
    if (index != -1) {
      notifyListeners();
    }
  }

  void setReminders(List<Reminder> reminders) {
    _reminders = reminders;
    notifyListeners();
  }

  void addReminder(Reminder reminder) {
    _reminders.insert(0, reminder);
    notifyListeners();
  }

  void updateReminder(Reminder reminder) {
    final index = _reminders.indexWhere((r) => r.id == reminder.id);
    if (index != -1) {
      _reminders[index] = reminder;
      notifyListeners();
    }
  }

  void deleteReminder(String id) {
    _reminders.removeWhere((r) => r.id == id);
    notifyListeners();
  }

  void setMyStudents(List<Student> students) {
    _myStudents = students;
    notifyListeners();
  }

  void setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void setError(String? error) {
    _error = error;
    notifyListeners();
  }

  void clear() {
    _attendanceRecords = [];
    _timetableEntries = [];
    _notifications = [];
    _reminders = [];
    _myStudents = [];
    _isLoading = false;
    _error = null;
    notifyListeners();
  }
}

// Student Portal Provider
class StudentPortalProvider extends ChangeNotifier {
  Student? _currentStudent;
  List<AttendanceRecord> _attendanceRecords = [];
  List<Grade> _grades = [];
  List<TimetableEntry> _timetableEntries = [];
  List<Notice> _notices = [];
  List<Fee> _fees = [];
  bool _isLoading = false;
  String? _error;

  Student? get currentStudent => _currentStudent;
  List<AttendanceRecord> get attendanceRecords => _attendanceRecords;
  List<Grade> get grades => _grades;
  List<TimetableEntry> get timetableEntries => _timetableEntries;
  List<Notice> get notices => _notices;
  List<Fee> get fees => _fees;
  bool get isLoading => _isLoading;
  String? get error => _error;

  void setCurrentStudent(Student student) {
    _currentStudent = student;
    notifyListeners();
  }

  void setAttendanceRecords(List<AttendanceRecord> records) {
    _attendanceRecords = records;
    notifyListeners();
  }

  double get attendancePercentage {
    if (_attendanceRecords.isEmpty) return 0.0;
    final present = _attendanceRecords.where((r) => r.status == 'Present' || r.status == 'Late').length;
    return (present / _attendanceRecords.length) * 100;
  }

  void setGrades(List<Grade> grades) {
    _grades = grades;
    notifyListeners();
  }

  double get gpa {
    if (_grades.isEmpty) return 0.0;
    return _grades.map((g) => g.percentage).reduce((a, b) => a + b) / _grades.length / 10;
  }

  void setTimetableEntries(List<TimetableEntry> entries) {
    _timetableEntries = entries;
    notifyListeners();
  }

  void setNotices(List<Notice> notices) {
    _notices = notices;
    notifyListeners();
  }

  void setFees(List<Fee> fees) {
    _fees = fees;
    notifyListeners();
  }

  String get feeStatus {
    if (_fees.isEmpty) return 'No Fees';
    final hasPending = _fees.any((f) => f.status == 'Pending' || f.status == 'Overdue');
    return hasPending ? 'Pending' : 'Paid';
  }

  void setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void setError(String? error) {
    _error = error;
    notifyListeners();
  }

  void clear() {
    _currentStudent = null;
    _attendanceRecords = [];
    _grades = [];
    _timetableEntries = [];
    _notices = [];
    _fees = [];
    _isLoading = false;
    _error = null;
    notifyListeners();
  }
}

// Parent Portal Provider
class ParentPortalProvider extends ChangeNotifier {
  Parent? _currentParent;
  List<Student> _children = [];
  List<AttendanceRecord> _attendanceRecords = [];
  List<Grade> _grades = [];
  List<Fee> _fees = [];
  List<Notice> _notices = [];
  List<TimetableEntry> _timetableEntries = [];
  List<ReportCard> _reportCards = [];
  bool _isLoading = false;
  String? _error;

  Parent? get currentParent => _currentParent;
  List<Student> get children => _children;
  List<AttendanceRecord> get attendanceRecords => _attendanceRecords;
  List<Grade> get grades => _grades;
  List<Fee> get fees => _fees;
  List<Notice> get notices => _notices;
  List<TimetableEntry> get timetableEntries => _timetableEntries;
  List<ReportCard> get reportCards => _reportCards;
  bool get isLoading => _isLoading;
  String? get error => _error;

  void setCurrentParent(Parent parent) {
    _currentParent = parent;
    notifyListeners();
  }

  void setChildren(List<Student> children) {
    _children = children;
    notifyListeners();
  }

  void setAttendanceRecords(List<AttendanceRecord> records) {
    _attendanceRecords = records;
    notifyListeners();
  }

  void setGrades(List<Grade> grades) {
    _grades = grades;
    notifyListeners();
  }

  void setFees(List<Fee> fees) {
    _fees = fees;
    notifyListeners();
  }

  double get totalPendingFees {
    return _fees.where((f) => f.status == 'Pending' || f.status == 'Overdue')
        .map((f) => f.pendingAmount)
        .fold(0.0, (a, b) => a + b);
  }

  void setNotices(List<Notice> notices) {
    _notices = notices;
    notifyListeners();
  }

  void setTimetableEntries(List<TimetableEntry> entries) {
    _timetableEntries = entries;
    notifyListeners();
  }

  void setReportCards(List<ReportCard> cards) {
    _reportCards = cards;
    notifyListeners();
  }

  void setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void setError(String? error) {
    _error = error;
    notifyListeners();
  }

  void clear() {
    _currentParent = null;
    _children = [];
    _attendanceRecords = [];
    _grades = [];
    _fees = [];
    _notices = [];
    _timetableEntries = [];
    _reportCards = [];
    _isLoading = false;
    _error = null;
    notifyListeners();
  }
}
