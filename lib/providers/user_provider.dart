import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../repositories/user_repository.dart';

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

  void logout() {
    _currentUser = null;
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
