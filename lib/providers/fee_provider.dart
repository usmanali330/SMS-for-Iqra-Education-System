import 'package:flutter/material.dart';
import '../models/fee_model.dart';
import '../repositories/fee_repository.dart';

class FeeProvider with ChangeNotifier {
  final FeeRepository _repository = FeeRepository();
  
  List<FeeModel> _fees = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<FeeModel> get fees => _fees;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> fetchAllFees() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _fees = await _repository.getAllFees();
    } catch (e) {
      _errorMessage = "Failed to fetch fees: \$e";
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchFeesByStudent(int studentId) async {
    _isLoading = true;
    notifyListeners();
    try {
      _fees = await _repository.getFeesByStudent(studentId);
    } catch (e) {
      _errorMessage = "Failed to fetch student fees: \$e";
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addFee(FeeModel fee) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _repository.insertFee(fee);
      await fetchAllFees();
      return true;
    } catch (e) {
      _errorMessage = "Failed to add fee: \$e";
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> updateFee(FeeModel fee) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _repository.updateFee(fee);
      await fetchAllFees();
      return true;
    } catch (e) {
      _errorMessage = "Failed to update fee: \$e";
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
