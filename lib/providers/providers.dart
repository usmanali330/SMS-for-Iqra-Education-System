import 'dart:typed_data';

import 'package:flutter/material.dart';
import '../models/models.dart';
import '../repositories/user_repository.dart';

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

  void logout() {
    _currentUser = null;
    _error = null;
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
}

// Notification Provider
class NotificationProvider extends ChangeNotifier {
  List<AppNotification> _notifications = [];
  bool _isLoading = false;
  String? _error;

  List<AppNotification> get notifications => _notifications;
  bool get isLoading => _isLoading;
  String? get error => _error;

  void setNotifications(List<AppNotification> notifications) {
    _notifications = notifications;
    _error = null;
    notifyListeners();
  }

  void addNotification(AppNotification notification) {
    _notifications.insert(0, notification);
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
}

// Reminder Provider
class ReminderProvider extends ChangeNotifier {
  List<Reminder> _reminders = [];
  bool _isLoading = false;
  String? _error;

  List<Reminder> get reminders => _reminders;
  bool get isLoading => _isLoading;
  String? get error => _error;

  void setReminders(List<Reminder> reminders) {
    _reminders = reminders;
    _error = null;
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

  void setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void setError(String? error) {
    _error = error;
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
}

// Timetable Provider
class TimetableProvider extends ChangeNotifier {
  List<TimetableEntry> _entries = [];
  List<String> _classes = ['Class A', 'Class B', 'Class C', 'Class D'];
  bool _isLoading = false;
  String? _error;

  List<TimetableEntry> get entries => _entries;
  List<String> get classes => _classes;
  bool get isLoading => _isLoading;
  String? get error => _error;

  void setEntries(List<TimetableEntry> entries) {
    _entries = entries;
    _error = null;
    notifyListeners();
  }

  void addEntry(TimetableEntry entry) {
    _entries.add(entry);
    notifyListeners();
  }

  void updateEntry(TimetableEntry entry) {
    final index = _entries.indexWhere((e) => e.id == entry.id);
    if (index != -1) {
      _entries[index] = entry;
      notifyListeners();
    }
  }

  void setClasses(List<String> classes) {
    _classes = classes;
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
}

// School Settings Provider
class SchoolSettingsProvider extends ChangeNotifier {
  SchoolSettings? _settings;
  Uint8List? _schoolLogoBytes;
  bool _isLoading = false;
  String? _error;

  SchoolSettings? get settings => _settings;
  Uint8List? get schoolLogoBytes => _schoolLogoBytes;
  bool get isLoading => _isLoading;
  String? get error => _error;

  void setSettings(SchoolSettings settings) {
    _settings = settings;
    _error = null;
    notifyListeners();
  }

  void updateSettings(SchoolSettings settings) {
    _settings = settings;
    notifyListeners();
  }

  void updateSchoolLogoBytes(Uint8List? bytes) {
    _schoolLogoBytes = bytes;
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
}

// Fee Provider
class FeeProvider extends ChangeNotifier {
  List<Fee> _fees = [];
  bool _isLoading = false;
  String? _error;

  List<Fee> get fees => _fees;
  bool get isLoading => _isLoading;
  String? get error => _error;

  double get totalRevenue => _fees.where((f) => f.status == 'Paid').map((f) => f.paidAmount).fold(0.0, (a, b) => a + b);
  double get totalPending => _fees.where((f) => f.status == 'Pending').map((f) => f.pendingAmount).fold(0.0, (a, b) => a + b);
  double get totalOverdue => _fees.where((f) => f.status == 'Overdue').map((f) => f.pendingAmount).fold(0.0, (a, b) => a + b);

  void setFees(List<Fee> fees) {
    _fees = fees;
    notifyListeners();
  }

  void addFee(Fee fee) {
    _fees.add(fee);
    notifyListeners();
  }

  void updateFee(Fee fee) {
    final index = _fees.indexWhere((f) => f.id == fee.id);
    if (index != -1) {
      _fees[index] = fee;
      notifyListeners();
    }
  }

  void recordPayment(String feeId, double amount) {
    final index = _fees.indexWhere((f) => f.id == feeId);
    if (index != -1) {
      final fee = _fees[index];
      final newPaidAmount = fee.paidAmount + amount;
      final newPendingAmount = fee.amount - newPaidAmount;
      _fees[index] = Fee(
        id: fee.id,
        studentId: fee.studentId,
        studentName: fee.studentName,
        className: fee.className,
        feeType: fee.feeType,
        amount: fee.amount,
        paidAmount: newPaidAmount,
        pendingAmount: newPendingAmount,
        dueDate: fee.dueDate,
        paidDate: newPendingAmount <= 0 ? DateTime.now() : fee.paidDate,
        status: newPendingAmount <= 0 ? 'Paid' : (newPendingAmount > 0 ? 'Pending' : 'Paid'),
      );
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
}

// Notice Provider
class NoticeProvider extends ChangeNotifier {
  List<Notice> _notices = [];
  bool _isLoading = false;
  String? _error;

  List<Notice> get notices => _notices;
  bool get isLoading => _isLoading;
  String? get error => _error;

  void setNotices(List<Notice> notices) {
    _notices = notices;
    notifyListeners();
  }

  void addNotice(Notice notice) {
    _notices.insert(0, notice);
    notifyListeners();
  }

  void updateNotice(Notice notice) {
    final index = _notices.indexWhere((n) => n.id == notice.id);
    if (index != -1) {
      _notices[index] = notice;
      notifyListeners();
    }
  }

  void deleteNotice(String id) {
    _notices.removeWhere((n) => n.id == id);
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
}
