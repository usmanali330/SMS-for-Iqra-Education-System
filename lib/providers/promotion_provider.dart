import 'package:flutter/material.dart';
import '../models/promotion_model.dart';
import '../repositories/promotion_repository.dart';

class PromotionProvider with ChangeNotifier {
  final PromotionRepository _repository = PromotionRepository();
  
  List<PromotionModel> _promotions = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<PromotionModel> get promotions => _promotions;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> fetchPromotions(int studentId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _promotions = await _repository.getPromotionsByStudent(studentId);
    } catch (e) {
      _errorMessage = 'Could not load promotion history.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchAllPromotions() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _promotions = await _repository.getAllPromotions();
    } catch (_) {
      _errorMessage = 'Could not load promotion history.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> promoteStudent(PromotionModel promotion) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _repository.applyPromotion(promotion);
      return true;
    } catch (_) {
      _errorMessage = 'Could not promote this student. Check the destination class and try again.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
