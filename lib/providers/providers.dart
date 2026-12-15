import 'dart:typed_data';
import 'dart:io';
import 'dart:async';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../repositories/user_repository.dart';
import '../repositories/settings_repository.dart';
import '../repositories/reminder_repository.dart';
import '../services/settings_service.dart';
import 'notification_provider.dart';
import 'notice_provider.dart';
import 'timetable_provider.dart';
import 'transport_provider.dart';
import 'library_provider.dart';

// NOTICES AND TIMETABLE EXPORTED FROM THEIR OWN FILES
export '../models/models.dart';
export 'notification_provider.dart';
export 'notice_provider.dart';
export 'timetable_provider.dart';
export 'transport_provider.dart';
export 'library_provider.dart';

// Theme Provider
class ThemeProvider extends ChangeNotifier {
  bool _isDarkMode = false;
  bool _userChangedTheme = false;

  ThemeProvider() {
    _loadSavedTheme();
  }

  bool get isDarkMode => _isDarkMode;

  void toggleTheme() {
    _userChangedTheme = true;
    _isDarkMode = !_isDarkMode;
    notifyListeners();
    unawaited(_saveThemePreference());
  }

  void setDarkMode(bool isDark) {
    if (_isDarkMode == isDark) return;
    _userChangedTheme = true;
    _isDarkMode = isDark;
    notifyListeners();
    unawaited(_saveThemePreference());
  }

  Future<void> _loadSavedTheme() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      if (_userChangedTheme) return;
      final savedValue = preferences.getBool('school_management_dark_mode');
      if (savedValue == null || savedValue == _isDarkMode) return;
      _isDarkMode = savedValue;
      notifyListeners();
    } catch (error) {
      debugPrint('Could not load the saved theme preference: $error');
    }
  }

  Future<void> _saveThemePreference() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      await preferences.setBool('school_management_dark_mode', _isDarkMode);
    } catch (error) {
      debugPrint('Could not save the theme preference: $error');
    }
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

    // NOTE: We do NOT clear all providers on logout to maintain data persistence
    // Data will be reloaded from SQLite on next login
    // Only clear sensitive authentication-related data
    try {
      context.read<NotificationProvider>().clear();
      context.read<ReminderProvider>().clear();
    } catch (e) {
      debugPrint('Error clearing auth providers during logout: $e');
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

  Future<bool> loginFromDatabase(String username, String password) async {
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
      final storedRole = model.role.toLowerCase();
      if (storedRole != 'admin' && storedRole != 'super_admin') {
        _error = 'These credentials do not belong to the Admin portal';
        return false;
      }
      setUser(
        User(
          id: '${model.id}',
          name: model.username,
          email: model.email ?? '',
          role: 'Admin',
          phone: model.phone,
          username: model.username,
        ),
      );
      return true;
    } catch (e) {
      _error = 'Could not complete the request. Please try again.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> createInitialAdmin(String username, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final normalizedUsername = username.trim().toLowerCase();
      final id = await UserRepository().createInitialAdmin(
        username: normalizedUsername,
        password: password,
      );
      setUser(
        User(
          id: '$id',
          name: normalizedUsername,
          email: '',
          role: 'Admin',
          username: normalizedUsername,
        ),
      );
      return true;
    } catch (e) {
      _error = 'Could not complete the request. Please try again.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> requiresInitialAdminSetup() =>
      UserRepository().hasAdminAccount().then((exists) => !exists);

  /// Refresh all data after successful login - KEY FOR SESSION PERSISTENCE
  Future<void> refreshAllData(BuildContext context) async {
    if (!context.mounted) return;
    try {
      // Load school settings first (needed for branding)
      await context.read<SchoolSettingsProvider>().loadSettings();
      if (!context.mounted) return;

      // Load ALL reminders (not filtered by userId) - filtering happens in UI
      // This ensures reminders assigned to 'All', 'Student', 'Parent', 'Teacher', 'Admin' are all loaded
      await context.read<ReminderProvider>().loadReminders();
      if (!context.mounted) return;

      // Load notifications for current user
      if (_currentUser != null) {
        final userId = int.tryParse(_currentUser!.id) ?? 1;
        await context.read<NotificationProvider>().fetchNotifications(
          userId,
          role: _currentUser!.role,
          refresh: true,
        );
      }
      if (!context.mounted) return;

      // Load core data via individual providers (they load from SQLite)
      // AdminProvider acts as a coordinator, data is managed by:
      // - StudentProvider, TeacherProvider, ClassProvider, etc.
      // These are automatically loaded when their screens are accessed

      // Load transport data (persisted)
      await context.read<TransportProvider>().loadVehicles();
      if (!context.mounted) return;
      await context.read<TransportProvider>().loadAssignments();
      if (!context.mounted) return;

      // Load library data (persisted)
      await context.read<LibraryProvider>().fetchBooks();
      if (!context.mounted) return;
      await context.read<LibraryProvider>().fetchActiveIssues();
      if (!context.mounted) return;

      // Load timetable and notices
      await context.read<NoticeProvider>().fetchNotices(refresh: true);
      if (!context.mounted) return;
      await context.read<TimetableProvider>().fetchTimetable(refresh: true);
    } catch (e) {
      debugPrint('Error refreshing data after login: $e');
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
  List<Reminder> get pendingReminders =>
      _reminders.where((r) => !r.isCompleted).toList();
  List<Reminder> get completedReminders =>
      _reminders.where((r) => r.isCompleted).toList();
  List<Reminder> get todayReminders {
    final today = DateTime.now();
    return _reminders.where((r) {
      try {
        final reminderDate = DateTime.parse(r.reminderDate);
        return reminderDate.year == today.year &&
            reminderDate.month == today.month &&
            reminderDate.day == today.day;
      } catch (e) {
        return false;
      }
    }).toList();
  }

  List<Reminder> get upcomingReminders {
    final today = DateTime.now();
    return _reminders.where((r) {
      if (r.isCompleted) return false;
      try {
        final reminderDate = DateTime.parse(r.reminderDate);
        return reminderDate.isAfter(today);
      } catch (e) {
        return false;
      }
    }).toList();
  }

  List<Reminder> get priorityReminders {
    return _reminders.where((r) {
      if (r.isCompleted) return false;
      return r.priority.toLowerCase() == 'high' ||
          r.priority.toLowerCase() == 'urgent';
    }).toList();
  }

  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadReminders({String? userId, bool? isCompleted}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _reminders = await _repository.getReminders(
        userId: userId,
        isCompleted: isCompleted,
      );
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addReminder(Reminder reminder) async {
    try {
      final rowId = await _repository.insertReminder(reminder);
      if (rowId <= 0) {
        throw StateError('Reminder could not be saved');
      }
      _reminders.insert(
        0,
        Reminder(
          id: rowId.toString(),
          title: reminder.title,
          description: reminder.description,
          reminderDate: reminder.reminderDate,
          reminderTime: reminder.reminderTime,
          reminderType: reminder.reminderType,
          priority: reminder.priority,
          assignedUser: reminder.assignedUser,
          isCompleted: reminder.isCompleted,
          createdAt: reminder.createdAt,
        ),
      );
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

  /// Snooze a reminder (move to next day)
  Future<void> snoozeReminder(String id) async {
    try {
      final index = _reminders.indexWhere((r) => r.id == id);
      if (index != -1) {
        final r = _reminders[index];
        try {
          final currentDate = DateTime.parse(r.reminderDate);
          final newDate = currentDate.add(const Duration(days: 1));

          final updatedReminder = Reminder(
            id: r.id,
            title: r.title,
            description: r.description,
            reminderDate: newDate.toIso8601String().split('T').first,
            reminderTime: r.reminderTime,
            reminderType: r.reminderType,
            priority: r.priority,
            assignedUser: r.assignedUser,
            isCompleted: r.isCompleted,
            createdAt: r.createdAt,
          );

          await _repository.updateReminder(updatedReminder);
          _reminders[index] = updatedReminder;
          notifyListeners();
        } catch (e) {
          debugPrint('Error parsing reminder date: $e');
        }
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
// REMOVED - Exported from standalone file

// School Settings Provider
class SchoolSettingsProvider extends ChangeNotifier {
  final SettingsRepository _repository = SettingsRepository();
  final SettingsService _settingsService = SettingsService();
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

  String get schoolName => (_settings?.schoolName.isNotEmpty == true)
      ? _settings!.schoolName
      : 'School Management System';
  String get documentSchoolName => _settings?.documentSchoolName ?? schoolName;
  String get schoolAddress => _settings?.schoolAddress ?? '';
  String get schoolMotto => _settings?.schoolMotto ?? '';
  String get schoolPhone => _settings?.schoolPhone ?? '';
  String get schoolEmail => _settings?.schoolEmail ?? '';
  String get schoolWebsite => _settings?.schoolWebsite ?? '';
  String get principalName => _settings?.principalName ?? '';
  String get registrationNo => _settings?.registrationNo ?? '';
  String get academicSession => _settings?.academicSession ?? '';
  int get examPassPercentage => _settings?.examPassPercentage ?? 40;
  Map<String, dynamic> get configuration =>
      _settings?.configuration ?? const {};
  String get currencyCode => _settingsService.currencyCode;
  String get currencySymbol => _settingsService.currencySymbol;

  dynamic configurationValue(String key, [dynamic fallback]) =>
      configuration[key] ?? fallback;

  String formatCurrency(num amount) => _settingsService.formatCurrency(amount);

  Future<void> loadSettings() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _settings = await _repository.getSettings();
      _schoolLogoBytes = null;
      _schoolStampBytes = null;

      // Sync the in-memory service without performing a second database write.
      if (_settings != null) {
        _settingsService.setCurrentSettings(_settings!);
      } else {
        _settingsService.clear();
      }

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

  Future<bool> saveSettings(
    SchoolSettings settings, {
    bool removeLogo = false,
    bool removeStamp = false,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      // Save logo/stamp bytes to file if provided
      String? logoPath = removeLogo ? null : settings.logoPath;
      String? stampPath = removeStamp ? null : settings.stampPath;

      if (settings.logoBytes != null) {
        final dir = await getApplicationDocumentsDirectory();
        final logoDir = Directory(path.join(dir.path, 'school_assets'));
        if (!await logoDir.exists()) {
          await logoDir.create(recursive: true);
        }
        final logoFile = File(path.join(logoDir.path, 'school_logo.png'));
        await logoFile.writeAsBytes(settings.logoBytes!);
        logoPath = logoFile.path;
        _schoolLogoBytes = settings.logoBytes;
      } else if (removeLogo) {
        _schoolLogoBytes = null;
      }

      if (settings.stampBytes != null) {
        final dir = await getApplicationDocumentsDirectory();
        final stampDir = Directory(path.join(dir.path, 'school_assets'));
        if (!await stampDir.exists()) {
          await stampDir.create(recursive: true);
        }
        final stampFile = File(path.join(stampDir.path, 'school_stamp.png'));
        await stampFile.writeAsBytes(settings.stampBytes!);
        stampPath = stampFile.path;
        _schoolStampBytes = settings.stampBytes;
      } else if (removeStamp) {
        _schoolStampBytes = null;
      }

      // Create final settings object with file paths
      final finalSettings = settings.copyWith(
        logoPath: logoPath,
        stampPath: stampPath,
        logoBytes: null, // Don't store bytes in DB, only path
        stampBytes: null,
        clearLogoPath: removeLogo,
        clearStampPath: removeStamp,
      );

      final changed = await _repository.updateSettings(finalSettings);
      if (changed <= 0) {
        throw StateError('Settings were not saved to SQLite');
      }

      // Fixed: Reload settings from database to ensure all fields are updated
      _settings = finalSettings;

      // Load bytes from file paths
      if (logoPath != null && logoPath.isNotEmpty) {
        final file = File(logoPath);
        if (await file.exists()) {
          _schoolLogoBytes = await file.readAsBytes();
        }
      }

      if (stampPath != null && stampPath.isNotEmpty) {
        final file = File(stampPath);
        if (await file.exists()) {
          _schoolStampBytes = await file.readAsBytes();
        }
      }

      // Also update the centralized SettingsService
      try {
        _settingsService.setCurrentSettings(finalSettings);
      } catch (e) {
        debugPrint('Error updating SettingsService: $e');
      }
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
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
    _settingsService.clear();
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

  Future<void> fetchSummary() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // TODO: Implement repository calls to fetch data from SQLite
      // For now, this just triggers a UI refresh
      // Actual data loading happens when individual modules are accessed
    } catch (e) {
      _error = e.toString();
      debugPrint('Error fetching admin summary: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
