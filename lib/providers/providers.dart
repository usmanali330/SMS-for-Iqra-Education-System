import 'dart:typed_data';

import 'package:flutter/material.dart';
import '../models/models.dart';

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
