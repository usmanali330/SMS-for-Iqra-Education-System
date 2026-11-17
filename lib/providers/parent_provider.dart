import 'package:flutter/material.dart';
import '../models/parent_model.dart';
import '../repositories/parent_repository.dart';

class ParentProvider with ChangeNotifier {
  final ParentRepository _repository = ParentRepository();
  
  List<ParentModel> _parents = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<ParentModel> get parents => _parents;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> fetchParents() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _parents = await _repository.getAllParents();
    } catch (e) {
      _errorMessage = 'Could not complete the request. Please try again.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addParent(ParentModel parent) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _repository.insertParent(parent);
      await fetchParents();
      return true;
    } catch (e) {
      _errorMessage = 'Could not complete the request. Please try again.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> updateParent(ParentModel parent) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _repository.updateParent(parent);
      await fetchParents();
      return true;
    } catch (e) {
      _errorMessage = 'Could not complete the request. Please try again.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
