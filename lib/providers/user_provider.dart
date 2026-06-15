import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/user_model.dart';
import '../repositories/user_repository.dart';
import 'providers.dart';
import 'student_provider.dart';

class UserProvider with ChangeNotifier {
  final UserRepository _repository = UserRepository();
  
  UserModel? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;

  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<bool> login(String username, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _currentUser = await _repository.login(username, password);
      if (_currentUser == null) {
        _errorMessage = "Invalid username or password";
        return false;
      }
      return true;
    } catch (e) {
      _errorMessage = "Login error: \$e";
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void logout(BuildContext context) {
    _currentUser = null;
    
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
    context.read<StudentProvider>().clear();
    
    // Core providers (if they have clear methods)
    // Note: Some might need additional auditing if they handle sensitive data

    notifyListeners();
  }

  Future<bool> register(UserModel user) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _repository.insertUser(user);
      return true;
    } catch (e) {
      _errorMessage = "Registration failed: \$e";
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
