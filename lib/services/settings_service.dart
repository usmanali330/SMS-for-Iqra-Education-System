import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/models.dart';
import '../repositories/settings_repository.dart';

/// Centralized Settings Service
///
/// This service provides a single source of truth for school settings across the entire application.
/// It ensures that whenever settings are updated by Admin, they are immediately available everywhere.
class SettingsService {
  static final SettingsService _instance = SettingsService._internal();
  factory SettingsService() => _instance;
  SettingsService._internal();

  final SettingsRepository _repository = SettingsRepository();

  // Current settings state (using SchoolSettings for consistency with repository)
  SchoolSettings? _currentSettings;

  // Listeners for real-time updates
  final List<Function(SchoolSettings)> _listeners = [];

  // Getters
  SchoolSettings? get currentSettings => _currentSettings;

  String get schoolName =>
      _currentSettings?.schoolName ?? 'School Management System';
  String get documentSchoolName =>
      _currentSettings?.documentSchoolName ?? schoolName;
  String get schoolAddress => _currentSettings?.schoolAddress ?? '';
  String get schoolPhone => _currentSettings?.schoolPhone ?? '';
  String get schoolEmail => _currentSettings?.schoolEmail ?? '';
  String get schoolWebsite => _currentSettings?.schoolWebsite ?? '';
  String get principalName => _currentSettings?.principalName ?? '';
  String get schoolMotto => _currentSettings?.schoolMotto ?? '';
  String get registrationNo => _currentSettings?.registrationNo ?? '';
  String get academicSession => _currentSettings?.academicSession ?? '';
  String get logoPath => _currentSettings?.logoPath ?? '';
  String get stampPath => _currentSettings?.stampPath ?? '';
  int get examPassPercentage => _currentSettings?.examPassPercentage ?? 40;
  Map<String, dynamic> get configuration =>
      _currentSettings?.configuration ?? const {};
  String get currencyCode =>
      (configuration['currency_code'] as String? ?? 'PKR').trim().toUpperCase();
  String get currencySymbol {
    final configured = configuration['currency_symbol']?.toString().trim();
    if (configured != null && configured.isNotEmpty) return configured;
    return switch (currencyCode) {
      'USD' => r'$',
      'EUR' => '€',
      'GBP' => '£',
      'INR' => '₹',
      'AED' => 'د.إ',
      _ => 'Rs',
    };
  }

  dynamic configurationValue(String key, [dynamic fallback]) =>
      configuration[key] ?? fallback;

  String formatCurrency(num amount) {
    try {
      return NumberFormat.currency(
        locale: configuration['number_locale'] as String? ?? 'en_PK',
        symbol: currencySymbol,
      ).format(amount);
    } catch (_) {
      return '$currencySymbol ${amount.toStringAsFixed(2)}';
    }
  }

  /// Initialize settings on app startup
  Future<void> initialize() async {
    await loadSettings();
  }

  /// Load settings from database
  Future<void> loadSettings() async {
    try {
      _currentSettings = await _repository.getSettings();
      _notifyListeners();
    } catch (e) {
      debugPrint('Error loading settings: $e');
    }
  }

  /// Synchronize an already-persisted settings value without writing it again.
  void setCurrentSettings(SchoolSettings settings) {
    _currentSettings = settings;
    _notifyListeners();
  }

  /// Update settings and notify all listeners
  /// Accepts SettingsModel and converts to SchoolSettings for repository
  Future<bool> updateSettings(dynamic settings) async {
    try {
      SchoolSettings schoolSettings;

      // Convert SettingsModel to SchoolSettings if needed
      if (settings is SchoolSettings) {
        schoolSettings = settings;
      } else {
        // It's a SettingsModel or similar, convert it
        schoolSettings = SchoolSettings(
          id: '1', // Settings always use ID 1
          schoolName: settings.schoolName ?? '',
          schoolAddress: settings.schoolAddress ?? '',
          schoolPhone: settings.schoolPhone ?? '',
          schoolEmail: settings.schoolEmail ?? '',
          schoolWebsite: settings.schoolWebsite ?? '',
          principalName: settings.principalName ?? '',
          schoolMotto: settings.schoolMotto ?? '',
          registrationNo: settings.registrationNo ?? '',
          academicSession: settings.academicSession ?? '',
          logoPath: settings.logoPath,
          stampPath: settings.stampPath,
          examPassPercentage: settings.examPassPercentage ?? 40,
          configuration: settings.configuration ?? const {},
        );
      }

      final result = await _repository.updateSettings(schoolSettings);
      if (result > 0) {
        _currentSettings = schoolSettings;
        _notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      debugPrint('Error updating settings: $e');
      return false;
    }
  }

  /// Add listener for settings changes
  void addListener(Function(SchoolSettings) listener) {
    _listeners.add(listener);
  }

  /// Remove listener
  void removeListener(Function(SchoolSettings) listener) {
    _listeners.remove(listener);
  }

  /// Notify all listeners of settings change
  void _notifyListeners() {
    if (_currentSettings != null) {
      for (final listener in _listeners) {
        try {
          listener(_currentSettings!);
        } catch (e) {
          debugPrint('Error notifying listener: $e');
        }
      }
    }
  }

  /// Get formatted school info for reports and prints
  Map<String, String> getFormattedSchoolInfo() {
    return {
      'name': documentSchoolName,
      'address': schoolAddress,
      'phone': schoolPhone,
      'email': schoolEmail,
      'website': schoolWebsite,
      'principal': principalName,
      'motto': schoolMotto,
      'registration': registrationNo,
      'session': academicSession,
    };
  }

  /// Get school header text for reports
  String getReportHeader() {
    return '$documentSchoolName\n$schoolAddress\nPhone: $schoolPhone | Email: $schoolEmail';
  }

  /// Clear settings (on logout)
  void clear() {
    _currentSettings = null;
    _notifyListeners();
  }
}
